import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/features/log/log_entry_screen.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/maintenance/task_tile.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_form_screen.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<SettingsProvider>(); // redraw when units or date format change
    final vehicles = context.watch<VehicleProvider>().vehicles;
    return Scaffold(
      floatingActionButton: vehicles.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: 'cars-fab',
              onPressed: () => openCarForm(context),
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
                  title: 'No cars yet',
                  body: 'Add a car to start booking its services.',
                  actionLabel: 'Add a car',
                  onAction: () => openCarForm(context),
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

enum _CarAct { log, edit, delete }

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
    final specs = [vehicle.trim, vehicle.fuel, vehicle.gearbox, vehicle.plate]
        .where((x) => (x ?? '').isNotEmpty)
        .join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openCarForm(context, vehicle: vehicle),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if ((vehicle.nickname ?? '').isNotEmpty)
                          Text(vehicle.nickname!.toUpperCase(), style: printLabel(context, color: c.primary)),
                        Text(vehicle.displayName, style: t.headlineSmall),
                        if (specs.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(specs, style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton<_CarAct>(
                    tooltip: 'Car actions',
                    onSelected: (a) => switch (a) {
                      _CarAct.log => openLogEntry(context, vehicleId: vehicle.id),
                      _CarAct.edit => openCarForm(context, vehicle: vehicle),
                      _CarAct.delete => _delete(context),
                    },
                    itemBuilder: (ctx) => [
                      menuItem(ctx, _CarAct.log, Icons.local_gas_station_outlined, 'Log a fill-up'),
                      menuItem(ctx, _CarAct.edit, Icons.edit_outlined, 'Edit car'),
                      const PopupMenuDivider(),
                      menuItem(ctx, _CarAct.delete, Icons.delete_outline, 'Delete car', destructive: true),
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
                  _Stat(label: 'ODOMETER', value: distance(vehicle.mileage)),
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
