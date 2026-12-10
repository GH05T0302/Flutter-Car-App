import 'package:flutter/material.dart';
import 'package:ggt_assignment/features/auth/auth_service.dart';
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
    final ok = await AuthService().changePassword(_old.text, _new.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      showToast(message: 'Password changed');
      Navigator.pop(context);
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
