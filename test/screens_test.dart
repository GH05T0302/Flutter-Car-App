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
import 'package:ggt_assignment/core/settings_provider.dart';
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
import 'package:ggt_assignment/features/log/log_screen.dart';
import 'package:ggt_assignment/features/log/repeating_costs_screen.dart';
import 'package:ggt_assignment/features/reminders/notification_taps.dart';
import 'package:ggt_assignment/features/renewals/renewal.dart';
import 'package:ggt_assignment/features/renewals/renewal_form_screen.dart';
import 'package:ggt_assignment/features/renewals/renewal_provider.dart';
import 'package:ggt_assignment/features/renewals/renewal_repository.dart';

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

ServiceLog _l(String job, String car, int km, int doneDaysAgo, int lateDays, {double? cost}) => ServiceLog(
    id: '$job$doneDaysAgo',
    task: job,
    vehicleId: car,
    vehicleName: car == 'c1' ? 'Toyota Corolla' : 'Honda Jazz',
    mileage: km,
    dueDate: _in(-doneDaysAgo - lateDays),
    completedDate: _in(-doneDaysAgo),
    cost: cost);

LogEntry _fuel(double l, int km, int daysAgo, {bool full = true, String car = 'c1'}) => LogEntry(
    id: 'f$km', vehicleId: car, kind: LogKind.fuel, date: _in(-daysAgo), amount: l * 1.45,
    quantity: l, odometer: km, fullTank: full, note: 'Shell');
LogEntry _charge(double kWh, int km, int daysAgo, {String car = 'c2'}) => LogEntry(
    id: 'k$km', vehicleId: car, kind: LogKind.charge, date: _in(-daysAgo), amount: kWh * 0.25,
    quantity: kWh, odometer: km);

final _entries = [
  _fuel(40, 83000, 60),
  _fuel(20, 83300, 40, full: false),
  _fuel(30, 83500, 20),
  _fuel(35, 84200, 2),
  LogEntry(id: 'ins', vehicleId: 'c1', kind: LogKind.bill, date: DateTime(_now.year, _now.month - 6, 1),
      amount: 41.40, category: 'Insurance', repeatEvery: Repeat.month),
  _charge(41, 121000, 30),
  _charge(30, 121250, 3),
];

