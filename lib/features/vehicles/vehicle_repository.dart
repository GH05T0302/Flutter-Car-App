import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';

class VehicleRepository {
  Stream<List<Vehicle>> watch() => db
      .from('vehicles')
      .stream(primaryKey: ['id'])
      .order('created_at')
      .map((rows) => rows.map((r) => Vehicle.fromMap(r, r['id'])).toList());

  Future<void> add(Vehicle v) => db.from('vehicles').insert(v.toMap());

  Future<void> update(Vehicle v) => db.from('vehicles').update(v.toMap()).eq('id', v.id!);

  Future<void> remove(String id) => db.from('vehicles').delete().eq('id', id);
}
