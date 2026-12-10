import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';

/// The car's paint, chosen in its form or picked for it once.
Color paintFor(BuildContext context, String carId) =>
    paints[context.watch<SettingsProvider>().paintOf(carId, paints.length)].color;

/// Home's lead card: the next job, painted in its car's colour, the day count as the headline spec.
/// It settles in once when it appears.
class LeadCard extends StatelessWidget {
  final MaintenanceTask? task;
  final VoidCallback? onDone, onSnooze, onOpen, onBook;
  // Empty variant: what to say and offer when nothing is booked.
  final String emptyTitle, emptyAction;
  final String? emptyBody;

  const LeadCard({
    super.key,
    required this.task,
    this.onDone,
    this.onSnooze,
    this.onOpen,
    this.onBook,
    this.emptyTitle = 'Nothing booked',
    this.emptyBody, // defaults to the reminder promise
    this.emptyAction = 'New job',
  });

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) =>
          Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child)),
      child: task == null ? _empty(context) : _filled(context, task!),
    );
  }

  Widget _filled(BuildContext context, MaintenanceTask task) {
    final t = Theme.of(context).textTheme;
    final paint = paintFor(context, task.vehicleId);
    const ink = Colors.white;
    final soft = Colors.white.withValues(alpha: 0.78);
    final days = daysUntil(task.dueDate);
    final (figure, unit) = switch (days) {
      0 => ('Today', ''),
      1 => ('1', 'day'),
      -1 => ('1', 'day overdue'),
      < 0 => ('${-days}', 'days overdue'),
      _ => ('$days', 'days'),
    };
    return Material(
      color: paint,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${task.task} · ${task.vehicleName}',
                  style: t.titleMedium?.copyWith(color: ink), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 18),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 10,
                children: [
                  Text(figure, style: (days == 0 ? t.displayMedium : t.displayLarge)?.copyWith(color: ink)),
                  if (unit.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(unit, style: t.headlineSmall?.copyWith(color: soft, fontWeight: FontWeight.w400)),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                [longDate(task.dueDate), if (task.mileage > 0) 'or at ${distance(task.mileage)}'].join(' · '),
                style: t.bodyMedium?.copyWith(color: soft),
              ),
              const SizedBox(height: 22),
              LayoutBuilder(builder: (context, box) {
                final done = FilledButton.icon(
                  onPressed: onDone,
                  style: FilledButton.styleFrom(backgroundColor: ink, foregroundColor: paint),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Mark done'),
                );
                final snooze = TextButton(
                  onPressed: onSnooze,
                  style: TextButton.styleFrom(foregroundColor: ink, minimumSize: const Size(64, 52)),
                  child: const Text('Snooze a week'),
                );
                // Large text or narrow screens: stack instead of squeezing the labels.
                if (MediaQuery.textScalerOf(context).scale(16) > 18 || box.maxWidth < 320) {
                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [done, snooze]);
                }
                return Row(children: [Expanded(child: done), const SizedBox(width: 8), snooze]);
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(emptyTitle, style: t.headlineMedium),
            const SizedBox(height: 8),
            Text(emptyBody ?? 'Add the next job. ${reminderNote()}',
                style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: 22),
            FilledButton.icon(onPressed: onBook, icon: const Icon(Icons.add_rounded), label: Text(emptyAction)),
          ],
        ),
      ),
    );
  }
}
