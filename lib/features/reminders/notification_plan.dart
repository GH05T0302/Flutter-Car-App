// Every local notification the app wants pending, worked out in one place. Pure: callers pass the clock.
import 'dart:math';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/reminders/reminder_provider.dart' show reminderTime;
import 'package:ggt_assignment/features/renewals/renewal.dart';

class Planned {
  final int id;
  final DateTime at;
  final String title;
  final String body;
  final String payload; // job:<id>, renewal:<id> or odometer: where a tap goes
  const Planned(this.id, this.at, this.title, this.body, this.payload);
}

// Each kind owns a range of ids, so one kind's sync never cancels another's.
int _id(int kind, String key) => kind | (key.hashCode & 0x0fffffff);
const odometerNotificationId = 1;

List<Planned> planNotifications({
  required List<MaintenanceTask> jobs,
  required List<Renewal> renewals,
  required Map<String, String> carNames,
  required Map<String, DateTime?> lastReadings,
  required bool on,
  required int leadDays,
  required int hour,
  required bool odometerOn,
  required int odometerDay,
  required DateTime now,
}) {
  if (!on) return [];
  final out = <Planned>[];
  for (final j in jobs) {
    final at = reminderTime(j.dueDate, now, leadDays: leadDays, hour: hour);
    if (at == null || j.id == null) continue;
    out.add(Planned(_id(0x10000000, j.id!), at, '${j.task} · ${relativeDue(j.dueDate, now: at)}',
        '${j.vehicleName} · ${longDate(j.dueDate)}. Mark it done in I Am A Mechanic.', 'job:${j.id}'));
  }
  for (final r in renewals) {
    if (r.vehicleId != null && !carNames.containsKey(r.vehicleId)) continue; // car deleted
    final at = reminderTime(r.dueDate, now, leadDays: leadDays, hour: hour);
    if (at == null || r.id == null) continue;
    out.add(Planned(_id(0x20000000, r.id!), at, '${r.title} · ${relativeDue(r.dueDate, now: at)}',
        '${carNames[r.vehicleId] ?? 'You'} · expires ${longDate(r.dueDate)}. Renew it in I Am A Mechanic.',
        'renewal:${r.id}'));
  }
  if (odometerOn && carNames.isNotEmpty) {
    DateTime onDay(int y, int m) => DateTime(y, m, min(odometerDay, DateTime(y, m + 1, 0).day), hour);
    var at = onDay(now.year, now.month);
    if (!at.isAfter(now)) at = onDay(now.year, now.month + 1);
    // Every car read in the two weeks before: nothing to ask this month.
    final recent = at.subtract(const Duration(days: 14));
    if (carNames.keys.every((c) => lastReadings[c] != null && !lastReadings[c]!.isBefore(recent))) {
      at = onDay(at.year, at.month + 1);
    }
    out.add(Planned(odometerNotificationId, at, 'Odometer check',
        "What's the mileage on ${carNames.length == 1 ? carNames.values.first : 'your cars'}? Takes a second.",
        'odometer'));
  }
  return out;
}
