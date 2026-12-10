import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/features/settings/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    Fmt.units = Units.km;
    Fmt.currency = '£';
    Fmt.volume = Volume.litres;
  });

  test('unset currency and volume follow the phone region (tests run as en_US)', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await SettingsProvider.load();
    expect((s.currency, s.volume), (r'$', Volume.usGallons));
    expect(Fmt.currency, r'$');
  });

  test('chosen currency and volume are saved and applied', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await SettingsProvider.load();
    await s.setCurrency('€');
    await s.setVolume(Volume.litres);
    expect((Fmt.currency, Fmt.volume), ('€', Volume.litres));
    expect((await SharedPreferences.getInstance()).getString('volume'), 'litres');
  });

  test('a car keeps the same paint until one is chosen', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await SettingsProvider.load();
    final first = s.paintOf('car-1', 6);
    expect(s.paintOf('car-1', 6), first);
    expect(first, inInclusiveRange(0, 5));
    await s.setPaint('car-1', (first + 1) % 6);
    expect(s.paintOf('car-1', 6), (first + 1) % 6);
  });

  test("the odometer day is fixed the first time it's read", () async {
    SharedPreferences.setMockInitialValues({});
    final s = await SettingsProvider.load();
    expect(s.odometerDay, DateTime.now().day);
    expect((await SharedPreferences.getInstance()).getInt('odometerDay'), DateTime.now().day);
    SharedPreferences.setMockInitialValues({'odometerDay': 3});
    expect((await SettingsProvider.load()).odometerDay, 3);
  });

  test('markReading stores when a car was last read, and the odometer check is on by default', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await SettingsProvider.load();
    expect(s.odometerCheck, isTrue);
    expect(s.lastReading('c1'), isNull);
    final before = DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch); // stored to the ms
    await s.markReading('c1');
    expect(s.lastReading('c1')!.isBefore(before), isFalse);
  });
}
