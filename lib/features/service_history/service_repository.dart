import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/features/service_history/service_log.dart';

class ServiceRepository {
  Stream<List<ServiceLog>> watch() => db
      .from('service_logs')
      .stream(primaryKey: ['id'])
      .order('completed_date', ascending: false)
      // .order only sorts the first load; realtime inserts arrive unsorted.
      .map((rows) => rows.map((r) => ServiceLog.fromMap(r, r['id'])).toList()
        ..sort((a, b) => b.completedDate.compareTo(a.completedDate)));

  Future<void> setCost(String id, double? cost) =>
      db.from('service_logs').update({'cost': cost}).eq('id', id);
}
