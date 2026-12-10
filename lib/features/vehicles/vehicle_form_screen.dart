import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/features/maintenance/task_tile.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:ggt_assignment/features/vehicles/vpic.dart';

/// Add or edit a car.
void openCarForm(BuildContext context, {Vehicle? vehicle}) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => VehicleFormScreen(vehicle: vehicle)));
}

class VehicleFormScreen extends StatefulWidget {
  final Vehicle? vehicle;
  const VehicleFormScreen({super.key, this.vehicle});

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _form = GlobalKey<FormState>();
  late final Vehicle? _v = widget.vehicle;
  late final _vin = TextEditingController(text: _v?.vin);
  late final _make = TextEditingController(text: _v?.make);
  late final _model = TextEditingController(text: _v?.model);
  late final _trim = TextEditingController(text: _v?.trim);
  late final _engine = TextEditingController(text: _v?.engine);
  late final _plate = TextEditingController(text: _v?.plate);
  late final _colour = TextEditingController(text: _v?.colour);
  late final _nickname = TextEditingController(text: _v?.nickname);
  late final _odometer = TextEditingController(text: _v == null ? '' : '${toDisplay(_v.mileage)}');
  late final String _odometerShown = _odometer.text;
  late int? _year = _v?.year;
  late String? _fuel = _v?.fuel;
  late String? _gearbox = _v?.gearbox;
  bool _saving = false, _decoding = false, _offline = false;

  bool get _editing => _v != null;

  @override
  void dispose() {
    for (final c in [_vin, _make, _model, _trim, _engine, _plate, _colour, _nickname, _odometer]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<Iterable<String>> _lookup(Future<List<String>> Function() load, String typed) async {
    try {
      final all = await load();
      if (_offline) setState(() => _offline = false);
      final q = typed.trim().toLowerCase();
      if (q.isEmpty) return all.take(40);
      final starts = all.where((n) => n.toLowerCase().startsWith(q));
      final contains = all.where((n) => !n.toLowerCase().startsWith(q) && n.toLowerCase().contains(q));
      return [...starts, ...contains].take(40);
    } catch (e) {
      debugPrint('vPIC lookup failed: $e');
      if (!_offline && mounted) setState(() => _offline = true);
      return const [];
    }
  }

  Future<void> _decodeVin() async {
    FocusScope.of(context).unfocus();
    setState(() => _decoding = true);
    try {
      final info = await Vpic.decodeVin(_vin.text);
      if (!mounted) return;
      if (info == null) {
        showToast(message: "I couldn't find that VIN. Fill the car in below instead.");
        return;
      }
      setState(() {
        _make.text = info.make;
        if (info.model != null) _model.text = info.model!;
        if (info.year != null && info.year! >= _firstYear && info.year! <= _lastYear) _year = info.year;
        if (info.trim != null) _trim.text = info.trim!;
        if (info.engine != null) _engine.text = info.engine!;
        _fuel = info.fuel ?? _fuel;
        _gearbox = info.gearbox ?? _gearbox;
      });
      showToast(message: 'Found it: ${[info.year, info.make, info.model, info.trim].whereType<Object>().join(' ')}');
    } catch (e) {
      debugPrint('VIN decode failed: $e');
      showToast(message: "Couldn't reach the VIN lookup. Check your connection, or fill it in below.");
    } finally {
      if (mounted) setState(() => _decoding = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    // Only convert the odometer if it was edited, so km<->mi rounding never drifts it.
    final km = _odometer.text == _odometerShown && _v != null
        ? _v.mileage
        : fromDisplay(int.parse(_odometer.text));
    final v = Vehicle(
      id: _v?.id,
      make: _make.text.trim(),
      model: _model.text.trim(),
      year: _year!,
      mileage: km,
      vin: _vin.text.toUpperCase(),
      trim: _trim.text,
      engine: _engine.text,
      fuel: _fuel,
      gearbox: _gearbox,
      plate: _plate.text.toUpperCase(),
      colour: _colour.text,
      nickname: _nickname.text,
    );
    final p = context.read<VehicleProvider>();
    final ok = await runAction(
      () => _editing ? p.updateVehicle(v) : p.addVehicle(v),
      done: _editing ? 'Saved ${v.displayName}' : 'Added ${v.displayName}',
    );
    if (!mounted) return;
    // A changed mileage counts as this month's reading for the odometer check.
    if (ok && _editing && v.mileage != _v!.mileage) await context.read<SettingsProvider>().markReading(v.id!);
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  static const _firstYear = 1950;
  static int get _lastYear => DateTime.now().year + 1;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final vinReady = _vin.text.trim().length == 17;

    Widget label(String s) => Padding(
          padding: const EdgeInsets.fromLTRB(0, 24, 0, 10),
          child: Text(s, style: groupLabel(context)),
        );
    const gap = SizedBox(height: 12);

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit car' : 'Add a car')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving…' : (_editing ? 'Save changes' : 'Add car')),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            label('Find it by VIN'),
            TextFormField(
              controller: _vin,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9-]')), LengthLimitingTextInputFormatter(20)],
              decoration: InputDecoration(
                labelText: 'VIN / chassis number (optional)',
                helperText: '17-character VINs fill in the rest. Shorter chassis numbers are saved as typed.',
                helperMaxLines: 2,
                suffixIcon: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _decoding
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                        )
                      : TextButton(onPressed: vinReady ? _decodeVin : null, child: const Text('Look up')),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),

            label('Car'),
            DropdownButtonFormField<int>(
                isExpanded: true,
              key: ValueKey('year-$_year'), // re-reads the value when a VIN lookup sets it
              initialValue: _year,
              menuMaxHeight: 360,
              decoration: const InputDecoration(labelText: 'Year'),
              items: [
                for (var y = _lastYear; y >= _firstYear; y--) DropdownMenuItem(value: y, child: Text('$y')),
              ],
              onChanged: (y) => setState(() => _year = y),
              validator: (y) => y == null ? 'Choose the year' : null,
            ),
            gap,
            _Lookup(
              controller: _make,
              hint: 'Make',
              options: (q) => _lookup(Vpic.makes, q),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the make' : null,
            ),
            gap,
            _Lookup(
              controller: _model,
              hint: 'Model',
              options: (q) => _make.text.trim().isEmpty
                  ? Future.value(const <String>[])
                  : _lookup(() => Vpic.models(_make.text.trim(), _year), q),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the model' : null,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                _offline
                    ? "Can't load the car list right now. Type the make and model yourself."
                    : 'Not in the list? Type it in. The list uses US model names.',
                style: t.bodySmall?.copyWith(color: c.onSurfaceVariant),
              ),
            ),
            gap,
            TextFormField(
              controller: _trim,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Trim / variant', hintText: 'e.g. 1.3 EX'),
            ),

            label('Drivetrain'),
            TextFormField(
              controller: _engine,
              decoration: const InputDecoration(labelText: 'Engine', hintText: 'e.g. 1.3L 4-cyl'),
            ),
            gap,
            _Choice(hint: 'Fuel', value: _fuel, items: fuels, onChanged: (v) => setState(() => _fuel = v)),
            gap,
            _Choice(hint: 'Gearbox', value: _gearbox, items: gearboxes, onChanged: (v) => setState(() => _gearbox = v)),

            label('Odometer'),
            TextFormField(
              controller: _odometer,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: 'Current reading', suffixText: unitLabel),
              validator: (v) => int.tryParse(v ?? '') == null ? 'Enter the odometer reading' : null,
            ),

            label('Your car'),
            TextFormField(
              controller: _nickname,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nickname (optional)', hintText: "e.g. Mum's car"),
            ),
            gap,
            TextFormField(
              controller: _plate,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Number plate'),
            ),
            gap,
            TextFormField(
              controller: _colour,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Colour (as registered)'),
            ),
            if (_editing) ...[
              label('Paint in the app'),
              _PaintPicker(carId: widget.vehicle!.id!),
            ],
          ],
        ),
      ),
    );
  }
}

