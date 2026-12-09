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
    fetchReminders();
    tz.initializeTimeZones();
  }

  List<MaintenanceTask> _reminders = [];
  List<MaintenanceTask> get reminders => _reminders;

  Future<void> fetchReminders() async {
    _subscription?.cancel();
    _subscription = _repo.watch().listen((tasks) {
      final now = DateTime.now();
      _reminders = tasks.where((t) => !t.dueDate.isBefore(now)).toList();

      // Notify a week ahead; if that is already past, in one minute.
      // Stable per-task ids make rescheduling replace, not duplicate.
      for (final reminder in _reminders) {
        final scheduledDate = reminder.dueDate.subtract(const Duration(days: 7));
        _scheduleNotification(
          reminder,
          scheduledDate.isBefore(now) ? now.add(const Duration(minutes: 1)) : scheduledDate,
        );
      }
      notifyListeners();
    }, onError: (e) => debugPrint('Reminder stream error: $e'));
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
      task.id.hashCode,
      'Service Reminder',
      'Your task "${task.task}" is due on ${task.dueDate.toIso8601String().split('T').first}.',
      tz.TZDateTime.from(scheduledDate, tz.local),
      platformChannelSpecifics,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> snoozeReminder(MaintenanceTask task, Duration snoozeDuration) =>
      _repo.snooze(task, snoozeDuration);

  Future<void> completeReminder(MaintenanceTask task) => _repo.complete(task);
}
