import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/features/renewals/renewal.dart';

class RenewalRepository {
  Stream<List<Renewal>> watch() => db
      .from('renewals')
      .stream(primaryKey: ['id'])
      // Sorted here too: realtime inserts arrive unsorted.
      .map((rows) => rows.map(Renewal.fromMap).toList()..sort((a, b) => a.dueDate.compareTo(b.dueDate)));

  Future<Renewal> add(Renewal r) async =>
      Renewal.fromMap(await db.from('renewals').insert(r.toMap()).select().single());

  Future<void> update(Renewal r) => db.from('renewals').update(r.toMap()).eq('id', r.id!);

  Future<void> remove(String id) => db.from('renewals').delete().eq('id', id);

  /// A Log price change replaced [oldBillId] with [newBillId]: keep renewals pointing at the live bill.
  Future<void> relinkBill(String oldBillId, String newBillId) =>
      db.from('renewals').update({'bill_id': newBillId}).eq('bill_id', oldBillId);
}
