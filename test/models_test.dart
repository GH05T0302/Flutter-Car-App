import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/features/reminders/reminder_provider.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/service_history/service_log.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';

void main() {
  test('Vehicle round-trips and builds a display name', () {
    final v = Vehicle.fromMap(
        const Vehicle(make: 'Toyota', model: 'Corolla', year: 2020, mileage: 5).toMap(), 'v1');
    expect(v.id, 'v1');
    expect(v.displayName, 'Toyota Corolla');
  });

  test('MaintenanceTask keeps vehicleId and date through toMap/fromMap', () {
    final due = DateTime(2030, 1, 2);
    final t = MaintenanceTask.fromMap(
        MaintenanceTask(task: 'Oil', vehicleId: 'v1', vehicleName: 'X', mileage: 10, dueDate: due)
            .toMap(),
        't1');
    expect(t.id, 't1');
    expect(t.vehicleId, 'v1');
    expect(t.dueDate, due);
  });

  test('ServiceLog round-trips', () {
    final d = DateTime(2030, 3, 4);
    final l = ServiceLog.fromMap(
        ServiceLog(task: 'Oil', vehicleId: 'v1', vehicleName: 'X', mileage: 1, dueDate: d, completedDate: d)
            .toMap(),
        'l1');
    expect(l.completedDate, d);
  });

  test('reminderTime: a week ahead at 9am, then on the day, then none', () {
    final due = DateTime(2027, 1, 23);
    expect(reminderTime(due, DateTime(2027, 1, 1)), DateTime(2027, 1, 16, 9));
    expect(reminderTime(due, DateTime(2027, 1, 20)), DateTime(2027, 1, 23, 9));
    expect(reminderTime(due, DateTime(2027, 1, 23, 10)), null);
    expect(reminderTime(due, DateTime(2027, 1, 1), leadDays: 1, hour: 18), DateTime(2027, 1, 22, 18));
  });
}
