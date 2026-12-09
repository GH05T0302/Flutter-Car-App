import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ggt_assignment/core/supabase.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:ggt_assignment/features/auth/auth_provider.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/maintenance/task_list_screen.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_list_screen.dart';
import 'package:ggt_assignment/features/auth/login_screen.dart';
import 'package:ggt_assignment/features/dashboard/dashboard_screen.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_repository.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_repository.dart';
import 'package:ggt_assignment/features/service_history/service_repository.dart';
import 'package:ggt_assignment/features/service_history/service_provider.dart';
import 'package:ggt_assignment/features/service_history/service_log_screen.dart';
import 'package:ggt_assignment/features/reminders/reminder_provider.dart';
import 'package:ggt_assignment/features/reminders/reminder_screen.dart';
import 'package:ggt_assignment/features/settings/theme_provider.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

final lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    brightness: Brightness.light,
    seedColor: const Color.fromARGB(255, 209, 44, 3),
  ),
  textTheme: GoogleFonts.latoTextTheme(),
);

final darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    brightness: Brightness.dark,
    seedColor: const Color.fromARGB(255, 209, 44, 3),
  ),
  textTheme: GoogleFonts.latoTextTheme(),
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  final InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: DarwinInitializationSettings(), // asks for notification permission on iOS
  );

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission(); // Android 13+

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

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
        ChangeNotifierProxyProvider<AuthProvider, MaintenanceProvider>(
          create: (_) => MaintenanceProvider(MaintenanceRepository()),
          update: (_, auth, p) => p!..bind(auth.user?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ReminderProvider>(
          create: (_) => ReminderProvider(MaintenanceRepository()),
          update: (_, auth, p) => p!..bind(auth.user?.id),
        ),
      ],
      child: MaterialApp(
        scaffoldMessengerKey: messengerKey,
        themeMode: themeProvider.themeMode,
        theme: lightTheme,
        darkTheme: darkTheme,
        // Auth gate: signed in -> dashboard, otherwise login.
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) =>
              auth.user == null ? const LoginPage() : Dashboard(),
        ),
        routes: {
          '/Dashboard': (context) => Dashboard(),
          '/VehicleList': (context) => VehicleListScreen(),
          '/TaskList': (context) => TaskListScreen(),
          '/ServiceLog': (context) => ServiceLogScreen(),
          '/Reminders': (context) => ReminderScreen(),
        },
      ),
    );
  }
}
