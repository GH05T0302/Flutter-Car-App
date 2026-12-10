import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/log_math.dart';
import 'package:ggt_assignment/features/log/log_provider.dart';
import 'package:ggt_assignment/features/log/receipt_store.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

void openLogEntry(BuildContext context, {LogEntry? entry, LogKind kind = LogKind.fuel, String? vehicleId}) {
  Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => LogEntryScreen(entry: entry, kind: kind, vehicleId: vehicleId)));
}

/// Log a fill-up, a charge or a bill. Only car and total are required.
class LogEntryScreen extends StatefulWidget {
  final LogEntry? entry;
  final LogKind kind;
  final String? vehicleId;
  const LogEntryScreen({super.key, this.entry, this.kind = LogKind.fuel, this.vehicleId});

  @override
  State<LogEntryScreen> createState() => _LogEntryScreenState();
}

String _num(double v) => v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
double? _parse(String s) => parseNumber(s);

class _LogEntryScreenState extends State<LogEntryScreen> {
  final _form = GlobalKey<FormState>();
  LogEntry? get _old => widget.entry;
  bool get _editing => _old != null;

  late LogKind _kind = _old?.kind ?? widget.kind;
  late String? _vehicleId = _old?.vehicleId ?? widget.vehicleId;
  late DateTime _date = _old?.date ?? DateTime.now();
  late final _total = TextEditingController(text: _old?.amount.toStringAsFixed(2));
  late final _qty = TextEditingController(
      text: _old?.quantity == null
          ? null
          : _num(_old!.kind == LogKind.fuel ? volumeToDisplay(_old!.quantity!) : _old!.quantity!));
  String _qtyShown = '';
  final _odo = TextEditingController();
  String _odoShown = '';
  late bool _full = _old?.fullTank ?? true;
  late String _category = _old?.category ?? billCategories.first;
  late Repeat? _repeat = _old?.repeatEvery;
  late DateTime? _until = _old?.repeatUntil;
  late final _note = TextEditingController(text: _old?.note);
  XFile? _photo; // a new photo, uploaded after the entry saves
  bool _dropReceipt = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final cars = context.read<VehicleProvider>().vehicles;
    _vehicleId ??= context.read<SettingsProvider>().lastLogCar;
    // Cars may still be loading; only drop a remembered car we know is gone.
    if (cars.isNotEmpty && !cars.any((v) => v.id == _vehicleId)) _vehicleId = cars.length == 1 ? cars.first.id : null;
    // Editing keeps the entry's own reading, even none: today's mileage would be wrong for an old fill-up.
    final km = _editing ? _old!.odometer : cars.where((v) => v.id == _vehicleId).firstOrNull?.mileage;
    _qtyShown = _qty.text;
    if (km != null) _odo.text = _odoShown = '${toDisplay(km)}';
    _total.addListener(_refresh);
    _qty.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final c in [_total, _qty, _odo, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _qtyLabel => switch (_kind) {
        LogKind.charge => 'kWh',
        _ => Fmt.volume == Volume.litres ? 'Litres' : 'Gallons',
      };

  /// "£1.42 per litre" while typing.
  String? get _unitPrice {
    final total = _parse(_total.text), q = _parse(_qty.text);
    if (total == null || q == null || q <= 0) return null;
    final unit = _kind == LogKind.charge ? 'kWh' : (Fmt.volume == Volume.litres ? 'litre' : 'gallon');
    return '${money(total / q)} per $unit';
  }

  Future<DateTime?> _pick(DateTime initial, String help, {bool upToToday = false}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // A one-off entry dated ahead would vanish from the Log until that day.
    final last = !upToToday ? DateTime(2101) : (initial.isAfter(today) ? initial : today);
    return showDatePicker(context: context, initialDate: initial, firstDate: DateTime(2000), lastDate: last, helpText: help);
  }

  LogEntry _build() {
    final cars = context.read<VehicleProvider>().vehicles;
    int? odometer;
    if (_odo.text.trim().isNotEmpty) {
      // Convert only if edited, so km<->mi rounding never drifts the stored value.
      final car = cars.firstWhere((v) => v.id == _vehicleId);
      odometer = _odo.text == _odoShown ? (_old?.odometer ?? car.mileage) : fromDisplay(int.parse(_odo.text));
    }
    double? qty;
    if (_kind != LogKind.bill && _qty.text.trim().isNotEmpty) {
      qty = _qty.text == _qtyShown && _old?.kind == _kind
          ? _old!.quantity
          : (_kind == LogKind.fuel ? volumeFromDisplay(_parse(_qty.text)!) : _parse(_qty.text));
    }
    final bill = _kind == LogKind.bill;
    return LogEntry(
      id: _old?.id,
      vehicleId: _vehicleId!,
      kind: _kind,
      date: _date,
      amount: _parse(_total.text)!,
      quantity: qty,
      odometer: odometer,
      fullTank: _kind == LogKind.fuel && _full,
      category: bill ? _category : null,
      note: _note.text,
      receiptPath: _dropReceipt ? null : _old?.receiptPath,
      repeatEvery: bill ? _repeat : null,
      repeatUntil: bill && _repeat != null ? _until : null,
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final e = _build();
    final log = context.read<LogProvider>();
    final cars = context.read<VehicleProvider>();
    final settings = context.read<SettingsProvider>();
    setState(() => _saving = true);
    LogEntry saved;
    try {
      final old = _old;
      // Null once the bill has ended: then the edit just corrects it in place.
      final next = old?.repeatEvery == null ? null : priceChangeStart(old!, DateTime.now());
      if (old != null && next != null && e.repeatEvery == old.repeatEvery &&
          e.amount != old.amount && next != old.date) {
        // A new price applies from the next payment: past months keep what was really paid.
        await log.update(old.copyWith(repeatUntil: DateTime(next.year, next.month, next.day - 1)));
        saved = await log.add(LogEntry(
            vehicleId: e.vehicleId, kind: e.kind, date: next, amount: e.amount, odometer: e.odometer,
            category: e.category, note: e.note, repeatEvery: e.repeatEvery, repeatUntil: e.repeatUntil));
      } else if (_editing) {
        await log.update(e);
        saved = e;
      } else {
        saved = await log.add(e);
      }
    } catch (err) {
      debugPrint('Log save failed: $err');
      showToast(message: "Couldn't save, try again.");
      if (mounted) setState(() => _saving = false);
      return;
    }
    var note = _editing ? 'Saved' : 'Logged ${money(e.amount)}';
    if (!await _saveReceipt(log, saved)) note = "Saved, but the receipt didn't upload. Open the entry to try again.";
    await settings.setLastLogCar(e.vehicleId);
    // A higher reading moves the car on; a lower one (typo, old receipt) never moves it back.
    final car = cars.vehicles.where((v) => v.id == e.vehicleId).firstOrNull;
    if (car != null && e.odometer != null && e.odometer! > car.mileage) {
      try {
        await cars.updateVehicle(car.copyWith(mileage: e.odometer));
      } catch (err) {
        debugPrint('Odometer update failed: $err');
      }
    }
    showToast(message: note);
    if (mounted) Navigator.maybePop(context);
  }

  /// Uploads a new photo or removes a dropped one. False if the upload failed.
  Future<bool> _saveReceipt(LogProvider log, LogEntry saved) async {
    final old = _old?.receiptPath;
    try {
      if (_photo != null) {
        final path = await log.receipts.upload(saved.id!, _photo!);
        if (path != saved.receiptPath) await log.update(saved.copyWith(receiptPath: path));
      } else if (_dropReceipt && old != null) {
        await log.receipts.delete(old);
      }
      return true;
    } catch (err) {
      debugPrint('Receipt save failed: $err');
      return _photo == null; // a stray old photo is harmless; a lost new one isn't
    }
  }

  Future<void> _addReceipt() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera)),
          ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
        ]),
      ),
    );
    if (source == null) return;
    try {
      final photo = await ReceiptStore.pick(source);
      if (photo != null) setState(() => _photo = photo);
    } catch (err) {
      debugPrint('Photo pick failed: $err');
      showToast(message: "Couldn't open the ${source == ImageSource.camera ? 'camera' : 'gallery'}.");
    }
  }

  Future<void> _viewReceipt(String path) async {
    try {
      final url = await context.read<LogProvider>().receipts.signedUrl(path);
      if (!mounted) return;
      await showDialog<void>(
          context: context,
          builder: (ctx) => Dialog(child: InteractiveViewer(child: Image.network(url, fit: BoxFit.contain))));
    } catch (err) {
      debugPrint('Receipt view failed: $err');
      showToast(message: "Couldn't load the receipt. Check your connection.");
    }
  }

  Widget _receipt(BuildContext context) {
    final existing = _dropReceipt ? null : _old?.receiptPath;
    if (_photo != null) {
      return Row(children: [
        ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(File(_photo!.path), width: 64, height: 64, fit: BoxFit.cover)),
        const SizedBox(width: 12),
        const Expanded(child: Text('Receipt added')),
        IconButton(tooltip: 'Remove receipt', icon: const Icon(Icons.close), onPressed: () => setState(() => _photo = null)),
      ]);
    }
    if (existing != null) {
      return Row(children: [
        const Icon(Icons.receipt_outlined),
        const SizedBox(width: 12),
        Expanded(child: TextButton(onPressed: () => _viewReceipt(existing), child: const Text('View receipt'))),
        IconButton(tooltip: 'Replace receipt', icon: const Icon(Icons.photo_camera_outlined), onPressed: _addReceipt),
        IconButton(
            tooltip: 'Remove receipt', icon: const Icon(Icons.close), onPressed: () => setState(() => _dropReceipt = true)),
      ]);
    }
    return OutlinedButton.icon(
        onPressed: _addReceipt, icon: const Icon(Icons.photo_camera_outlined), label: const Text('Add receipt'));
  }

  Future<void> _delete() async {
    final ok = await confirmDestructive(context,
        title: 'Delete this entry?', body: 'It will be removed from the Log and your totals.', action: 'Delete');
    if (!ok || !mounted) return;
    try {
      await context.read<LogProvider>().remove(_old!.id!);
      if (mounted) Navigator.maybePop(context);
    } catch (err) {
      debugPrint('Log delete failed: $err');
      showToast(message: "Couldn't delete, try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final cars = context.watch<VehicleProvider>().vehicles;
    // Cars can arrive after the form opens: prefill the reading once they do.
    final car = cars.where((v) => v.id == _vehicleId).firstOrNull;
    if (!_editing && _odoShown.isEmpty && _odo.text.isEmpty && car != null) {
      _odo.text = _odoShown = '${toDisplay(car.mileage)}';
    }
    const gap = SizedBox(height: 16);

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Edit entry' : 'Log'),
        actions: [
          if (_editing) IconButton(tooltip: 'Delete entry', icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            SegmentedButton<LogKind>(
              segments: const [
                ButtonSegment(value: LogKind.fuel, label: Text('Fuel'), icon: Icon(Icons.local_gas_station_outlined)),
                ButtonSegment(value: LogKind.charge, label: Text('Charge'), icon: Icon(Icons.bolt_outlined)),
                ButtonSegment(value: LogKind.bill, label: Text('Bill'), icon: Icon(Icons.receipt_long_outlined)),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              initialValue: _vehicleId,
              decoration: const InputDecoration(labelText: 'Car'),
              items: [for (final v in cars) DropdownMenuItem(value: v.id, child: Text(v.nickname ?? v.displayName))],
              onChanged: (v) => setState(() {
                _vehicleId = v;
                final km = cars.firstWhere((c) => c.id == v).mileage;
                if (!_editing) _odo.text = _odoShown = '${toDisplay(km)}';
              }),
              validator: (v) => v == null ? 'Choose which car this is for' : null,
            ),
            gap,
            InkWell(
              onTap: () async {
                final d = await _pick(_date, 'Date', upToToday: _kind != LogKind.bill || _repeat == null);
                if (d != null) setState(() => _date = DateTime(d.year, d.month, d.day, _date.hour, _date.minute));
              },
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Date', suffixIcon: Icon(Icons.calendar_today_outlined)),
                child: Text(longDate(_date), style: t.bodyLarge),
              ),
            ),
            gap,
            TextFormField(
              controller: _total,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: InputDecoration(labelText: 'Total', prefixText: Fmt.currency),
              validator: (v) => (_parse(v ?? '') ?? -1) < 0 ? 'Enter what you paid' : null,
            ),
            if (_kind != LogKind.bill) ...[
              gap,
              TextFormField(
                controller: _qty,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                decoration: InputDecoration(labelText: _qtyLabel, helperText: _unitPrice),
                validator: (v) => (v ?? '').trim().isEmpty || (_parse(v!) ?? -1) >= 0 ? null : 'Enter a number',
              ),
            ],
            gap,
            TextFormField(
              controller: _odo,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: 'Odometer', suffixText: unitLabel),
            ),
            if (_kind == LogKind.fuel)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Filled the tank'),
                subtitle: const Text('Needed for accurate fuel economy'),
                value: _full,
                onChanged: (v) => setState(() => _full = v),
              ),
            if (_kind == LogKind.bill) ...[
              gap,
              DropdownButtonFormField<String>(
                initialValue: billCategories.contains(_category) ? _category : 'Other',
                decoration: const InputDecoration(labelText: 'Category'),
                items: [for (final b in billCategories) DropdownMenuItem(value: b, child: Text(b))],
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 24),
              Text('REPEATS', style: printLabel(context)),
              const SizedBox(height: 8),
              SegmentedButton<Repeat?>(
                segments: const [
                  ButtonSegment(value: null, label: Text('No')),
                  ButtonSegment(value: Repeat.month, label: Text('Every month')),
                  ButtonSegment(value: Repeat.year, label: Text('Every year')),
                ],
                selected: {_repeat},
                onSelectionChanged: (s) => setState(() => _repeat = s.first),
              ),
              if (_repeat != null) ...[
                gap,
                InkWell(
                  onTap: () async {
                    final d = await _pick(_until ?? _date.add(const Duration(days: 365)), 'Until');
                    if (d != null) setState(() => _until = d);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Until (optional)',
                      suffixIcon: _until == null
                          ? const Icon(Icons.calendar_today_outlined)
                          : IconButton(
                              tooltip: 'No end date',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() => _until = null)),
                    ),
                    child: Text(_until == null ? 'Keeps repeating' : longDate(_until!), style: t.bodyLarge),
                  ),
                ),
              ],
            ],
            gap,
            TextFormField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Note (optional)', hintText: 'Shell, M4'),
            ),
            gap,
            _receipt(context),
            const SizedBox(height: 32),
            FilledButton(onPressed: _saving ? null : _save, child: const Text('Save')),
            if (cars.isEmpty) ...[
              const SizedBox(height: 12),
              Text('Add a car first.', style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
            ],
          ],
        ),
      ),
    );
  }
}
