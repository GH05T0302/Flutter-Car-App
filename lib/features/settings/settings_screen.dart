import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/features/auth/auth_provider.dart';
import 'package:ggt_assignment/features/auth/auth_service.dart';
import 'package:ggt_assignment/features/auth/change_password_screen.dart';
import 'package:ggt_assignment/features/settings/profile_screen.dart';
import 'package:ggt_assignment/features/settings/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _label(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
        child: Text(text, style: printLabel(context)),
      );

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final email = context.watch<AuthProvider>().email ?? '';
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _label(context, 'ACCOUNT'),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            subtitle: Text(email),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Change password'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
          ),
          _label(context, 'APPEARANCE'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto_outlined)),
                ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
              ],
              selected: {theme.themeMode},
              onSelectionChanged: (s) => context.read<ThemeProvider>().setMode(s.first),
            ),
          ),
          const SizedBox(height: 28),
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout_rounded, color: c.error),
            title: Text('Sign out', style: TextStyle(color: c.error)),
            onTap: () async {
              await AuthService().signOut();
              // The auth gate shows the sign-in screen once the session is gone.
              if (context.mounted) Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
          const SizedBox(height: 32),
          Center(child: Text('I AM A MECHANIC', style: printLabel(context))),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
