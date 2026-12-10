import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/log_provider.dart';
import 'package:ggt_assignment/features/log/receipt_store.dart';
import 'package:ggt_assignment/features/renewals/renewal.dart';
import 'package:ggt_assignment/features/renewals/renewal_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

void openRenewal(BuildContext context, {Renewal? renewal, String? vehicleId}) {
  Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => RenewalFormScreen(renewal: renewal, vehicleId: vehicleId)));
}

const _repeats = {
  null: "Doesn't repeat",
  1: 'Every month',
  6: 'Every 6 months',
  12: 'Every year',
  24: 'Every 2 years',
  36: 'Every 3 years',
  120: 'Every 10 years'
};

/// Add or edit a renewal: what, for which car (or you), when it runs out, how often.
class RenewalFormScreen extends StatefulWidget {
  final Renewal? renewal;
  final String? vehicleId;
  const RenewalFormScreen({super.key, this.renewal, this.vehicleId});

  @override
  State<RenewalFormScreen> createState() => _RenewalFormScreenState();
}

class _RenewalFormScreenState extends State<RenewalFormScreen> {
  final _form = GlobalKey<FormState>();
  Renewal? get _old => widget.renewal;
  late final _title = TextEditingController(text: _old?.title);
  late final _note = TextEditingController(text: _old?.note);
  late String? _car = _old == null ? widget.vehicleId : _old!.vehicleId;
  late bool _carChosen = _old != null || widget.vehicleId != null; // else default to the first car
  late DateTime _due = _old?.dueDate ?? nextDue(DateTime.now(), 12);
  late int? _every = _old == null ? 12 : _old!.everyMonths;
  late String? _bill = _old?.billId;
  XFile? _photo;
  bool _dropPhoto = false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  /// The car's repeating bills that haven't ended: what "Paid by" can point at.
  List<LogEntry> _bills(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    return context
        .watch<LogProvider>()
        .entries
        .where((e) =>
            e.vehicleId == _car && e.repeatEvery != null && (e.repeatUntil == null || !e.repeatUntil!.isBefore(today)))
        .toList();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final store = context.read<RenewalProvider>();
    final r = Renewal(
      id: _old?.id,
      vehicleId: _car,
      title: _title.text.trim(),
      dueDate: _due,
      everyMonths: _every,
      documentPath: _dropPhoto ? null : _old?.documentPath,
      billId: _car == null ? null : _bill,
      note: _note.text,
    );
    setState(() => _saving = true);
    Renewal saved;
    try {
      if (_old == null) {
        saved = await store.add(r);
      } else {
        await store.update(r);
        saved = r;
      }
    } catch (err) {
      debugPrint('Renewal save failed: $err');
      showToast(message: "Couldn't save, try again.");
      if (mounted) setState(() => _saving = false);
      return;
    }
    var note = 'Saved';
    try {
      if (_photo != null) {
        final path = await store.documents.upload(saved.id!, _photo!);
        await store.update(saved.copyWith(documentPath: path));
      } else if (_dropPhoto && _old?.documentPath != null) {
        await store.documents.delete(_old!.documentPath!);
      }
    } catch (err) {
      debugPrint('Document save failed: $err');
      if (_photo != null) note = "Saved, but the photo didn't upload. Open it to try again.";
    }
    showToast(message: note);
    if (mounted) Navigator.maybePop(context);
  }

