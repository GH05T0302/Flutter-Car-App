import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/core/widgets/parts.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';

/// The signature element: the "next service due" sticker a mechanic leaves on
/// the windscreen. It settles into place once when it appears.
class ServiceSticker extends StatelessWidget {
  final MaintenanceTask? task;
  final VoidCallback? onDone;
  final VoidCallback? onSnooze;
  final VoidCallback? onOpen;
  final VoidCallback? onBook;
  // Blank-sticker variant: what to say and offer when nothing is booked.
  final String emptyTitle, emptyAction;
  final String? emptyBody;

  const ServiceSticker({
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
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Transform.rotate(
        angle: -0.75 * math.pi / 180,
        child: Transform.scale(scale: 1.03 - 0.03 * t, child: _face(context, lift: 1 - t, child: child!)),
      ),
      child: task == null ? _empty(context) : _filled(context, task!),
    );
  }

  Widget _face(BuildContext context, {required double lift, required Widget child}) {
    final c = Theme.of(context).colorScheme;
    final s = context.status;
    return Container(
      decoration: BoxDecoration(
        color: s.stickerFace,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: s.stickerRule),
        boxShadow: [
          BoxShadow(
            color: c.shadow.withValues(alpha: 0.10 + 0.08 * lift),
            offset: Offset(0, 4 + 10 * lift),
            blurRadius: 14 + 18 * lift,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        child,
        // Thin print rule just inside the die-cut edge.
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: s.stickerRule.withValues(alpha: 0.7)),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _band(BuildContext context, String label, Color color, Color onColor) {
    return Container(
      color: color,
      padding: const EdgeInsets.fromLTRB(18, 11, 18, 10),
      child: Text(label, style: printLabel(context, color: onColor).copyWith(fontSize: 12)),
    );
  }

  Widget _filled(BuildContext context, MaintenanceTask task) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final overdue = dueState(task.dueDate) == DueState.overdue;
    final rule = context.status.stickerRule;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _band(context, overdue ? 'SERVICE OVERDUE' : 'NEXT SERVICE DUE',
                overdue ? StatusColors.bandRed : StatusColors.bandBlue, Colors.white),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(longDate(task.dueDate),
                      style: t.displaySmall?.copyWith(color: overdue ? c.error : c.onSurface)),
                  const SizedBox(height: 10),
                  DueBadge(task.dueDate),
                  const SizedBox(height: 14),
                  RuledField(label: 'VEHICLE', value: task.vehicleName, rule: rule),
                  RuledField(label: 'JOB', value: task.task, rule: rule),
                  RuledField(label: 'DUE AT', value: distance(task.mileage), rule: rule),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: LayoutBuilder(builder: (context, box) {
                final done = FilledButton.icon(
                  onPressed: onDone,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Mark done'),
                );
                final snooze = OutlinedButton(onPressed: onSnooze, child: const Text('Snooze a week'));
                // Large text or narrow screens: stack instead of squeezing the labels.
                if (MediaQuery.textScalerOf(context).scale(16) > 18 || box.maxWidth < 320) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [done, const SizedBox(height: 8), snooze],
                  );
                }
                return Row(children: [Expanded(child: done), const SizedBox(width: 10), snooze]);
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _band(context, 'NEXT SERVICE DUE', StatusColors.bandBlue, Colors.white),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(emptyTitle, style: t.headlineMedium),
              const SizedBox(height: 6),
              Text(emptyBody ?? 'Add the next job. ${reminderNote()}', style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
              const SizedBox(height: 10),
              for (final f in const ['VEHICLE', 'JOB', 'DUE AT'])
                RuledField(label: f, value: '', rule: context.status.stickerRule),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onBook,
                icon: const Icon(Icons.add_rounded),
                label: Text(emptyAction),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
