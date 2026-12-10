import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';

class LogRepository {
  Stream<List<LogEntry>> watch() => db
      .from('log_entries')
      .stream(primaryKey: ['id'])
      .order('date', ascending: false)
      // .order only sorts the first load; realtime inserts arrive unsorted.
      .map((rows) => rows.map(LogEntry.fromMap).toList()..sort((a, b) => b.date.compareTo(a.date)));

  Future<LogEntry> add(LogEntry e) async =>
      LogEntry.fromMap(await db.from('log_entries').insert(e.toMap()).select().single());

  Future<void> update(LogEntry e) => db.from('log_entries').update(e.toMap()).eq('id', e.id!);

  Future<void> remove(String id) => db.from('log_entries').delete().eq('id', id);
}
