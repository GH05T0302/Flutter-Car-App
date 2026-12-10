import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/maintenance/task_tile.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vehicles = context.watch<VehicleProvider>().vehicles;
    return Scaffold(
      floatingActionButton: vehicles.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showVehicleSheet(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add car'),
            ),
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Cars')),
          if (vehicles.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: EmptyState(
                  icon: Icons.directions_car_outlined,
                  title: 'No cars yet',
                  body: 'Add a car to start booking its services.',
                  actionLabel: 'Add a car',
                  onAction: () => showVehicleSheet(context),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              sliver: SliverList.separated(
                itemCount: vehicles.length,
                itemBuilder: (_, i) => _VehicleCard(vehicles[i]),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
              ),
            ),
        ],
      ),
    );
  }
}

enum _CarAct { edit, delete }

class _VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  const _VehicleCard(this.vehicle);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final jobs =
        context.watch<MaintenanceProvider>().tasks.where((x) => x.vehicleId == vehicle.id).toList();
    final next = jobs.isEmpty ? null : jobs.first;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showVehicleSheet(context, vehicle: vehicle),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(vehicle.displayName, style: t.headlineSmall),
                  ),
                  PopupMenuButton<_CarAct>(
                    tooltip: 'Car actions',
                    onSelected: (a) => a == _CarAct.edit
                        ? showVehicleSheet(context, vehicle: vehicle)
                        : _delete(context),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                          value: _CarAct.edit,
                          child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Edit'))),
                      PopupMenuItem(
                          value: _CarAct.delete,
                          child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete'))),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 24,
                runSpacing: 8,
                children: [
                  _Stat(label: 'YEAR', value: '${vehicle.year}'),
                  _Stat(label: 'ODOMETER', value: km(vehicle.mileage)),
                  _Stat(label: 'BOOKED JOBS', value: '${jobs.length}'),
                ],
              ),
              const SizedBox(height: 14),
              if (next == null)
                Text('No jobs booked', style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant))
              else
                Row(
                  children: [
                    Expanded(
                      child: Text('Next: ${next.task}',
                          style: t.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: 8),
                    DueBadge(next.dueDate),
                    const SizedBox(width: 12),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final p = context.read<VehicleProvider>();
    final ok = await confirmDestructive(context,
        title: 'Delete ${vehicle.displayName}?',
        body: 'Its booked jobs and its whole service history will be deleted too. This can\'t be undone.',
        action: 'Delete car');
    if (ok) await runAction(() => p.removeVehicle(vehicle), done: '${vehicle.displayName} deleted');
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: printLabel(context)),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      );
}

/// Add or edit a car in a bottom sheet.
Future<void> showVehicleSheet(BuildContext context, {Vehicle? vehicle}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _VehicleForm(vehicle: vehicle, provider: context.read<VehicleProvider>()),
  );
}

class _VehicleForm extends StatefulWidget {
  final Vehicle? vehicle;
  final VehicleProvider provider;
  const _VehicleForm({this.vehicle, required this.provider});

  @override
  State<_VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<_VehicleForm> {
  final _form = GlobalKey<FormState>();
  late final _make = TextEditingController(text: widget.vehicle?.make);
  late final _model = TextEditingController(text: widget.vehicle?.model);
  late final _year = TextEditingController(text: widget.vehicle?.year.toString());
  late final _mileage = TextEditingController(text: widget.vehicle?.mileage.toString());
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_make, _model, _year, _mileage]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v, String what) => (v == null || v.trim().isEmpty) ? 'Enter the $what' : null;

  String? _yearCheck(String? v) {
    final y = int.tryParse(v ?? '');
    final max = DateTime.now().year + 1;
    if (y == null || y < 1900 || y > max) return 'Enter a year between 1900 and $max';
    return null;
  }

  String? _kmCheck(String? v) {
    final k = int.tryParse(v ?? '');
    if (k == null || k < 0) return 'Enter the odometer reading in km';
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final v = Vehicle(
      id: widget.vehicle?.id,
      make: _make.text.trim(),
      model: _model.text.trim(),
      year: int.parse(_year.text),
      mileage: int.parse(_mileage.text),
    );
    final editing = widget.vehicle != null;
    final ok = await runAction(
      () => editing ? widget.provider.updateVehicle(v) : widget.provider.addVehicle(v),
      done: editing ? 'Saved ${v.displayName}' : 'Added ${v.displayName}',
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.vehicle != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(editing ? 'Edit car' : 'Add a car', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _make,
                    autofocus: !editing,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Make', hintText: 'Toyota'),
                    validator: (v) => _required(v, 'make'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _model,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Model', hintText: 'Corolla'),
                    validator: (v) => _required(v, 'model'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _year,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Year'),
                    validator: _yearCheck,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _mileage,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Odometer', suffixText: 'km'),
                    validator: _kmCheck,
                    onFieldSubmitted: (_) => _save(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(editing ? 'Save changes' : 'Add car'),
            ),
          ],
        ),
      ),
    );
  }
}
