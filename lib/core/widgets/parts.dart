import 'package:flutter/material.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';

/// Pill showing "In 12 days" / "3 days overdue", coloured by urgency.
class DueBadge extends StatelessWidget {
  final DateTime due;
  const DueBadge(this.due, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final s = context.status;
    final (bg, fg) = switch (dueState(due)) {
      DueState.overdue => (c.errorContainer, c.onErrorContainer),
      DueState.soon => (s.soonContainer, s.onSoonContainer),
      DueState.later => (c.surfaceContainerHigh, c.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(relativeDue(due),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg)),
    );
  }
}

/// Day number over a printed month, like the tear-off date on a job card.
class DateBlock extends StatelessWidget {
  final DateTime date;
  final Color? accent;
  const DateBlock(this.date, {super.key, this.accent});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        border: Border.all(color: c.outlineVariant),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(monthShort(date), style: printLabel(context, color: accent ?? c.primary)),
          Text(dayNumber(date),
              style: archivo(22, 750, width: 90, height: 1.1).copyWith(color: c.onSurface)),
        ],
      ),
    );
  }
}

/// A printed field label with its value on a ruled line ("VEHICLE  Toyota Corolla").
class RuledField extends StatelessWidget {
  final String label;
  final String value;
  final Color rule;
  const RuledField({super.key, required this.label, required this.value, required this.rule});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: rule))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(width: 76, child: Text(label, style: printLabel(context))),
          Expanded(
            child: Text(value,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// Section heading inside a scrolling page.
class SectionHeader extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionHeader(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 12, 8),
        child: Row(
          children: [
            Expanded(child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

/// Calm empty state: what is missing, why it matters, and the one action that fixes it.
class EmptyState extends StatelessWidget {
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(body,
              style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
              textAlign: TextAlign.center),
          if (actionLabel != null) ...[
            const SizedBox(height: 24),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// Asks before an action that cannot be undone. Returns true when confirmed.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final c = Theme.of(context).colorScheme;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: c.error),
          child: Text(action),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// A menu row: icon and label, in red when it destroys something.
PopupMenuItem<T> menuItem<T>(BuildContext context, T value, IconData icon, String label,
    {bool destructive = false}) {
  final c = Theme.of(context).colorScheme;
  final ink = destructive ? c.error : c.onSurface;
  return PopupMenuItem<T>(
    value: value,
    height: 48,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(children: [
      Icon(icon, size: 20, color: destructive ? c.error : c.onSurfaceVariant),
      const SizedBox(width: 14),
      Text(label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ink)),
    ]),
  );
}
