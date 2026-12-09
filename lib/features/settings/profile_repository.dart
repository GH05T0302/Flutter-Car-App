import 'package:ggt_assignment/core/supabase.dart';

class ProfileRepository {
  Future<Map<String, dynamic>?> load() =>
      db.from('profiles').select().maybeSingle();

  Future<void> save({required String age, required String gender, required String nationality}) =>
      db.from('profiles').upsert({'age': age, 'gender': gender, 'nationality': nationality});
}
