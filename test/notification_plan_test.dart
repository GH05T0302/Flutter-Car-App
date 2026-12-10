import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/reminders/notification_plan.dart';
import 'package:ggt_assignment/features/renewals/renewal.dart';

final _now = DateTime(2026, 12, 10, 12);
final _job = MaintenanceTask(
    id: 't1', task: 'Oil change', vehicleId: 'c1', vehicleName: 'Ford Focus', mileage: 0,
    dueDate: DateTime(2026, 12, 30));
final _mot = Renewal(id: 'r1', vehicleId: 'c1', title: 'MOT', dueDate: DateTime(2026, 12, 30), everyMonths: 12);
const _names = {'c1': 'Ford Focus', 'c2': 'Honda Jazz'};

List<Planned> _plan({
  List<MaintenanceTask> jobs = const [],
  List<Renewal> renewals = const [],
  Map<String, String> carNames = _names,
  Map<String, DateTime?> lastReadings = const {},
  bool on = true,
  bool odometerOn = false,
  int odometerDay = 15,
}) =>
    planNotifications(
        jobs: jobs, renewals: renewals, carNames: carNames, lastReadings: lastReadings, on: on,
        leadDays: 7, hour: 9, odometerOn: odometerOn, odometerDay: odometerDay, now: _now);

void main() {
  test('jobs, renewals and the odometer nudge are all planned (no kind cancels another)', () {
    final p = _plan(jobs: [_job], renewals: [_mot], odometerOn: true);
    expect(p.map((x) => x.payload), unorderedEquals(['job:t1', 'renewal:r1', 'odometer']));
    expect(p.map((x) => x.id).toSet(), hasLength(3));
  });

  test('a renewal reminder uses the lead days and hour, and says how long is left when it fires', () {
    final p = _plan(renewals: [Renewal(id: 'r1', vehicleId: 'c1', title: 'MOT', dueDate: DateTime(2027, 1, 9))]);
    expect(p.single.at, DateTime(2027, 1, 2, 9));
    expect(p.single.title, 'MOT · In 7 days');
    expect(p.single.body, contains('Ford Focus'));
  });

  test('a personal renewal says You', () {
    final p = _plan(renewals: [Renewal(id: 'r3', title: 'Driving licence', dueDate: DateTime(2027, 1, 9))]);
    expect(p.single.body, startsWith('You'));
  });

  test('reminders off plans nothing', () {
    expect(_plan(jobs: [_job], renewals: [_mot], odometerOn: true, on: false), isEmpty);
  });

  test('an overdue renewal is not planned', () {
    expect(_plan(renewals: [_mot.copyWith(dueDate: DateTime(2026, 12, 1))]), isEmpty);
  });

  test('the odometer nudge comes on its day at the reminder hour', () {
    expect(_plan(odometerOn: true).single.at, DateTime(2026, 12, 15, 9));
    expect(_plan(odometerOn: true, odometerDay: 5).single.at, DateTime(2027, 1, 5, 9));
  });

  test('the odometer nudge skips a month when every car had a recent reading', () {
    final both = {'c1': DateTime(2026, 12, 5), 'c2': DateTime(2026, 12, 5)};
    expect(_plan(odometerOn: true, lastReadings: both).single.at, DateTime(2027, 1, 15, 9));
    expect(_plan(odometerOn: true, lastReadings: {'c1': DateTime(2026, 12, 5)}).single.at, DateTime(2026, 12, 15, 9));
  });

  test('no cars, no odometer nudge', () {
    expect(_plan(odometerOn: true, carNames: const {}), isEmpty);
  });
}
