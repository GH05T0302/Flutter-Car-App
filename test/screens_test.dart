// Renders each main screen with sample data to PNGs in build/screens/ (light and
// dark) for visual review. Always passes; it checks nothing but that screens build.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:ggt_assignment/core/theme.dart';
import 'package:ggt_assignment/core/toast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ggt_assignment/features/auth/auth_provider.dart';
import 'package:ggt_assignment/features/auth/login_screen.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:ggt_assignment/features/settings/settings_screen.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_form_screen.dart';
import 'package:ggt_assignment/features/dashboard/dashboard_screen.dart';
import 'package:ggt_assignment/features/maintenance/add_edit_task_screen.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_provider.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_repository.dart';
import 'package:ggt_assignment/features/maintenance/maintenance_task.dart';
import 'package:ggt_assignment/features/service_history/service_log.dart';
import 'package:ggt_assignment/features/service_history/service_provider.dart';
import 'package:ggt_assignment/features/service_history/service_repository.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_provider.dart';
import 'package:ggt_assignment/features/vehicles/vehicle_repository.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/log_provider.dart';
import 'package:ggt_assignment/features/log/log_repository.dart';
import 'package:ggt_assignment/features/log/log_entry_screen.dart';

// Sample data, test-only.
final _now = DateTime.now();
DateTime _in(int days) => DateTime(_now.year, _now.month, _now.day).add(Duration(days: days));

const _cars = [
  Vehicle(
      id: 'c1',
      make: 'Toyota',
      model: 'Corolla',
      year: 2019,
      mileage: 84200,
      nickname: 'Daily',
      trim: '1.8 GLi',
      fuel: 'Petrol',
      gearbox: 'CVT',
      plate: 'AB 123 CD'),
  Vehicle(id: 'c2', make: 'Honda', model: 'Jazz', year: 2015, mileage: 121450),
];

MaintenanceTask _t(String id, String job, String car, int km, int days) => MaintenanceTask(
    id: id,
    task: job,
    vehicleId: car,
    vehicleName: car == 'c1' ? 'Toyota Corolla' : 'Honda Jazz',
    mileage: km,
    dueDate: _in(days));

final _tasks = [
  _t('t1', 'Brake check', 'c2', 121000, -3),
  _t('t2', 'Oil change', 'c1', 85000, 5),
  _t('t3', 'Tyre rotation', 'c1', 90000, 26),
  _t('t4', 'Annual inspection', 'c2', 125000, 118),
  _t('t5', 'Air filter', 'c1', 95000, 210),
];

ServiceLog _l(String job, String car, int km, int doneDaysAgo, int lateDays) => ServiceLog(
    id: '$job$doneDaysAgo',
    task: job,
    vehicleId: car,
    vehicleName: car == 'c1' ? 'Toyota Corolla' : 'Honda Jazz',
    mileage: km,
    dueDate: _in(-doneDaysAgo - lateDays),
    completedDate: _in(-doneDaysAgo));

final _logs = [
  _l('Oil change', 'c1', 75100, 40, 0),
  _l('Battery check', 'c2', 116900, 130, 0),
  _l('Brake pads', 'c2', 112300, 260, 3),
  _l('Oil change', 'c1', 66000, 400, 0),
];

class _Cars extends VehicleRepository {
  final List<Vehicle> v;
  final updated = <Vehicle>[];
  _Cars(this.v);
  @override
  Stream<List<Vehicle>> watch() => Stream.value(v);
  @override
  Future<void> update(Vehicle v) async => updated.add(v);
}

class _Jobs extends MaintenanceRepository {
  final List<MaintenanceTask> t;
  _Jobs(this.t);
  @override
  Stream<List<MaintenanceTask>> watch() => Stream.value(t);
}

class _Logs extends ServiceRepository {
  @override
  Stream<List<ServiceLog>> watch() => Stream.value(_logs);
}

class _Entries extends LogRepository {
  final List<LogEntry> e;
  final bool fail;
  final added = <LogEntry>[];
  _Entries(this.e, {this.fail = false});
  @override
  Stream<List<LogEntry>> watch() => Stream.value(e);
  @override
  Future<LogEntry> add(LogEntry e) async {
    if (fail) throw Exception('offline');
    added.add(e);
    return e.copyWith(id: 'new');
  }
}

Future<void> _loadFonts() async {
  final archivo = FontLoader('Archivo')..addFont(rootBundle.load('assets/fonts/Archivo.ttf'));
  await archivo.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (root != null && icons.existsSync()) {
    final l = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await l.load();
  }
}

final _boundary = GlobalKey();

