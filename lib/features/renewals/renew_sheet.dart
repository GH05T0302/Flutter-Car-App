import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/log_math.dart';
import 'package:ggt_assignment/features/log/log_provider.dart';
import 'package:ggt_assignment/features/log/receipt_store.dart';
import 'package:ggt_assignment/features/renewals/renewal.dart';
import 'package:ggt_assignment/features/renewals/renewal_provider.dart';

enum Paid { year, month, once }

/// Renewed: a new expiry date, and optionally what it cost and a new certificate photo.
Future<void> renew(BuildContext context, Renewal r) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RenewSheet(r),
    );

class _RenewSheet extends StatefulWidget {
  final Renewal r;
  const _RenewSheet(this.r);

  @override
  State<_RenewSheet> createState() => _RenewSheetState();
}

class _RenewSheetState extends State<_RenewSheet> {
  Renewal get r => widget.r;
  late DateTime _due = nextDue(r.dueDate, r.everyMonths ?? 12);
  final _price = TextEditingController();
  Paid _paid = Paid.year;
  XFile? _photo;
  bool _saving = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  /// The linked bill, if it's still running at the old expiry; an ended one counts as no link.
  LogEntry? _liveBill(List<LogEntry> entries) {
    final b = entries.where((e) => e.id == r.billId).firstOrNull;
    return b != null && renewalPriceStart(b, r.dueDate) != null ? b : null;
  }

  Future<void> _save() async {
    final store = context.read<RenewalProvider>();
    final log = context.read<LogProvider>();
    final price = parseNumber(_price.text);
    setState(() => _saving = true);
    var cur = r.copyWith(dueDate: _due);
    try {
      await store.update(cur);
    } catch (err) {
      debugPrint('Renewed failed: $err');
      showToast(message: "Couldn't save, try again.");
      if (mounted) setState(() => _saving = false);
      return;
    }
    var note = 'Renewed until ${longDate(_due)}';
    if (price != null && price > 0 && r.vehicleId != null) {
      // Which step failed decides what the toast says, so nothing is logged twice by hand.
      var step = 'cost';
      try {
        final category = billCategories.contains(r.title) ? r.title : 'Other';
        LogEntry bill(DateTime date, Repeat? every) => LogEntry(
            vehicleId: r.vehicleId!, kind: LogKind.bill, date: date, amount: price, category: category,
            note: category == 'Other' ? r.title : null, repeatEvery: every);
        final linked = _liveBill(log.entries);
        String? billId;
        if (linked != null) {
          final start = renewalPriceStart(linked, r.dueDate)!;
          if (start == linked.date) {
            await log.update(linked.copyWith(amount: price));
            billId = linked.id;
          } else {
            // Past payments keep the old price; the new one runs from the renewal on.
            await log.update(linked.copyWith(repeatUntil: DateTime(start.year, start.month, start.day - 1)));
            step = 'split';
            final added = await log.add(LogEntry(
                vehicleId: linked.vehicleId, kind: LogKind.bill, date: start, amount: price,
                category: linked.category, note: linked.note, repeatEvery: linked.repeatEvery,
                repeatUntil: linked.repeatUntil));
            step = 'link';
            await store.relinkBill(linked.id!, added.id!);
            billId = added.id;
          }
        } else if (_paid == Paid.month) {
          billId = (await log.add(bill(r.dueDate, Repeat.month))).id;
        } else {
          await log.add(bill(DateTime.now(), null)); // an ended link is dropped: this cost stands alone
        }
        step = 'link';
        if (billId != r.billId) {
          cur = cur.copyWith(billId: billId);
          await store.update(billId == null ? _unlinked(cur) : cur);
        }
      } catch (err) {
        debugPrint('Renewal cost failed at $step: $err');
        note = switch (step) {
          'link' => "Renewed and the cost is in the Log, but it isn't linked to this renewal.",
          'split' => "Renewed, but the bill's new price didn't save. Check it in the Log.",
          _ => "Renewed, but the cost didn't save. Add it in the Log.",
        };
      }
    }
    if (_photo != null) {
      try {
        final path = await store.documents.upload(r.id!, _photo!);
        if (path != cur.documentPath) await store.update(cur.copyWith(documentPath: path));
      } catch (err) {
        debugPrint('Renewal photo failed: $err');
        note = "Renewed, but the photo didn't upload. Open it to try again.";
      }
    }
    showToast(message: note);
    if (mounted) Navigator.pop(context);
  }

  /// copyWith can't clear a field: rebuild without the bill link.
  Renewal _unlinked(Renewal x) => Renewal(
      id: x.id, vehicleId: x.vehicleId, title: x.title, dueDate: x.dueDate, everyMonths: x.everyMonths,
      documentPath: x.documentPath, note: x.note);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final asksPrice = r.vehicleId != null;
    final linked = _liveBill(context.watch<LogProvider>().entries);
    const gap = SizedBox(height: 16);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${r.title} renewed', style: t.titleLarge),
            gap,
            InkWell(
              onTap: () async {
                final d = await showDatePicker(context: context, initialDate: _due, firstDate: DateTime(2000),
                    lastDate: DateTime(2101), helpText: 'New expiry date');
                if (d != null) setState(() => _due = d);
              },
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'New expiry date', suffixIcon: Icon(Icons.calendar_today_outlined)),
                child: Text(longDate(_due), style: t.bodyLarge),
              ),
            ),
            if (asksPrice) ...[
              gap,
              TextField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                decoration: InputDecoration(
                    labelText: linked == null
                        ? 'What did it cost?'
                        : 'New price ${linked.repeatEvery == Repeat.month ? 'a month' : 'a year'}',
                    prefixText: Fmt.currency,
                    helperText: linked != null ? 'Updates its bill in the Log' : 'Optional: added to the Log'),
              ),
              if (linked == null) ...[
                const SizedBox(height: 12),
                SegmentedButton<Paid>(
                  segments: const [
                    ButtonSegment(value: Paid.year, label: Text('Yearly')),
                    ButtonSegment(value: Paid.month, label: Text('Monthly')),
                    ButtonSegment(value: Paid.once, label: Text('One-off')),
                  ],
                  selected: {_paid},
                  onSelectionChanged: (s) => setState(() => _paid = s.first),
                ),
              ],
            ],
            gap,
            _photo == null
                ? OutlinedButton.icon(
                    onPressed: () async {
                      final p = await choosePhoto(context);
                      if (p != null) setState(() => _photo = p);
                    },
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('New certificate photo (optional)'))
                : Row(children: [
                    const Icon(Icons.description_outlined),
                    const SizedBox(width: 12),
                    const Expanded(child: Text('Photo added')),
                    IconButton(
                        tooltip: 'Remove photo',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _photo = null)),
                  ]),
            const SizedBox(height: 24),
            FilledButton(onPressed: _saving ? null : _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
