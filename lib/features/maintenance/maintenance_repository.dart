import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';

class MaintenanceRepository {
  Stream<List<MaintenanceTask>> watch() => db
      .from('tasks')
      .stream(primaryKey: ['id'])
      .order('due_date')
      // .order only sorts the first load; realtime inserts/updates arrive unsorted.
      .map((rows) => rows.map((r) => MaintenanceTask.fromMap(r, r['id'])).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate)));

  Future<void> add(MaintenanceTask t) => db.from('tasks').insert(t.toMap());

  Future<void> update(MaintenanceTask t) => db.from('tasks').update(t.toMap()).eq('id', t.id!);

  Future<void> remove(String id) => db.from('tasks').delete().eq('id', id);

  Future<void> snooze(MaintenanceTask t, Duration by) =>
      db.from('tasks').update({'due_date': writeDate(t.dueDate.add(by))}).eq('id', t.id!);

  /// Moves a task into the service log atomically (Postgres function).
  Future<void> complete(MaintenanceTask t) =>
      db.rpc('complete_task', params: {'p_task_id': t.id});
}
