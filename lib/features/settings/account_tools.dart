import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:ggt_assignment/features/log/log_provider.dart';
import 'package:ggt_assignment/features/log/receipt_store.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:ggt_assignment/features/auth/auth_service.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/renewals/renewal_provider.dart';
import 'package:ggt_assignment/features/service_history/service_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';

const appVersion = '1.0.0'; // keep in step with pubspec.yaml
final supportUrl = Uri.parse('https://github.com/GH05T0302/Flutter-Car-App/issues');

/// Copies every car, job, logged service, log entry and renewal as JSON to the clipboard.
Future<void> exportMyData(BuildContext context) async {
  final data = {
    'exported_at': DateTime.now().toIso8601String(),
    'cars': [for (final v in context.read<VehicleProvider>().vehicles) {'id': v.id, ...v.toMap()}],
    'jobs': [for (final t in context.read<MaintenanceProvider>().tasks) {'id': t.id, ...t.toMap()}],
    'history': [for (final l in context.read<ServiceProvider>().serviceLogs) {'id': l.id, ...l.toMap()}],
    'log': [for (final e in context.read<LogProvider>().entries) {'id': e.id, ...e.toMap()}],
    'renewals': [for (final r in context.read<RenewalProvider>().renewals) {'id': r.id, ...r.toMap()}],
  };
  await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(data)));
  showToast(message: 'Your data is on the clipboard. Paste it into a note or email to keep it.');
}

/// Deletes the account and everything in it, after the user types DELETE.
Future<void> deleteMyAccount(BuildContext context) async {
  final ok = await showDialog<bool>(context: context, builder: (_) => const _DeleteAccountDialog());
  if (ok != true) return;
  try {
    // Stored files aren't removed by the database cascade, so photos go first.
    // Best effort: a failure here must not block deleting the account.
    for (final bucket in ['receipts', 'documents']) {
      try {
        await ReceiptStore(bucket).deleteAllMine();
      } catch (e) {
        debugPrint('Photo cleanup ($bucket) failed: $e');
      }
    }
    await db.rpc('delete_user');
    await AuthService().signOut(quiet: true);
    showToast(message: 'Your account and all its data are deleted.');
    if (context.mounted) Navigator.popUntil(context, (r) => r.isFirst);
  } catch (e) {
    debugPrint('Delete account failed: $e');
    showToast(message: "That didn't work. Check your connection and try again.");
  }
}

Future<void> openSupport() async {
  if (!await launchUrl(supportUrl, mode: LaunchMode.externalApplication)) {
    showToast(message: 'Could not open the browser.');
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();
  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Delete your account?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your cars, jobs, service history, log, renewals and photos are deleted for good. '
              "This can't be undone. Type DELETE to confirm."),
          const SizedBox(height: 16),
          TextField(
            controller: _typed,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: 'DELETE'),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(
          onPressed: _typed.text.trim() == 'DELETE' ? () => Navigator.pop(context, true) : null,
          style: TextButton.styleFrom(foregroundColor: c.error),
          child: const Text('Delete account'),
        ),
      ],
    );
  }
}