  Widget _photoRow(BuildContext context) {
    final existing = _dropPhoto ? null : _old?.documentPath;
    Future<void> add() async {
      final p = await choosePhoto(context);
      if (p != null) setState(() => _photo = p);
    }

    if (_photo != null) {
      return Row(children: [
        ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(File(_photo!.path), width: 64, height: 64, fit: BoxFit.cover)),
        const SizedBox(width: 12),
        const Expanded(child: Text('Photo added')),
        IconButton(
            tooltip: 'Remove photo', icon: const Icon(Icons.close), onPressed: () => setState(() => _photo = null)),
      ]);
    }
    if (existing != null) {
      return Row(children: [
        const Icon(Icons.description_outlined),
        const SizedBox(width: 12),
        Expanded(
            child: TextButton(
                onPressed: () => viewPhoto(context, context.read<RenewalProvider>().documents, existing, 'photo'),
                child: const Text('View photo'))),
        IconButton(tooltip: 'Replace photo', icon: const Icon(Icons.photo_camera_outlined), onPressed: add),
        IconButton(
            tooltip: 'Remove photo', icon: const Icon(Icons.close), onPressed: () => setState(() => _dropPhoto = true)),
      ]);
    }
    return OutlinedButton.icon(
        onPressed: add, icon: const Icon(Icons.photo_camera_outlined), label: const Text('Add certificate photo'));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cars = context.watch<VehicleProvider>().vehicles;
    // Cars can arrive after the form opens.
    if (!_carChosen && cars.isNotEmpty) {
      _car = cars.first.id;
      _carChosen = true;
    }
    final bills = _car == null ? <LogEntry>[] : _bills(context);
    // Shown only if it's one of the live bills; the link itself is kept (the Log may still be loading).
    final shownBill = bills.any((b) => b.id == _bill) ? _bill : null;
    final suggestions = renewalSuggestions(WidgetsBinding.instance.platformDispatcher.locale.countryCode);
    const gap = SizedBox(height: 16);

    return Scaffold(
      appBar: AppBar(title: Text(_old == null ? 'New renewal' : 'Edit renewal')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // Its car isn't loaded yet (opened from a notification): wait rather than show the wrong owner.
            if (_car != null && !cars.any((v) => v.id == _car))
              const InputDecorator(decoration: InputDecoration(labelText: 'For'), child: Text('Loading your cars…'))
            else
              DropdownButtonFormField<String?>(
                  isExpanded: true,
                key: ValueKey('$_carChosen${cars.length}'),
                initialValue: _car,
                decoration: const InputDecoration(labelText: 'For'),
                items: [
                  for (final v in cars) DropdownMenuItem(value: v.id, child: Text(v.nickname ?? v.displayName)),
                  const DropdownMenuItem(value: null, child: Text('You (not for a car)')),
                ],
                onChanged: (v) => setState(() {
                  if (v != _car) _bill = null; // another car's bill can't pay for this one
                  _car = v;
                  _carChosen = true;
                }),
              ),
            gap,
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Name it, like MOT or Insurance' : null,
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final s in suggestions)
                ActionChip(
                  label: Text(s.title),
                  onPressed: () => setState(() {
                    _title.text = s.title;
                    _every = s.everyMonths;
                  }),
                ),
            ]),
            gap,
            InkWell(
              onTap: () async {
                final d = await showDatePicker(
                    context: context,
                    initialDate: _due,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                    helpText: 'Expires on');
                if (d != null) setState(() => _due = d);
              },
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration:
                    const InputDecoration(labelText: 'Expires on', suffixIcon: Icon(Icons.calendar_today_outlined)),
                child: Text(longDate(_due), style: t.bodyLarge),
              ),
            ),
            gap,
            DropdownButtonFormField<int?>(
                isExpanded: true,
              key: ValueKey(_every), // the chips change it from outside
              initialValue: _every,
              decoration: const InputDecoration(labelText: 'Repeats'),
              items: [
                for (final e in {..._repeats.keys, _every})
                  DropdownMenuItem(value: e, child: Text(_repeats[e] ?? 'Every $e months')),
              ],
              onChanged: (v) => setState(() => _every = v),
            ),
            if (_car != null && bills.isNotEmpty) ...[
              gap,
              DropdownButtonFormField<String?>(
                  isExpanded: true,
                key: ValueKey(shownBill),
                initialValue: shownBill,
                decoration: const InputDecoration(
                    labelText: 'Paid by (optional)', helperText: 'Renewed updates this bill\'s price'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Not linked')),
                  for (final b in bills)
                    DropdownMenuItem(
                        value: b.id,
                        child: Text('${b.category ?? 'Bill'} · ${money(b.amount)} '
                            '${b.repeatEvery == Repeat.month ? 'a month' : 'a year'}')),
                ],
                onChanged: (v) => setState(() => _bill = v),
              ),
            ],
            gap,
            TextFormField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Note (optional)', hintText: 'Policy number, garage'),
            ),
            gap,
            _photoRow(context),
            const SizedBox(height: 32),
            FilledButton(onPressed: _saving ? null : _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
