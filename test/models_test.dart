import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/features/reminders/reminder_provider.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/service_history/service_log.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/receipt_store.dart';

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

  test('LogEntry round-trips a repeating bill through toMap/fromMap', () {
    final e = LogEntry(
        id: 'e1',
        vehicleId: 'v1',
        kind: LogKind.bill,
        date: DateTime(2026, 6, 1, 9),
        amount: 41.4,
        odometer: 99000,
        category: 'Insurance',
        note: 'Admiral',
        receiptPath: 'u/e1.jpg',
        repeatEvery: Repeat.month,
        repeatUntil: DateTime(2027, 6, 30));
    final m = e.toMap();
    expect(m['repeat_every'], 'month');
    expect(m['repeat_until'], '2027-06-30');
    final back = LogEntry.fromMap({...m, 'id': 'e1', 'amount': 41.4});
    expect(back.id, 'e1');
    expect(back.kind, LogKind.bill);
    expect(back.date, DateTime(2026, 6, 1, 9));
    expect(back.amount, 41.4);
    expect(back.odometer, 99000);
    expect(back.category, 'Insurance');
    expect(back.note, 'Admiral');
    expect(back.receiptPath, 'u/e1.jpg');
    expect(back.repeatEvery, Repeat.month);
    expect(back.repeatUntil, DateTime(2027, 6, 30));
  });

  test('LogEntry sends a blank note as null and its kind by name', () {
    final m = LogEntry(
            vehicleId: 'v1', kind: LogKind.charge, date: DateTime(2026), amount: 10, quantity: 41, note: '  ')
        .toMap();
    expect(m['note'], isNull);
    expect(m['kind'], 'charge');
    expect(m.containsKey('id'), isFalse);
  });

  test('LogEntry reads numeric columns that arrive as int', () {
    final e = LogEntry.fromMap({
      'id': 'e2', 'vehicle_id': 'v1', 'kind': 'fuel', 'date': '2026-12-08T10:00:00Z',
      'amount': 54, 'quantity': 38, 'odometer': 99410, 'full_tank': true,
    });
    expect((e.amount, e.quantity, e.fullTank), (54.0, 38.0, true));
  });

  test('ServiceLog reads an optional cost', () {
    final m = {
      'task': 'Oil', 'vehicle_id': 'v1', 'vehicle_name': 'X', 'mileage': 1,
      'due_date': '2026-01-01T00:00:00Z', 'completed_date': '2026-01-02T00:00:00Z',
    };
    expect(ServiceLog.fromMap({...m, 'cost': 69}, 'l1').cost, 69.0);
    expect(ServiceLog.fromMap(m, 'l1').cost, isNull);
  });

  test('Vehicle reads when it was added but never writes it', () {
    final v = Vehicle.fromMap({
      'make': 'Honda', 'model': 'Jazz', 'year': 2015, 'mileage': 1, 'created_at': '2026-11-20T10:00:00Z',
    }, 'c1');
    expect(v.createdAt, DateTime.utc(2026, 11, 20, 10).toLocal());
    expect(v.toMap().containsKey('created_at'), isFalse);
  });

  test('receipt photos live in the owner\'s own folder', () {
    expect(receiptPath('u1', 'e1'), 'u1/e1.jpg');
  });
}
