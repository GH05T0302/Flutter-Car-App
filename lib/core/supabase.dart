import 'package:supabase_flutter/supabase_flutter.dart';

// The publishable key is designed to ship in client apps; data access is
// enforced by row-level security. Override with --dart-define if needed.
const supabaseUrl = String.fromEnvironment('SUPABASE_URL',
    defaultValue: 'https://qmirhjftxmjdyrrznacd.supabase.co');
const supabaseKey = String.fromEnvironment('SUPABASE_KEY',
    defaultValue: 'sb_publishable_668x6jojZtpVMTuAU-DgSA_OV4uZxv7');

SupabaseClient get db => Supabase.instance.client;

DateTime readDate(dynamic v) => DateTime.parse(v as String).toLocal();
String writeDate(DateTime d) => d.toUtc().toIso8601String();
