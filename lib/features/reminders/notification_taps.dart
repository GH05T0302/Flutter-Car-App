import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// The payload of the notification the user tapped (job:<id>, renewal:<id> or odometer),
/// until the dashboard opens it. Set at a cold start too, so it waits through sign-in.
final notificationTaps = ValueNotifier<String?>(null);

void onNotificationTap(NotificationResponse r) => notificationTaps.value = r.payload;
