import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/features/auth/auth_provider.dart';
import 'package:ggt_assignment/features/auth/auth_service.dart';
import 'package:ggt_assignment/features/auth/change_password_screen.dart';
import 'package:ggt_assignment/features/log/repeating_costs_screen.dart';
import 'package:ggt_assignment/features/settings/account_tools.dart';
import 'package:ggt_assignment/features/settings/profile_screen.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final email = context.watch<AuthProvider>().email ?? '';
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final hour = TimeOfDay(hour: s.reminderHour, minute: 0).format(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Settings')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverList.list(children: [
              // Who is signed in, and the way into their profile.
              _Group(children: [
                ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                  leading: CircleAvatar(
                    radius: 22,
                    backgroundColor: c.primaryContainer,
                    foregroundColor: c.onPrimaryContainer,
                    child: Text(email.isEmpty ? '?' : email[0].toUpperCase(),
                        style: t.titleMedium?.copyWith(color: c.onPrimaryContainer)),
                  ),
                  title: Text(email, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: const Text('Your profile'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                ),
              ]),

              _label(context, 'Reminders'),
              _Group(children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Job and renewal alerts'),
                  subtitle: const Text('A notification before each job or renewal is due'),
                  value: s.remindersOn,
                  onChanged: s.setRemindersOn,
                ),
                _Row(
                  icon: Icons.event_outlined,
                  title: 'Remind me',
                  enabled: s.remindersOn,
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 1, label: Text('1 day')),
                      ButtonSegment(value: 7, label: Text('1 week')),
                      ButtonSegment(value: 14, label: Text('2 weeks')),
                    ],
                    selected: {s.leadDays},
                    onSelectionChanged: s.remindersOn ? (v) => s.setLeadDays(v.first) : null,
                  ),
                ),
                ListTile(
                  enabled: s.remindersOn,
                  leading: const Icon(Icons.schedule_outlined),
                  title: const Text('At'),
                  subtitle: const Text('On the day you chose, or on the due day if that has passed'),
                  trailing: Text(hour,
                      style: t.titleMedium?.copyWith(
                          color: s.remindersOn ? c.primary : c.onSurface.withValues(alpha: 0.38))),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: s.reminderHour, minute: 0),
                      helpText: 'Remind me at',
                      initialEntryMode: TimePickerEntryMode.dialOnly,
                    );
                    if (picked != null) s.setReminderHour(picked.hour);
                  },
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.speed_outlined),
                  title: const Text('Monthly odometer check'),
                  subtitle: const Text('Asks for your mileage once a month, unless you logged it lately'),
                  value: s.odometerCheck && s.remindersOn,
                  onChanged: s.remindersOn ? s.setOdometerCheck : null,
                ),
              ]),

              _label(context, 'Display'),
              _Group(children: [
                _Row(
                  icon: Icons.palette_outlined,
                  title: 'Theme',
                  child: _ThemePicker(chosen: s.themeName, onChosen: s.setThemeName),
                ),
                _Row(
                  icon: Icons.contrast_rounded,
                  title: 'Light or dark',
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('System')),
                      ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                    ],
                    selected: {s.themeMode},
                    onSelectionChanged: (v) => s.setThemeMode(v.first),
                  ),
                ),
                _Row(
                  icon: Icons.speed_rounded,
                  title: 'Distance',
                  child: SegmentedButton<Units>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: Units.km, label: Text('Kilometres')),
                      ButtonSegment(value: Units.miles, label: Text('Miles')),
                    ],
                    selected: {s.units},
                    onSelectionChanged: (v) => s.setUnits(v.first),
                  ),
                ),
                _Row(
                  icon: Icons.local_gas_station_outlined,
                  title: 'Fuel volume',
                  child: SegmentedButton<Volume>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: Volume.litres, label: Text('Litres')),
                      ButtonSegment(value: Volume.ukGallons, label: Text('UK gal')),
                      ButtonSegment(value: Volume.usGallons, label: Text('US gal')),
                    ],
                    selected: {s.volume},
                    onSelectionChanged: (v) => s.setVolume(v.first),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: const Text('Currency'),
                  subtitle: const Text('Changes the symbol only; amounts are not converted'),
                  trailing: DropdownButton<String>(
                    value: s.currency,
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(12),
                    items: [
                      for (final cur in {'£', r'$', '€', s.currency})
                        DropdownMenuItem(value: cur, child: Text(cur)),
                    ],
                    onChanged: (v) => v == null ? null : s.setCurrency(v),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Date format'),
                  trailing: DropdownButton<String>(
                    value: s.datePattern,
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(12),
                    items: [
                      for (final p in SettingsProvider.datePatterns)
                        DropdownMenuItem(value: p, child: Text(DateFormat(p).format(DateTime.now()))),
                    ],
                    onChanged: (p) => p == null ? null : s.setDatePattern(p),
                  ),
                ),
              ]),

              _label(context, 'Account'),
              _Group(children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Change password'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
                ),
                ListTile(
                  leading: const Icon(Icons.autorenew_rounded),
                  title: const Text('Repeating costs'),
                  subtitle: const Text('Insurance, road tax, finance'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const RepeatingCostsScreen())),
                ),
                ListTile(
                  leading: const Icon(Icons.file_download_outlined),
                  title: const Text('Export my data'),
                  subtitle: const Text('Copies your cars, jobs, history and log as JSON'),
                  onTap: () => exportMyData(context),
                ),
                ListTile(
                  leading: Icon(Icons.logout_rounded, color: c.error),
                  title: Text('Sign out', style: TextStyle(color: c.error)),
                  onTap: () async {
                    await AuthService().signOut();
                    // The auth gate shows the sign-in screen once the session is gone.
                    if (context.mounted) Navigator.popUntil(context, (route) => route.isFirst);
                  },
                ),
              ]),
              const SizedBox(height: 12),
              _Group(children: [
                ListTile(
                  leading: Icon(Icons.delete_forever_outlined, color: c.error),
                  title: Text('Delete account', style: TextStyle(color: c.error)),
                  subtitle: const Text('Removes your account and everything in it'),
                  onTap: () => deleteMyAccount(context),
                ),
              ]),

              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Version $appVersion', style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
                  Text('  ·  ', style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
                  TextButton(onPressed: openSupport, child: const Text('Get help')),
                ],
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 28, 4, 10),
        child: Text(text, style: groupLabel(context)),
      );
}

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
