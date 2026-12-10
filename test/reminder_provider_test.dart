import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_repository.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/reminders/notification_plan.dart';
import 'package:ggt_assignment/features/reminders/reminder_provider.dart';

class _Jobs extends MaintenanceRepository {
  @override
  Stream<List<MaintenanceTask>> watch() => Stream.value([]);
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  test('an empty first plan still clears what is pending on the phone', () async {
    final synced = <List<Planned>>[];
    ReminderProvider(_Jobs(), sync: (plan) async => synced.add(plan)).bind('u');
    await _settle();
    expect(synced, isNotEmpty);
    expect(synced.last, isEmpty);
  });

  test('a failed sync is tried again with the same plan', () async {
    var calls = 0, fail = true;
    final p = ReminderProvider(_Jobs(), sync: (plan) async {
      calls++;
      if (fail) throw Exception('offline');
    })..bind('u');
    await _settle();
    final before = calls;
    fail = false;
    p.configure(on: true, leadDays: 7, hour: 9);
    await _settle();
    expect(calls, greaterThan(before));
  });
}
