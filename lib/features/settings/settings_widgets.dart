part of 'settings_screen.dart';

// The building blocks of the Settings screen.

/// A card of settings rows separated by hairlines.
class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: c.surfaceContainerLowest,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 56, color: c.outlineVariant.withValues(alpha: 0.6)),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// The four themes as small previews of their ground, section and ink, in the current brightness.
class _ThemePicker extends StatelessWidget {
  final String chosen;
  final ValueChanged<String> onChosen;
  const _ThemePicker({required this.chosen, required this.onChosen});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Row(children: [
      for (final name in themeNames) ...[
        if (name != themeNames.first) const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            button: true,
            selected: name == chosen,
            label: '$name theme',
            excludeSemantics: true,
            child: InkWell(
              onTap: () => onChosen(name),
              borderRadius: BorderRadius.circular(12),
              child: Column(children: [
                _Preview(name, selected: name == chosen, ring: c.onSurface),
                const SizedBox(height: 6),
                Text(name,
                    style: t.labelMedium?.copyWith(color: name == chosen ? c.onSurface : c.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ]),
            ),
          ),
        ),
      ],
    ]);
  }
}

/// A theme's light half beside its dark half: ground, a section and an ink bar in each.
class _Preview extends StatelessWidget {
  final String name;
  final bool selected;
  final Color ring;
  const _Preview(this.name, {required this.selected, required this.ring});

  Widget _half(List<Color> sw) => Container(
        color: sw[0],
        padding: const EdgeInsets.all(5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: DecoratedBox(decoration: BoxDecoration(color: sw[1], borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 5),
          Container(height: 8, decoration: BoxDecoration(color: sw[2], borderRadius: BorderRadius.circular(3))),
        ]),
      );

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 0.9,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? ring : ring.withValues(alpha: 0.12), width: selected ? 2 : 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(selected ? 10 : 11),
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: _half(themeSwatch(name, Brightness.light))),
              Expanded(child: _half(themeSwatch(name, Brightness.dark))),
            ]),
          ),
        ),
      );
}

/// An icon and title over a full-width control (segmented buttons need the room).
class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  final bool enabled;
  const _Row({required this.icon, required this.title, required this.child, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final muted = enabled ? null : c.onSurface.withValues(alpha: 0.38);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(icon, color: muted ?? c.onSurfaceVariant),
            const SizedBox(width: 16),
            Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: muted)),
          ]),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
