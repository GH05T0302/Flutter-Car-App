import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ggt_assignment/main.dart'; // flutterLocalNotificationsPlugin
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_repository.dart';
import 'package:ggt_assignment/features/reminders/notification_plan.dart';
import 'package:ggt_assignment/features/renewals/renewal.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// The one place that schedules local notifications: job reminders, renewal reminders and
/// the monthly odometer check. Anything pending that isn't in its plan is cancelled.
class ReminderProvider with ChangeNotifier {
  final MaintenanceRepository _repo;
  StreamSubscription<List<MaintenanceTask>>? _subscription;

  final Future<void> Function(List<Planned>) _syncFn;

  ReminderProvider(this._repo, {Future<void> Function(List<Planned>)? sync}) : _syncFn = sync ?? _sync {
    tz.initializeTimeZones();
  }

  String? _boundUid;
  Future<void> _queue = Future.value();
  String? _lastPlan; // the last plan synced successfully; null = sync on the next change

  /// Re-subscribes whenever the signed-in user changes (called from main.dart).
  void bind(String? uid) {
    if (uid == _boundUid) return;
    _boundUid = uid;
    _subscription?.cancel();
    _tasks = [];
    _reschedule(); // clears the previous user's reminders
    if (uid == null) return;
    _subscription = _repo.watch().listen((tasks) {
      _tasks = tasks;
      _reschedule();
    }, onError: (e) => debugPrint('Reminder stream error: $e'));
  }

  bool _on = true, _odometerOn = true;
  int _leadDays = 7, _hour = 9, _odometerDay = 1;
  List<MaintenanceTask> _tasks = [];
  List<Renewal> _renewals = [];
  Map<String, String> _carNames = {};
  Map<String, DateTime?> _readings = {};

  /// Called from main.dart whenever settings, cars or renewals change.
  void configure({
    required bool on,
    required int leadDays,
    required int hour,
    bool odometerOn = false,
    int odometerDay = 1,
    List<Renewal> renewals = const [],
    Map<String, String> carNames = const {},
    Map<String, DateTime?> lastReadings = const {},
  }) {
    _on = on;
    _leadDays = leadDays;
    _hour = hour;
    _odometerOn = odometerOn;
    _odometerDay = odometerDay;
    _renewals = renewals;
    _carNames = carNames;
    _readings = lastReadings;
    _reschedule();
  }

  void _reschedule() {
    final plan = _boundUid == null
        ? <Planned>[]
        : planNotifications(
            jobs: _tasks, renewals: _renewals, carNames: _carNames, lastReadings: _readings, on: _on,
            leadDays: _leadDays, hour: _hour, odometerOn: _odometerOn, odometerDay: _odometerDay,
            now: DateTime.now());
    final key = plan.map((p) => '${p.id}@${p.at}:${p.title}|${p.body}').join(';');
    if (key == _lastPlan) return; // nothing changed: skip the platform calls
    // One sync at a time, so an older run can't cancel or re-add what a newer one decided.
    _queue = _queue.then((_) async {
      await _syncFn(plan);
      _lastPlan = key;
    }).catchError((Object e) {
      _lastPlan = null; // try again next time
      debugPrint('Reminder sync failed: $e');
    });
  }

  static Future<void> _sync(List<Planned> plan) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails('your_channel_id', 'Service Reminders',
          channelDescription: 'Channel for service reminders',
          importance: Importance.max, priority: Priority.high, showWhen: false),
    );
    for (final p in plan) {
      // Same id + time every call, so it never re-fires.
      await flutterLocalNotificationsPlugin.zonedSchedule(
        p.id, p.title, p.body, tz.TZDateTime.from(p.at, tz.local), details,
        payload: p.payload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
    // Cancel everything else pending: done or deleted, reminders off, and alarms left by older versions.
    final keep = plan.map((p) => p.id).toSet();
    for (final p in await flutterLocalNotificationsPlugin.pendingNotificationRequests()) {
      if (!keep.contains(p.id)) await flutterLocalNotificationsPlugin.cancel(p.id);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// When to remind about something due on [due]: [hour] o'clock [leadDays] days
/// before, or on the day if that has passed; null once both have passed.
DateTime? reminderTime(DateTime due, DateTime now, {int leadDays = 7, int hour = 9}) {
  final day = DateTime(due.year, due.month, due.day, hour);
  for (final t in [day.subtract(Duration(days: leadDays)), day]) {
    if (t.isAfter(now)) return t;
  }
  return null;
}
