import 'package:flutter/material.dart';
import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/features/auth/auth_service.dart';
import 'package:ggt_assignment/features/auth/auth_widgets.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _auth = AuthService();
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final user = await _auth.signUpWithEmailAndPassword(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (user == null) return;
    // With email confirmation off there is a session and the auth gate shows the
    // dashboard; pop this screen so the gate is visible.
    if (db.auth.currentSession != null) {
      showToast(message: 'Welcome aboard');
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      showToast(message: 'Check your email to confirm your account.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const BrandHeader(line: 'Create an account to keep every car\'s services in one place.'),
                      const SizedBox(height: 40),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: emailCheck,
                      ),
                      const SizedBox(height: 12),
                      PasswordField(
                        controller: _password,
                        isNew: true,
                        onSubmitted: (_) => _signUp(),
                        validator: (v) =>
                            (v ?? '').length < 6 ? 'Use at least 6 characters' : null,
                      ),
                      const SizedBox(height: 24),
                      BusyButton(label: 'Create account', busy: _busy, onPressed: _signUp),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Already have an account?', style: Theme.of(context).textTheme.bodyMedium),
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Sign in')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
