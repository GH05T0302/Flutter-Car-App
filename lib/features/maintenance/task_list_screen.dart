import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/maintenance/task_tile.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

/// Every booked job, grouped by urgency.
class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<SettingsProvider>(); // redraw when units or date format change
    final tasks = context.watch<MaintenanceProvider>().tasks;
    final hasCars = context.watch<VehicleProvider>().vehicles.isNotEmpty;
    final groups = <String, List<MaintenanceTask>>{
      'Overdue': tasks.where((t) => dueState(t.dueDate) == DueState.overdue).toList(),
      'This week': tasks.where((t) => dueState(t.dueDate) == DueState.soon).toList(),
      'Later': tasks.where((t) => dueState(t.dueDate) == DueState.later).toList(),
    }..removeWhere((_, v) => v.isEmpty);

    return Scaffold(
      floatingActionButton: hasCars && tasks.isNotEmpty
          ? FloatingActionButton.extended(
              heroTag: 'schedule-fab',
              onPressed: () => openTaskEditor(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New job'),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Schedule')),
          if (tasks.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: EmptyState(
                  title: 'Nothing booked',
                  body: hasCars
                      ? 'Book a job. ${reminderNote()}'
                      : 'Add a car on the Cars tab first, then book its jobs here.',
                  actionLabel: hasCars ? 'New job' : null,
                  onAction: hasCars ? () => openTaskEditor(context) : null,
                ),
              ),
            )
          else
            for (final e in groups.entries) ...[
              SliverToBoxAdapter(
                child: SectionHeader(e.key,
                    trailing: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text('${e.value.length}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    )),
              ),
              SliverList.separated(
                itemCount: e.value.length,
                itemBuilder: (_, i) => TaskTile(e.value[i]),
                separatorBuilder: (_, __) => const Divider(indent: 88),
              ),
            ],
          if (tasks.isNotEmpty) const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }
}
