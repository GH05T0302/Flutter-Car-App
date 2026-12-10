import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/features/service_history/service_log.dart';
import 'package:ggt_assignment/features/service_history/service_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

/// Completed services, newest first, filterable by car.
class ServiceLogScreen extends StatefulWidget {
  const ServiceLogScreen({super.key});

  @override
  State<ServiceLogScreen> createState() => _ServiceLogScreenState();
}

class _ServiceLogScreenState extends State<ServiceLogScreen> {
  String? _vehicleId; // null = all cars

  @override
  Widget build(BuildContext context) {
    context.watch<SettingsProvider>(); // redraw when units or date format change
    final cars = context.watch<VehicleProvider>().vehicles;
    if (_vehicleId != null && !cars.any((v) => v.id == _vehicleId)) _vehicleId = null;
    final logs = context
        .watch<ServiceProvider>()
        .serviceLogs
        .where((l) => _vehicleId == null || l.vehicleId == _vehicleId)
        .toList();

    final byYear = <int, List<ServiceLog>>{};
    for (final l in logs) {
      byYear.putIfAbsent(l.completedDate.year, () => []).add(l);
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('History')),
          if (cars.length > 1)
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Row(
                  children: [
                    _chip('All cars', null),
                    for (final v in cars) _chip(v.displayName, v.id),
                  ],
                ),
              ),
            ),
          if (logs.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: EmptyState(
                  title: 'No services logged yet',
                  body: 'When you mark a job done, it lands here with its date and mileage.',
                ),
              ),
            )
          else
            for (final e in byYear.entries) ...[
              SliverToBoxAdapter(child: SectionHeader('${e.key}')),
              SliverList.separated(
                itemCount: e.value.length,
                itemBuilder: (_, i) => _LogTile(e.value[i]),
                separatorBuilder: (_, __) => const Divider(indent: 88),
              ),
            ],
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _chip(String label, String? id) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: FilterChip(
          label: Text(label),
          selected: _vehicleId == id,
          showCheckmark: false,
          onSelected: (_) => setState(() => _vehicleId = id),
        ),
      );
}

class _LogTile extends StatelessWidget {
  final ServiceLog log;
  const _LogTile(this.log);

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final late = -daysUntil(log.dueDate, now: log.completedDate);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Row(
        children: [
          DateBlock(log.completedDate, accent: c.onSurfaceVariant),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log.task, style: t.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${log.vehicleName} · ${distance(log.mileage)}',
                    style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(late > 0 ? '$late ${late == 1 ? 'day' : 'days'} late' : 'On time',
              style: t.labelMedium?.copyWith(color: late > 0 ? c.error : c.onSurfaceVariant)),
        ],
      ),
    );
  }
}
