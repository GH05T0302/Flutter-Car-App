import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/log_entry_screen.dart';
import 'package:ggt_assignment/features/log/log_math.dart';
import 'package:ggt_assignment/features/log/log_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

/// Insurance, road tax, finance… everything that repeats and hasn't ended.
class RepeatingCostsScreen extends StatelessWidget {
  const RepeatingCostsScreen({super.key});

  Future<void> _end(BuildContext context, LogEntry e) async {
    final n = DateTime.now();
    try {
      await context.read<LogProvider>().update(e.copyWith(repeatUntil: DateTime(n.year, n.month, n.day)));
      showToast(message: '${e.category ?? 'Bill'} ended. Past payments stay in your totals.');
    } catch (err) {
      debugPrint('End repeating cost failed: $err');
      showToast(message: "Couldn't save, try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final cars = context.watch<VehicleProvider>().vehicles;
    final live = context
        .watch<LogProvider>()
        .entries
        .where((e) => e.repeatEvery != null && (e.repeatUntil == null || !e.repeatUntil!.isBefore(today)))
        .toList();
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Repeating costs')),
      body: live.isEmpty
          ? const Center(
              child: EmptyState(
                title: 'Nothing repeating',
                body: 'Log a bill and set it to repeat every month or year, and it shows up here.',
              ),
            )
          : ListView.separated(
              itemCount: live.length,
              separatorBuilder: (_, __) => const Divider(indent: 20),
              itemBuilder: (_, i) {
                final e = live[i];
                final car = cars.where((v) => v.id == e.vehicleId).map((v) => v.nickname ?? v.displayName).firstOrNull;
                final per = e.repeatEvery == Repeat.month ? 'month' : 'year';
                return ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
                  title: Text([e.category ?? 'Bill', if (car != null) car].join(' · ')),
                  subtitle: Text([
                    '${money(e.amount)} a $per',
                    if (nextOccurrence(e, today) case final n?) 'next ${longDate(n)}',
                  ].join(' · ')),
                  trailing: PopupMenuButton<bool>(
                    tooltip: 'Actions',
                    onSelected: (edit) => edit ? openLogEntry(context, entry: e) : _end(context, e),
                    itemBuilder: (ctx) => [
                      menuItem(ctx, true, Icons.edit_outlined, 'Edit'),
                      menuItem(ctx, false, Icons.event_busy_outlined, 'End now', destructive: true),
                    ],
                  ),
                  onTap: () => openLogEntry(context, entry: e),
                  iconColor: c.onSurfaceVariant,
                );
              },
            ),
    );
  }
}
