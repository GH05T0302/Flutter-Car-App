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
}
