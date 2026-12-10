import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

/// The monthly check-in: one odometer field per car. A lower reading is refused.
Future<void> showOdometerSheet(BuildContext context) => showModalBottomSheet<void>(
    context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => const _OdometerSheet());

class _OdometerSheet extends StatefulWidget {
  const _OdometerSheet();
  @override
  State<_OdometerSheet> createState() => _OdometerSheetState();
}

class _OdometerSheetState extends State<_OdometerSheet> {
  final _form = GlobalKey<FormState>();
  late final _cars = context.read<VehicleProvider>().vehicles;
  late final _fields = {for (final v in _cars) v.id!: TextEditingController(text: '${toDisplay(v.mileage)}')};
  bool _saving = false;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cars = context.read<VehicleProvider>();
    final settings = context.read<SettingsProvider>();
    setState(() => _saving = true);
    try {
      for (final v in _cars) {
        final text = _fields[v.id]!.text;
        if (text == '${toDisplay(v.mileage)}') continue; // untouched: no km<->mi rounding drift
        await cars.updateVehicle(v.copyWith(mileage: fromDisplay(int.parse(text))));
        await settings.markReading(v.id!);
      }
    } catch (err) {
      debugPrint('Odometer check-in failed: $err');
      showToast(message: "Couldn't save, try again.");
      if (mounted) setState(() => _saving = false);
      return;
    }
    showToast(message: 'Odometer updated');
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("What's on the clock?", style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              for (final v in _cars) ...[
                TextFormField(
                  controller: _fields[v.id],
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: v.nickname ?? v.displayName, suffixText: unitLabel),
                  validator: (s) {
                    final n = int.tryParse(s ?? '');
                    if (n == null) return 'Enter the reading';
                    if (s != '${toDisplay(v.mileage)}' && fromDisplay(n) < v.mileage) {
                      return "That's lower than the "
                          '${NumberFormat.decimalPattern().format(toDisplay(v.mileage))} $unitLabel already recorded';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              FilledButton(onPressed: _saving ? null : _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
