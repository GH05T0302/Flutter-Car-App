import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ggt_assignment/main.dart'; // Ensure you import main.dart to access flutterLocalNotificationsPlugin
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
  Set<int> _scheduledIds = {};

  // Positive 32-bit id derived from the task id (notification ids must fit an int32).
  int _notificationId(MaintenanceTask t) => t.id.hashCode & 0x7fffffff;

  /// Re-subscribes whenever the signed-in user changes (called from main.dart).
  void bind(String? uid) {
    if (uid == _boundUid) return;
    _boundUid = uid;
    _subscription?.cancel();
    _reminders = [];
    _cancelAll();
    if (uid == null) return;
    _subscription = _repo.watch().listen((tasks) {
      final now = DateTime.now();
      _reminders = tasks.where((t) => !t.dueDate.isBefore(now)).toList();

      // 9am a week ahead, else 9am on the day. A fixed time, so rescheduling on
      // every stream update never re-fires a reminder.
      final ids = <int>{};
      for (final reminder in _reminders) {
        final when = reminderTime(reminder.dueDate, now);
        if (when == null) continue;
        ids.add(_notificationId(reminder));
        _scheduleNotification(reminder, when);
      }
      // Cancel notifications for tasks that were completed, deleted or are now past.
      for (final stale in _scheduledIds.difference(ids)) {
        flutterLocalNotificationsPlugin.cancel(stale);
      }
      _scheduledIds = ids;
      notifyListeners();
    }, onError: (e) => debugPrint('Reminder stream error: $e'));
  }

  void _cancelAll() {
    for (final id in _scheduledIds) {
      flutterLocalNotificationsPlugin.cancel(id);
    }
    _scheduledIds = {};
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
      'Service Reminder',
      'Your task "${task.task}" is due on ${task.dueDate.toIso8601String().split('T').first}.',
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

/// When to remind about a job due on [due]: 9am a week before, or 9am on the
/// day if that has passed; null once both have passed.
DateTime? reminderTime(DateTime due, DateTime now) {
  final day = DateTime(due.year, due.month, due.day, 9);
  for (final t in [day.subtract(const Duration(days: 7)), day]) {
    if (t.isAfter(now)) return t;
  }
  return null;
}
