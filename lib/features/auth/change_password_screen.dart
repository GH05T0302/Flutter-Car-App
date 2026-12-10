import 'package:flutter/material.dart';
import 'package:ggt_assignment/features/auth/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/features/auth/auth_widgets.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    super.dispose();
  }

  Future<void> _change() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final email = db.auth.currentUser?.email ?? '';
    try {
      // Supabase has no reauthenticate call: verify the old password by signing in again.
      await db.auth.signInWithPassword(email: email, password: _old.text);
      await db.auth.updateUser(UserAttributes(password: _new.text));
      showToast(message: 'Password changed');
      if (mounted) Navigator.pop(context);
    } on AuthException catch (e) {
      showToast(message: friendlyAuthError(e));
    } catch (_) {
      showToast(message: "Couldn't change your password. Check your connection and try again.");
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change password')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            PasswordField(
              controller: _old,
              label: 'Current password',
              action: TextInputAction.next,
              validator: (v) => (v ?? '').isEmpty ? 'Enter your current password' : null,
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _new,
              label: 'New password',
              isNew: true,
              onSubmitted: (_) => _change(),
              validator: (v) => (v ?? '').length < 6 ? 'Use at least 6 characters' : null,
            ),
            const SizedBox(height: 24),
            BusyButton(label: 'Change password', busy: _busy, onPressed: _change),
          ],
        ),
      ),
    );
  }
}