/// The car's paint in the app: its lead card and swatch. Saved on this phone as soon as it's tapped.
class _PaintPicker extends StatelessWidget {
  final String carId;
  const _PaintPicker({required this.carId});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final chosen = settings.paintOf(carId, paints.length);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 6, runSpacing: 6, children: [
      for (var i = 0; i < paints.length; i++)
        Tooltip(
          message: paints[i].name,
          child: Semantics(
            label: paints[i].name,
            selected: i == chosen,
            button: true,
            child: InkResponse(
              onTap: () => settings.setPaint(carId, i),
              radius: 26,
              child: Padding(padding: const EdgeInsets.all(6), child: PaintSwatch(paints[i].color, size: 36, selected: i == chosen)),
            ),
          ),
        ),
      ]),
      const SizedBox(height: 4),
      Text(paints[chosen].name, style: Theme.of(context).textTheme.bodyMedium),
    ]);
  }
}

/// A text field that suggests from a list but accepts anything typed.
class _Lookup extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final Future<Iterable<String>> Function(String query) options;
  final FormFieldValidator<String>? validator;
  const _Lookup({required this.controller, required this.hint, required this.options, this.validator});

  @override
  State<_Lookup> createState() => _LookupState();
}

class _LookupState extends State<_Lookup> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focus,
      optionsBuilder: (v) => widget.options(v.text),
      fieldViewBuilder: (context, controller, focus, onSubmitted) => TextFormField(
        controller: controller,
        focusNode: focus,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: widget.hint, suffixIcon: const Icon(Icons.search_rounded)),
        validator: widget.validator,
        onFieldSubmitted: (_) => onSubmitted(),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          color: c.surfaceContainerLowest,
          elevation: 8,
          shadowColor: c.shadow.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.7)),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 280, maxWidth: MediaQuery.of(context).size.width - 40),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 6),
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (_, i) {
                final o = options.elementAt(i);
                return ListTile(dense: true, title: Text(o), onTap: () => onSelected(o));
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const _Choice({required this.hint, required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
      isExpanded: true,
        key: ValueKey('$hint-$value'),
        initialValue: items.contains(value) ? value : null,
        decoration: InputDecoration(labelText: hint),
        items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i))],
        onChanged: onChanged,
      );
}
