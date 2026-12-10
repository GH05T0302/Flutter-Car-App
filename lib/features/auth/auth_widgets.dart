import 'package:flutter/material.dart';
import 'package:ggt_assignment/core/theme.dart';

/// App mark, name and one line of purpose for the signed-out screens.
class BrandHeader extends StatelessWidget {
  final String line;
  const BrandHeader({super.key, required this.line});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset('assets/brand/mark.png', width: 64, height: 64),
        ),
        const SizedBox(height: 24),
        Text('I Am A Mechanic', style: t.headlineLarge),
        const SizedBox(height: 8),
        Text(line, style: t.bodyLarge?.copyWith(color: c.onSurfaceVariant)),
      ],
    );
  }
}

class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final bool isNew;
  final TextInputAction action;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.isNew = false,
    this.action = TextInputAction.done,
    this.onSubmitted,
    this.validator,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        obscureText: _hidden,
        textInputAction: widget.action,
        autofillHints: [widget.isNew ? AutofillHints.newPassword : AutofillHints.password],
        onFieldSubmitted: widget.onSubmitted,
        validator: widget.validator,
        decoration: InputDecoration(
          labelText: widget.label,
          suffixIcon: IconButton(
            tooltip: _hidden ? 'Show password' : 'Hide password',
            icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
      );
}

/// Full-width primary button that shows progress while [busy].
class BusyButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback onPressed;
  const BusyButton({super.key, required this.label, required this.busy, required this.onPressed});

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: busy ? null : onPressed,
        child: busy
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Theme.of(context).colorScheme.onSurfaceVariant),
              )
            : Text(label),
      );
}

String? emailCheck(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Enter your email';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) return 'That email doesn\'t look right';
  return null;
}

/// Small printed label used above grouped fields.
Widget fieldGroupLabel(BuildContext context, String text) =>
    Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(text, style: printLabel(context)));
