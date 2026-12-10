import 'package:flutter/material.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';

/// "In 12 days" / "3 days overdue" as plain text, coloured only when it is late or close.
class DueBadge extends StatelessWidget {
  final DateTime due;
  const DueBadge(this.due, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final ink = switch (dueState(due)) {
      DueState.overdue => c.error,
      DueState.soon => context.status.soon,
      DueState.later => c.onSurfaceVariant,
    };
    return Text(relativeDue(due), style: Theme.of(context).textTheme.labelMedium?.copyWith(color: ink));
  }
}

/// The day as a light wide numeral over its month, like a spec figure.
class DateBlock extends StatelessWidget {
  final DateTime date;
  final Color? accent;
  const DateBlock(this.date, {super.key, this.accent});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return SizedBox(
      width: 48,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(dayNumber(date),
              style: archivo(26, 300, width: 125, height: 1.05, spacing: -0.8).copyWith(color: c.onSurface)),
          Text(monthShort(date), style: groupLabel(context, color: accent)),
        ],
      ),
    );
  }
}

/// White grouped section on the ground: rows separated by hairlines inset to the text.
class Grouped extends StatelessWidget {
  final List<Widget> children;
  final double indent;
  final EdgeInsetsGeometry margin;
  const Grouped({super.key, required this.children, this.indent = 16, this.margin = const EdgeInsets.symmetric(horizontal: 16)});

  @override
  Widget build(BuildContext context) => Padding(
        padding: margin,
        child: Card(
          child: Column(children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(indent: indent, height: 1),
              children[i],
            ],
          ]),
        ),
      );
}

/// A car's paint as a small round swatch.
class PaintSwatch extends StatelessWidget {
  final Color color;
  final double size;
  final bool selected;
  const PaintSwatch(this.color, {super.key, this.size = 14, this.selected = false});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: selected ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 2.5) : null,
        ),
      );
}

/// Section heading inside a scrolling page.
class SectionHeader extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionHeader(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 32, 12, 8),
        child: Row(
          children: [
            Expanded(child: Text(text, style: Theme.of(context).textTheme.headlineSmall)),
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