Future<void> _shoot(
  WidgetTester tester,
  String name,
  Widget screen, {
  ThemeMode mode = ThemeMode.light,
  List<Vehicle> cars = _cars,
  List<MaintenanceTask>? tasks,
  List<LogEntry> entries = const [],
  _Entries? logRepo,
  _Cars? carRepo,
  double textScale = 1,
  Future<void> Function(WidgetTester)? act,
}) async {
  SharedPreferences.setMockInitialValues({'units': 'km', 'currency': '£', 'volume': 'litres'});
  final settings = await SettingsProvider.load();
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  final app = MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(create: (_) => _Auth()),
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider(create: (_) => VehicleProvider(carRepo ?? _Cars(cars))..bind('u')),
      ChangeNotifierProvider(create: (_) => MaintenanceProvider(_Jobs(tasks ?? _tasks))..bind('u')),
      ChangeNotifierProvider(create: (_) => ServiceProvider(_Logs())..bind('u')),
      ChangeNotifierProvider(create: (_) => LogProvider(logRepo ?? _Entries(entries))..bind('u')),
    ],
    child: RepaintBoundary(
      key: _boundary,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: messengerKey,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: mode,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: screen,
      ),
    ),
  );
  // Draw real elevation shadows instead of the test default solid outlines.
  debugDisableShadows = false;
  await tester.pumpWidget(app);
  await tester.runAsync(() async {
    await precacheImage(const AssetImage('assets/brand/mark.png'), tester.element(find.byType(Scaffold).first));
  });
  await tester.pumpAndSettle();
  if (act != null) {
    await act(tester);
    await tester.pumpAndSettle();
  }

  final dir = Directory('build/screens')..createSync(recursive: true);
  await tester.runAsync(() async {
    final b = _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2.625);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    File('${dir.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
  debugDisableShadows = true;
}

void main() {
  setUpAll(_loadFonts);

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    final m = mode.name;
    testWidgets('home $m', (t) => _shoot(t, 'home-$m', const Dashboard(), mode: mode));
    testWidgets('schedule $m', (t) => _shoot(t, 'schedule-$m', const Dashboard(initialIndex: 2), mode: mode));
    testWidgets('login $m', (t) => _shoot(t, 'login-$m', const LoginPage(), mode: mode));
  }

  testWidgets('home on time', (t) =>
      _shoot(t, 'home-ontime-light', const Dashboard(), tasks: _tasks.skip(1).toList()));
  testWidgets('home nothing booked', (t) => _shoot(t, 'home-empty-light', const Dashboard(), tasks: []));
  testWidgets('home no cars', (t) => _shoot(t, 'home-nocars-light', const Dashboard(), cars: [], tasks: []));
  testWidgets('home large text', (t) => _shoot(t, 'home-text130-light', const Dashboard(), textScale: 1.3));
  testWidgets('cars', (t) => _shoot(t, 'cars-light', const Dashboard(initialIndex: 1)));
  testWidgets('history', (t) => _shoot(t, 'history-light', const Dashboard(initialIndex: 3)));
  testWidgets('history dark', (t) => _shoot(t, 'history-dark', const Dashboard(initialIndex: 3), mode: ThemeMode.dark));
  testWidgets('new job', (t) => _shoot(t, 'newjob-light', const AddEditTaskScreen()));
  testWidgets('settings', (t) => _shoot(t, 'settings-light', const SettingsScreen()));
  testWidgets('settings dark', (t) => _shoot(t, 'settings-dark', const SettingsScreen(), mode: ThemeMode.dark));
  testWidgets('settings reminders off', (t) => _shoot(t, 'settings-off-light', const SettingsScreen(),
      act: (t) => t.tap(find.byType(Switch))));
  testWidgets('add car', (t) => _shoot(t, 'addcar-light', const VehicleFormScreen()));
  testWidgets('edit car', (t) => _shoot(t, 'editcar-light', VehicleFormScreen(vehicle: _cars.first)));
  testWidgets('job menu', (t) => _shoot(t, 'jobmenu-light', const Dashboard(initialIndex: 2),
      act: (t) => t.tap(find.byTooltip('Job actions').first)));
  testWidgets('swipe done', (t) => _shoot(t, 'swipe-light', const Dashboard(initialIndex: 2),
      act: (t) async {
        final g = await t.startGesture(t.getCenter(find.text('Oil change').first));
        await g.moveBy(const Offset(160, 0));
        await t.pump();
      }));

  testWidgets('log fuel', (t) => _shoot(t, 'logfuel-light', const LogEntryScreen(vehicleId: 'c1')));
  testWidgets('log bill', (t) => _shoot(t, 'logbill-light', const LogEntryScreen(vehicleId: 'c1'),
      act: (t) => t.tap(find.text('Bill'))));
  testWidgets('log charge dark', (t) => _shoot(t, 'logcharge-dark', const LogEntryScreen(vehicleId: 'c2'),
      mode: ThemeMode.dark, act: (t) => t.tap(find.text('Charge'))));

  testWidgets('save keeps typed values when the repository throws', (t) async {
    await _shoot(t, 'logfail-light', const LogEntryScreen(vehicleId: 'c1'), logRepo: _Entries([], fail: true),
        act: (t) async {
      await t.enterText(find.widgetWithText(TextFormField, 'Total'), '54.10');
      await t.ensureVisible(find.text('Save'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save'));
    });
    expect(find.text('54.10'), findsOneWidget);
    expect(find.byType(LogEntryScreen), findsOneWidget);
    expect(find.text("Couldn't save, try again."), findsOneWidget);
  });

  Future<_Cars> logAt(WidgetTester t, String km) async {
    final cars = _Cars(_cars);
    final log = _Entries([]);
    await _shoot(t, 'logodo-light', const LogEntryScreen(vehicleId: 'c1'), carRepo: cars, logRepo: log,
        act: (t) async {
      await t.enterText(find.widgetWithText(TextFormField, 'Total'), '54.10');
      await t.enterText(find.widgetWithText(TextFormField, 'Odometer'), km);
      await t.ensureVisible(find.text('Save'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save'));
    });
    expect(log.added.single.odometer, int.parse(km));
    return cars;
  }

  testWidgets('odometer never lowers the car', (t) async {
    expect((await logAt(t, '84000')).updated, isEmpty); // car is at 84,200 km
  });

  testWidgets('a higher odometer reading updates the car', (t) async {
    expect((await logAt(t, '85000')).updated.single.mileage, 85000);
  });
}

class _Auth extends AuthProvider {
  _Auth() : super.forTest();
  @override
  String? get email => 'sam@example.com';
}