final _logs = [
  _l('Oil change', 'c1', 75100, 4, 0, cost: 69),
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

/// Cars that arrive late, as after a cold start.
class _SlowCars extends _Cars {
  _SlowCars(super.v);
  @override
  Stream<List<Vehicle>> watch() => Stream.fromFuture(Future.delayed(const Duration(milliseconds: 500), () => v));
}

class _Jobs extends MaintenanceRepository {
  final List<MaintenanceTask> t;
  _Jobs(this.t);
  @override
  Stream<List<MaintenanceTask>> watch() => Stream.value(t);
}

class _Logs extends ServiceRepository {
  final List<ServiceLog> l;
  _Logs([List<ServiceLog>? l]) : l = l ?? _logs;
  @override
  Stream<List<ServiceLog>> watch() => Stream.value(l);
  @override
  Future<void> setCost(String id, double? cost) async => _costsSet.add(cost);
}

final _costsSet = <double?>[];

class _Entries extends LogRepository {
  final List<LogEntry> e;
  final bool fail;
  final added = <LogEntry>[];
  final updated = <LogEntry>[];
  _Entries(this.e, {this.fail = false});
  @override
  Future<void> update(LogEntry e) async => updated.add(e);
  @override
  Stream<List<LogEntry>> watch() => Stream.value(e);
  @override
  Future<LogEntry> add(LogEntry e) async {
    if (fail) throw Exception('offline');
    added.add(e);
    return e.copyWith(id: 'new');
  }
}

final _renewals = [
  Renewal(id: 'r1', vehicleId: 'c1', title: 'MOT', dueDate: _in(23), everyMonths: 12),
  Renewal(id: 'r2', vehicleId: 'c1', title: 'Insurance', dueDate: _in(-3), everyMonths: 12, billId: 'ins'),
  Renewal(id: 'r3', title: 'Driving licence', dueDate: _in(400), everyMonths: 120),
  Renewal(id: 'r4', vehicleId: 'gone', title: 'Road tax', dueDate: _in(40), everyMonths: 12),
];

class _Renewals extends RenewalRepository {
  final List<Renewal> r;
  final bool fail, failRelink;
  final added = <Renewal>[];
  final updated = <Renewal>[];
  final relinked = <(String, String)>[];
  _Renewals(this.r, {this.fail = false, this.failRelink = false});
  @override
  Stream<List<Renewal>> watch() => Stream.value(r);
  @override
  Future<Renewal> add(Renewal x) async {
    if (fail) throw Exception('offline');
    added.add(x);
    return x.copyWith(id: 'rnew');
  }

  @override
  Future<void> update(Renewal x) async {
    if (fail) throw Exception('offline');
    updated.add(x);
  }

  @override
  Future<void> relinkBill(String oldBillId, String newBillId) async {
    if (failRelink) throw Exception('offline');
    relinked.add((oldBillId, newBillId));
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
  List<Renewal> renewals = const [],
  _Renewals? renewalRepo,
  List<ServiceLog>? services,
  double textScale = 1,
  String theme = 'Showroom',
  Future<void> Function(WidgetTester)? act,
}) async {
  SharedPreferences.setMockInitialValues({'units': 'km', 'currency': '£', 'volume': 'litres', 'themeName': theme});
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
      ChangeNotifierProvider(create: (_) => ServiceProvider(_Logs(services))..bind('u')),
      ChangeNotifierProvider(create: (_) => RenewalProvider(renewalRepo ?? _Renewals(renewals))..bind('u')),
      ChangeNotifierProxyProvider<RenewalProvider, LogProvider>(
          create: (_) => LogProvider(logRepo ?? _Entries(entries))..bind('u'),
          update: (_, r, p) => p!..onBillReplaced = r.relinkBill),
    ],
    child: RepaintBoundary(
      key: _boundary,
      child: ListenableBuilder(listenable: settings, builder: (_, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: messengerKey,
        theme: appTheme(settings.themeName, Brightness.light),
        darkTheme: appTheme(settings.themeName, Brightness.dark),
        themeMode: mode,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: screen,
      )),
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

  for (final theme in themeNames.skip(1)) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('home in $theme ${mode.name}',
          (t) => _shoot(t, 'home-${theme.toLowerCase()}-${mode.name}', const Dashboard(), mode: mode, theme: theme));
    }
  }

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
  testWidgets('log all cars', (t) => _shoot(t, 'log-light', const Dashboard(initialIndex: 3), entries: _entries));
  testWidgets('log dark', (t) =>
      _shoot(t, 'log-dark', const Dashboard(initialIndex: 3), entries: _entries, mode: ThemeMode.dark));
  testWidgets('log one car', (t) => _shoot(t, 'log-onecar-light', const LogScreen(), entries: _entries,
      act: (t) async {
        await t.tap(find.text('All cars'));
        await t.pumpAndSettle();
        await t.tap(find.text('Daily').last);
      }));
  testWidgets('log empty', (t) => _shoot(t, 'log-empty-light', const LogScreen(), services: const []));
  testWidgets('one car shows separate fuel and charge economy', (t) async {
    await _shoot(t, 'log-phev-light', const LogScreen(), cars: [_cars.first], entries: [
      _fuel(40, 83000, 60),
      _fuel(30, 83500, 20),
      _charge(10, 83100, 50, car: 'c1'),
      _charge(8, 83400, 30, car: 'c1'),
    ]);
    expect(find.textContaining('L/100 km'), findsOneWidget);
    expect(find.textContaining('km/kWh'), findsOneWidget);
  });
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('renewals ${mode.name}', (t) async {
      await _shoot(t, 'renewals-${mode.name}', const Dashboard(initialIndex: 4), renewals: _renewals, mode: mode);
      expect(find.text('Overdue'), findsOneWidget);
      expect(find.text('This month'), findsOneWidget);
      expect(find.text('Later'), findsOneWidget);
      expect(find.text('You'), findsOneWidget); // a personal renewal names its owner
      expect(find.text('Road tax'), findsNothing); // renewal for a missing car is hidden
    });
  }
  testWidgets('renewals empty', (t) async {
    await _shoot(t, 'renewals-empty-light', const Dashboard(initialIndex: 4));
    expect(find.text('No renewals yet'), findsOneWidget);
  });
  testWidgets('renewal form', (t) async {
    await _shoot(t, 'renewalform-light', const RenewalFormScreen(), act: (t) async {
      await t.tap(find.widgetWithText(ActionChip, 'Insurance'));
    });
    expect(find.text('Every year'), findsOneWidget);
  });
  testWidgets('a new renewal starts on the first car once cars load', (t) async {
    await _shoot(t, 'renewalcar-light', const RenewalFormScreen());
    expect(find.text('Daily'), findsOneWidget);
  });
  testWidgets('saving a renewal keeps its bill link while the Log is still loading', (t) async {
    final rs = _Renewals(_renewals);
    await _shoot(t, 'renewalkeeplink-light', RenewalFormScreen(renewal: _renewals[1]), renewalRepo: rs, act: (t) async {
      await t.ensureVisible(find.text('Save'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save'));
    });
    expect(rs.updated.single.billId, 'ins');
  });
  testWidgets('renewal save keeps values on failure', (t) async {
    await _shoot(t, 'renewalfail-light', const RenewalFormScreen(), renewalRepo: _Renewals([], fail: true),
        act: (t) async {
      await t.enterText(find.widgetWithText(TextFormField, 'Name'), 'Parking permit');
      await t.tap(find.text('Save'));
    });
    expect(find.text('Parking permit'), findsWidgets);
    expect(find.byType(RenewalFormScreen), findsOneWidget);
    expect(find.text("Couldn't save, try again."), findsOneWidget);
  });
  group('renewed', () {
    Future<void> renew(WidgetTester t, String title, {String? price, String? paid}) async {
      await t.tap(find.descendant(of: find.widgetWithText(ListTile, title), matching: find.byTooltip('More')));
      await t.pumpAndSettle();
      await t.tap(find.text('Renewed'));
      await t.pumpAndSettle();
      if (price != null) await t.enterText(find.byType(TextField), price);
      if (paid != null) await t.tap(find.text(paid));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Save'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save'));
    }

    final today = DateTime(_now.year, _now.month, _now.day);

    testWidgets('with no price only moves the date', (t) async {
      final rs = _Renewals(_renewals), log = _Entries(_entries);
      await _shoot(t, 'renewed-light', const Dashboard(initialIndex: 4), renewalRepo: rs, logRepo: log,
          act: (t) => renew(t, 'MOT'));
      expect(rs.updated.single.dueDate, nextDue(_in(23), 12));
      expect(log.added, isEmpty);
    });

    testWidgets('paid yearly adds a one-off bill', (t) async {
      final rs = _Renewals([Renewal(id: 'r5', vehicleId: 'c1', title: 'Road tax', dueDate: _in(10), everyMonths: 12)]);
      final log = _Entries(_entries);
      await _shoot(t, 'renewedyear-light', const Dashboard(initialIndex: 4), renewalRepo: rs, logRepo: log,
          act: (t) => renew(t, 'Road tax', price: '190', paid: 'Yearly'));
      final e = log.added.single;
      expect([e.kind, e.amount, e.category, e.repeatEvery], [LogKind.bill, 190.0, 'Road tax', null]);
      expect(DateTime(e.date.year, e.date.month, e.date.day), today);
    });

    testWidgets('with a linked bill changes its price', (t) async {
      final rs = _Renewals(_renewals), log = _Entries(_entries);
      await _shoot(t, 'renewedlinked-light', const Dashboard(initialIndex: 4), renewalRepo: rs, logRepo: log,
          act: (t) => renew(t, 'Insurance', price: '45'));
      final added = log.added.single;
      expect([added.amount, added.repeatEvery], [45.0, Repeat.month]);
      expect(added.date.day, 1);
      expect(added.date.isBefore(_in(-3)), isFalse);
      final ended = log.updated.single;
      expect(ended.id, 'ins');
      expect(ended.repeatUntil, DateTime(added.date.year, added.date.month, added.date.day - 1));
      expect(rs.relinked, [('ins', 'new')]);
    });

    testWidgets('paid monthly with no bill creates and links one', (t) async {
      final rs = _Renewals(
          [Renewal(id: 'r6', vehicleId: 'c1', title: 'Breakdown cover', dueDate: _in(5), everyMonths: 12)]);
      final log = _Entries(_entries);
      await _shoot(t, 'renewedmonth-light', const Dashboard(initialIndex: 4), renewalRepo: rs, logRepo: log,
          act: (t) => renew(t, 'Breakdown cover', price: '8', paid: 'Monthly'));
      final e = log.added.single;
      expect([e.amount, e.repeatEvery, e.date], [8.0, Repeat.month, _in(5)]);
      expect(rs.updated.last.billId, 'new');
    });

    testWidgets('on an ended bill it asks how it was paid and adds a one-off', (t) async {
      final ended = LogEntry(id: 'old', vehicleId: 'c1', kind: LogKind.bill, date: DateTime(_now.year - 1, 1, 5),
          amount: 40, category: 'Insurance', repeatEvery: Repeat.month, repeatUntil: _in(-60));
      final rs = _Renewals(
          [Renewal(id: 'r8', vehicleId: 'c1', title: 'Insurance', dueDate: _in(5), everyMonths: 12, billId: 'old')]);
      final log = _Entries([..._entries, ended]);
      await _shoot(t, 'renewedended-light', const Dashboard(initialIndex: 4), renewalRepo: rs, logRepo: log,
          act: (t) => renew(t, 'Insurance', price: '450', paid: 'Yearly'));
      expect([log.added.single.amount, log.added.single.repeatEvery], [450.0, null]);
      expect(log.updated, isEmpty);
    });

    testWidgets('says the cost is logged when only the link failed', (t) async {
      final rs = _Renewals(_renewals, failRelink: true), log = _Entries(_entries);
      await _shoot(t, 'renewedlinkfail-light', const Dashboard(initialIndex: 4), renewalRepo: rs, logRepo: log,
          act: (t) => renew(t, 'Insurance', price: '45'));
      expect(log.added, hasLength(1));
      expect(find.text("Renewed and the cost is in the Log, but it isn't linked to this renewal."), findsOneWidget);
    });

    testWidgets('a linked monthly bill asks the price a month', (t) async {
      await _shoot(t, 'renewedlabel-light', const Dashboard(initialIndex: 4), renewals: _renewals, entries: _entries,
          act: (t) async {
        await t.tap(find.descendant(of: find.widgetWithText(ListTile, 'Insurance'), matching: find.byTooltip('More')));
        await t.pumpAndSettle();
        await t.tap(find.text('Renewed'));
      });
      expect(find.text('New price a month'), findsOneWidget);
    });

    testWidgets('a personal renewal never asks the price', (t) async {
      await _shoot(t, 'renewedyou-light', const Dashboard(initialIndex: 4), renewals: _renewals, act: (t) async {
        await t.tap(find.descendant(
            of: find.widgetWithText(ListTile, 'Driving licence'), matching: find.byTooltip('More')));
        await t.pumpAndSettle();
        await t.tap(find.text('Renewed'));
      });
      expect(find.text('What did it cost?'), findsNothing);
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('a renewal that does not repeat offers Remove, not Renewed', (t) async {
      await _shoot(t, 'renewalremove-light', const Dashboard(initialIndex: 4),
          renewals: [Renewal(id: 'r7', vehicleId: 'c1', title: 'Warranty', dueDate: _in(90))], act: (t) async {
        await t.tap(find.byTooltip('More'));
      });
      expect(find.text('Remove'), findsOneWidget);
      expect(find.text('Renewed'), findsNothing);
    });
  });

  group('notification taps', () {
    Future<void> tap(WidgetTester t, String payload) async {
      notificationTaps.value = payload;
      addTearDown(() => notificationTaps.value = null);
      await t.pumpAndSettle();
    }

    testWidgets('the odometer nudge opens the check-in with each car prefilled', (t) async {
      await _shoot(t, 'odometer-light', const Dashboard(), act: (t) => tap(t, 'odometer'));
      expect(find.text('84200'), findsOneWidget);
      expect(find.text('121450'), findsOneWidget);
      expect(notificationTaps.value, isNull);
    });

    testWidgets('the odometer nudge tapped from a closed app waits for the cars', (t) async {
      notificationTaps.value = 'odometer'; // set at launch, before the dashboard exists
      addTearDown(() => notificationTaps.value = null);
      await _shoot(t, 'odometercold-light', const Dashboard(), carRepo: _SlowCars(_cars),
          act: (t) => t.pump(const Duration(seconds: 1)));
      expect(find.text('84200'), findsOneWidget);
    });

    testWidgets('the check-in saves a higher reading', (t) async {
      final cars = _Cars(_cars);
      await _shoot(t, 'odometersave-light', const Dashboard(), carRepo: cars, act: (t) async {
        await tap(t, 'odometer');
        await t.enterText(find.widgetWithText(TextFormField, 'Daily'), '85000');
        await t.tap(find.text('Save'));
      });
      expect(cars.updated.single.mileage, 85000);
    });

    testWidgets('the check-in refuses a lower reading', (t) async {
      final cars = _Cars(_cars);
      await _shoot(t, 'odometerlow-light', const Dashboard(), carRepo: cars, act: (t) async {
        await tap(t, 'odometer');
        await t.enterText(find.widgetWithText(TextFormField, 'Daily'), '80000');
        await t.tap(find.text('Save'));
      });
      expect(find.text("That's lower than the 84,200 km already recorded"), findsOneWidget);
      expect(cars.updated, isEmpty);
    });

    testWidgets('a renewal reminder opens that renewal', (t) async {
      await _shoot(t, 'taprenewal-light', const Dashboard(), renewals: _renewals, act: (t) => tap(t, 'renewal:r1'));
      expect(find.byType(RenewalFormScreen), findsOneWidget);
      expect(find.text('MOT'), findsWidgets);
    });

    testWidgets('a job reminder opens the schedule', (t) async {
      await _shoot(t, 'tapjob-light', const Dashboard(), act: (t) => tap(t, 'job:t1'));
      expect(t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 2);
    });
  });

  testWidgets('the delete account warning mentions renewals', (t) async {
    await _shoot(t, 'deleteaccount-light', const SettingsScreen(), act: (t) async {
      await t.scrollUntilVisible(find.text('Delete account'), 300);
      await t.ensureVisible(find.text('Delete account'));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete account'));
    });
    expect(find.textContaining('renewals'), findsOneWidget);
  });
  testWidgets('new job', (t) => _shoot(t, 'newjob-light', const AddEditTaskScreen()));
  testWidgets('settings', (t) => _shoot(t, 'settings-light', const SettingsScreen()));
  testWidgets('settings dark', (t) => _shoot(t, 'settings-dark', const SettingsScreen(), mode: ThemeMode.dark));
  testWidgets('settings reminders off', (t) => _shoot(t, 'settings-off-light', const SettingsScreen(),
      act: (t) => t.tap(find.byType(Switch).first)));
  testWidgets('add car', (t) => _shoot(t, 'addcar-light', const VehicleFormScreen()));
  testWidgets('edit car', (t) => _shoot(t, 'editcar-light', VehicleFormScreen(vehicle: _cars.first)));
  testWidgets('choosing a paint keeps it for that car', (t) async {
    await _shoot(t, 'editcar-light-paint', VehicleFormScreen(vehicle: _cars.first), act: (t) async {
      await t.scrollUntilVisible(find.byTooltip('Moss'), 300, scrollable: find.byType(Scrollable).first);
      await t.tap(find.byTooltip('Moss'));
    });
    expect((await SharedPreferences.getInstance()).getInt('paint.${_cars.first.id}'), 1);
  });
  testWidgets('job menu', (t) => _shoot(t, 'jobmenu-light', const Dashboard(initialIndex: 2),
      act: (t) => t.tap(find.byTooltip('Job actions').first)));
  testWidgets('swipe done', (t) => _shoot(t, 'swipe-light', const Dashboard(initialIndex: 2),
      act: (t) async {
        final g = await t.startGesture(t.getCenter(find.text('Oil change').first));
        // First move only crosses the touch slop; the second actually drags the row.
        await g.moveBy(const Offset(20, 0));
        await t.pump();
        await g.moveBy(const Offset(140, 0));
        await t.pump();
        expect(find.text('Mark done'), findsWidgets);
      }));

  testWidgets('settings with log options', (t) => _shoot(t, 'settings-log-light', const SettingsScreen(),
      act: (t) => t.drag(find.byType(CustomScrollView), const Offset(0, -500))));
  testWidgets('choosing a theme repaints the app in it', (t) async {
    await _shoot(t, 'settings-midnight-dark', const SettingsScreen(), mode: ThemeMode.dark, act: (t) async {
      await t.tap(find.bySemanticsLabel('Midnight theme'));
    });
    expect((await SharedPreferences.getInstance()).getString('themeName'), 'Midnight');
    expect(Theme.of(t.element(find.byType(SettingsScreen))).scaffoldBackgroundColor,
        themeSwatch('Midnight', Brightness.dark).first);
  });
  testWidgets('repeating costs', (t) => _shoot(t, 'repeating-light', const RepeatingCostsScreen(), entries: _entries));

  testWidgets('a new price for a repeating bill starts at its next payment', (t) async {
    final ins = _entries.firstWhere((e) => e.id == 'ins');
    final log = _Entries(_entries), rs = _Renewals(_renewals);
    await _shoot(t, 'logprice-light', LogEntryScreen(entry: ins), logRepo: log, renewalRepo: rs, act: (t) async {
      await t.enterText(find.widgetWithText(TextFormField, 'Total'), '45.00');
      await t.ensureVisible(find.text('Save'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save'));
    });
    final added = log.added.single;
    expect(added.amount, 45.0);
    expect(added.repeatEvery, Repeat.month);
    expect(added.date.isAfter(_now), isTrue);
    expect(added.date.day, 1);
    final ended = log.updated.single;
    expect(ended.amount, 41.40);
    expect(ended.repeatUntil, DateTime(added.date.year, added.date.month, added.date.day - 1));
    expect(rs.relinked, [('ins', 'new')]); // log price change moves the renewal link
  });

  testWidgets('log fuel', (t) => _shoot(t, 'logfuel-light', const LogEntryScreen(vehicleId: 'c1')));
  testWidgets('a long car name fits the car dropdown', (t) => _shoot(t, 'loglongname-light',
      const LogEntryScreen(vehicleId: 'long'),
      cars: [Vehicle(id: 'long', make: 'Mercedes-Benz', model: 'GLE 450 4MATIC AMG Line Premium Plus Night Edition', year: 2023, mileage: 1200)]));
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

  Future<_Entries> editAndSave(WidgetTester t, LogEntry e, Future<void> Function(WidgetTester) change) async {
    final log = _Entries(_entries);
    // Opened after cars have loaded, as it is in the app.
    await _shoot(t, 'logedit-light', _Later(LogEntryScreen(entry: e)), logRepo: log, act: (t) async {
      await change(t);
      await t.ensureVisible(find.text('Save'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save'));
    });
    return log;
  }

  testWidgets('editing a fill-up saves the new quantity', (t) async {
    final log = await editAndSave(t, _entries.first,
        (t) => t.enterText(find.widgetWithText(TextFormField, 'Litres'), '28.2'));
    expect(log.updated.single.quantity, 28.2);
  });

  testWidgets('editing an entry with no odometer keeps it empty', (t) async {
    final e = _entries.first.copyWith(id: 'f0');
    final noOdo = LogEntry(id: e.id, vehicleId: e.vehicleId, kind: e.kind, date: e.date, amount: e.amount,
        quantity: e.quantity, fullTank: e.fullTank);
    final log = await editAndSave(t, noOdo, (t) => t.enterText(find.widgetWithText(TextFormField, 'Total'), '60'));
    expect(log.updated.single.odometer, isNull);
  });

  testWidgets('a one-off entry cannot be dated in the future', (t) async {
    await _shoot(t, 'logdate-light', const LogEntryScreen(vehicleId: 'c1'), act: (t) async {
      await t.tap(find.byIcon(Icons.calendar_today_outlined).first);
      await t.pumpAndSettle();
    });
    final picker = t.widget<DatePickerDialog>(find.byType(DatePickerDialog));
    expect(picker.lastDate.isAfter(DateTime.now()), isFalse);
  });

  testWidgets('a service cost typed as 1,250 saves 1250 and closes cleanly', (t) async {
    _costsSet.clear();
    await _shoot(t, 'logcost-light', const LogScreen(), act: (t) async {
      await t.tap(find.text('Add cost').first);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).last, '1,250');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
    });
    expect(_costsSet, [1250]);
    expect(find.byType(AlertDialog), findsNothing);
  });
}

class _Auth extends AuthProvider {
  _Auth() : super.forTest();
  @override
  String? get email => 'sam@example.com';
}

/// Shows [child] one frame late, once the providers' streams have delivered.
class _Later extends StatefulWidget {
  final Widget child;
  const _Later(this.child);
  @override
  State<_Later> createState() => _LaterState();
}

class _LaterState extends State<_Later> {
  bool _show = false;
  @override
  void initState() {
    super.initState();
    context.read<VehicleProvider>(); // providers are lazy: start the car stream now
    Future.delayed(Duration.zero, () => setState(() => _show = true));
  }

  @override
  Widget build(BuildContext context) => _show ? widget.child : const Scaffold();
}
