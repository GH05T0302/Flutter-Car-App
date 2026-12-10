import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/main.dart'; // flutterLocalNotificationsPlugin
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_repository.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class ReminderProvider with ChangeNotifier {
  final MaintenanceRepository _repo;
  StreamSubscription<List<MaintenanceTask>>? _subscription;

  ReminderProvider(this._repo) {
    tz.initializeTimeZones();
  }

  List<MaintenanceTask> _reminders = [];
  List<MaintenanceTask> get reminders => _reminders;
  String? _boundUid;
  Future<void> _queue = Future.value();

  // Positive 32-bit id derived from the task id (notification ids must fit an int32).
  int _notificationId(MaintenanceTask t) => t.id.hashCode & 0x7fffffff;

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

  // Reminder settings; configure() is called whenever they change.
  bool _on = true;
  int _leadDays = 7, _hour = 9;
  List<MaintenanceTask> _tasks = [];

  void configure({required bool on, required int leadDays, required int hour}) {
    if (on == _on && leadDays == _leadDays && hour == _hour) return;
    _on = on;
    _leadDays = leadDays;
    _hour = hour;
    _reschedule();
  }

  void _reschedule() {
    final now = DateTime.now();
    _reminders = _tasks.where((t) => !t.dueDate.isBefore(now)).toList();
    final plan = <MaintenanceTask, DateTime>{};
    if (_on) {
      for (final reminder in _reminders) {
        final when = reminderTime(reminder.dueDate, now, leadDays: _leadDays, hour: _hour);
        if (when != null) plan[reminder] = when;
      }
    }
    notifyListeners();
    // One sync at a time, so an older run can't cancel or re-add what a newer one decided.
    _queue = _queue.then((_) => _sync(plan)).catchError((Object e) => debugPrint('Reminder sync failed: $e'));
  }

  Future<void> _sync(Map<MaintenanceTask, DateTime> plan) async {
    for (final e in plan.entries) {
      await _scheduleNotification(e.key, e.value); // same id + time every call, so it never re-fires
    }
    // Cancel everything else pending on the phone: jobs done, deleted or past, reminders off,
    // and alarms left by an earlier run of the app.
    final keep = plan.keys.map(_notificationId).toSet();
    for (final p in await flutterLocalNotificationsPlugin.pendingNotificationRequests()) {
      if (!keep.contains(p.id)) await flutterLocalNotificationsPlugin.cancel(p.id);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _scheduleNotification(MaintenanceTask task, DateTime scheduledDate) async {
    final androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'your_channel_id',
      'Service Reminders',
      channelDescription: 'Channel for service reminders',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );
    final platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      _notificationId(task),
      '${task.task} · ${relativeDue(task.dueDate)}',
      '${task.vehicleName} · ${longDate(task.dueDate)}. Mark it done in I Am A Mechanic.',
      tz.TZDateTime.from(scheduledDate, tz.local),
      platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> snoozeReminder(MaintenanceTask task, Duration snoozeDuration) =>
      _repo.snooze(task, snoozeDuration);

  Future<void> completeReminder(MaintenanceTask task) => _repo.complete(task);
}

/// When to remind about a job due on [due]: [hour] o'clock [leadDays] days
/// before, or on the day if that has passed; null once both have passed.
DateTime? reminderTime(DateTime due, DateTime now, {int leadDays = 7, int hour = 9}) {
  final day = DateTime(due.year, due.month, due.day, hour);
  for (final t in [day.subtract(Duration(days: leadDays)), day]) {
    if (t.isAfter(now)) return t;
  }
  return null;
}
