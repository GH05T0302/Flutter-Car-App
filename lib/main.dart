import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:ggt_assignment/features/auth/auth_provider.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/auth/login_screen.dart';
import 'package:ggt_assignment/features/dashboard/dashboard_screen.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_repository.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_repository.dart';
import 'package:ggt_assignment/features/service_history/service_repository.dart';
import 'package:ggt_assignment/features/service_history/service_provider.dart';
import 'package:ggt_assignment/features/reminders/notification_taps.dart';
import 'package:ggt_assignment/features/reminders/reminder_provider.dart';
import 'package:ggt_assignment/core/notifications.dart';
import 'package:ggt_assignment/core/settings_provider.dart';
import 'package:ggt_assignment/features/log/log_provider.dart';
import 'package:ggt_assignment/features/log/log_repository.dart';
import 'package:ggt_assignment/features/renewals/renewal_provider.dart';
import 'package:ggt_assignment/features/renewals/renewal_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@drawable/ic_stat_mark');

  final InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: DarwinInitializationSettings(), // asks for notification permission on iOS
  );

  await flutterLocalNotificationsPlugin.initialize(initializationSettings,
      onDidReceiveNotificationResponse: onNotificationTap);
  // Opened by tapping a notification while the app was closed.
  final launch = await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
  if (launch?.didNotificationLaunchApp ?? false) notificationTaps.value = launch!.notificationResponse?.payload;
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission(); // Android 13+

  // Loaded before the first frame so the saved theme never flashes.
  final settings = await SettingsProvider.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    // Data providers live above MaterialApp so pushed routes can reach them;
    // bind() re-subscribes them when the signed-in user changes.
    return MultiProvider(
      providers: [
        ChangeNotifierProxyProvider<AuthProvider, VehicleProvider>(
          create: (_) => VehicleProvider(VehicleRepository()),
          update: (_, auth, p) => p!..bind(auth.user?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ServiceProvider>(
          create: (_) => ServiceProvider(ServiceRepository()),
          update: (_, auth, p) => p!..bind(auth.user?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, RenewalProvider>(
          create: (_) => RenewalProvider(RenewalRepository()),
          update: (_, auth, p) => p!..bind(auth.user?.id),
        ),
        // A Log price change moves the bill to a new row; renewals priced from it follow.
        ChangeNotifierProxyProvider2<AuthProvider, RenewalProvider, LogProvider>(
          create: (_) => LogProvider(LogRepository()),
          update: (_, auth, renewals, p) => p!
            ..bind(auth.user?.id)
            ..onBillReplaced = renewals.relinkBill,
        ),
        ChangeNotifierProxyProvider<AuthProvider, MaintenanceProvider>(
          create: (_) => MaintenanceProvider(MaintenanceRepository()),
          update: (_, auth, p) => p!..bind(auth.user?.id),
        ),
        // Not lazy: nothing on screen reads it, but it schedules the notifications.
        ChangeNotifierProxyProvider4<AuthProvider, SettingsProvider, VehicleProvider, RenewalProvider,
            ReminderProvider>(
          lazy: false,
          create: (_) => ReminderProvider(MaintenanceRepository()),
          update: (_, auth, s, cars, renewals, p) => p!
            ..bind(auth.user?.id)
            ..configure(
              on: s.remindersOn,
              leadDays: s.leadDays,
              hour: s.reminderHour,
              odometerOn: s.odometerCheck,
              odometerDay: s.odometerDay,
              renewals: renewals.renewals,
              carNames: {for (final v in cars.vehicles) v.id!: v.nickname ?? v.displayName},
              // Adding a car counts as reading it, so a new car isn't asked about the same day.
              lastReadings: {
                for (final v in cars.vehicles)
                  v.id!: [s.lastReading(v.id!), v.createdAt].whereType<DateTime>().fold<DateTime?>(
                      null, (a, b) => a == null || b.isAfter(a) ? b : a),
              },
            ),
        ),
      ],
      child: MaterialApp(
        title: 'I Am A Mechanic',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: messengerKey,
        themeMode: settings.themeMode,
        theme: appTheme(settings.themeName, Brightness.light),
        darkTheme: appTheme(settings.themeName, Brightness.dark),
        // Auth gate: signed in -> dashboard, otherwise login.
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) =>
              auth.user == null ? const LoginPage() : const Dashboard(),
        ),
      ),
    );
  }
}
