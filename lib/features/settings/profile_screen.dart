import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ggt_assignment/features/auth/auth_provider.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/features/maintenance/task_tile.dart';
import 'package:ggt_assignment/features/settings/profile_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _repo = ProfileRepository();
  final _age = TextEditingController();
  final _gender = TextEditingController();
  final _nationality = TextEditingController();
  late final Future<void> _loaded = _load(); // load once, not on every rebuild
  bool _saving = false;

  Future<void> _load() async {
    final row = await _repo.load();
    if (row == null) return;
    _age.text = row['age'] ?? '';
    _gender.text = row['gender'] ?? '';
    _nationality.text = row['nationality'] ?? '';
  }

  @override
  void dispose() {
    _age.dispose();
    _gender.dispose();
    _nationality.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await runAction(
      () => _repo.save(age: _age.text.trim(), gender: _gender.text.trim(), nationality: _nationality.text.trim()),
      done: 'Profile saved',
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: FutureBuilder<void>(
        future: _loaded,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text("Couldn't load your profile. Check your connection and reopen this page.",
                    textAlign: TextAlign.center, style: t.bodyMedium),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text('Signed in as', style: groupLabel(context)),
              const SizedBox(height: 4),
              Text(context.watch<AuthProvider>().email ?? '', style: t.titleMedium),
              const SizedBox(height: 28),
              TextField(
                controller: _age,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Age'),
              ),
              const SizedBox(height: 12),
              TextField(controller: _gender, decoration: const InputDecoration(labelText: 'Gender')),
              const SizedBox(height: 12),
              TextField(
                controller: _nationality,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nationality'),
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _saving ? null : _save, child: const Text('Save profile')),
            ],
          );
        },
      ),
    );
  }
}
