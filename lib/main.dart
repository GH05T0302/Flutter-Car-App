import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ggt_assignment/core/supabase.dart';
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
  );

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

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

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final uid = authProvider.user?.id ?? '';
        return MultiProvider(
          // New key per user so every provider re-subscribes to that user's data.
          key: ValueKey(uid),
          providers: [
            ChangeNotifierProvider(create: (_) => VehicleProvider(VehicleRepository())),
            ChangeNotifierProvider(create: (_) => ServiceProvider(ServiceRepository())),
            ChangeNotifierProvider(create: (_) => MaintenanceProvider(MaintenanceRepository())),
            ChangeNotifierProvider(create: (_) => ReminderProvider(MaintenanceRepository())),
          ],
          child: MaterialApp(
            themeMode: themeProvider.themeMode,
            theme: lightTheme,
            darkTheme: darkTheme,
            initialRoute: '/',
            routes: {
              '/': (context) => LoginPage(),
              '/Dashboard': (context) => Dashboard(),
              '/VehicleList': (context) => VehicleListScreen(),
              '/TaskList': (context) => TaskListScreen(),
              '/ServiceLog': (context) => ServiceLogScreen(),
              '/Reminders': (context) => ReminderScreen(),
            },
          ),
        );
      },
    );
  }
}
