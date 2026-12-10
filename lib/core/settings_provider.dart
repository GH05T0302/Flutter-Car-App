import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/core/theme.dart';

/// The car's paint, chosen in its form or picked for it once.
Color paintFor(BuildContext context, String carId) =>
    paints[context.watch<SettingsProvider>().paintOf(carId, paints.length)].color;

/// App preferences, saved on this phone.
class SettingsProvider extends ChangeNotifier {
  final SharedPreferences _p;
  SettingsProvider(this._p) {
    _apply();
  }

  static Future<SettingsProvider> load() async =>
      SettingsProvider(await SharedPreferences.getInstance());

  static const datePatterns = ['d MMM yyyy', 'MMM d, yyyy', 'dd/MM/yyyy'];
  static const leadChoices = [1, 7, 14];

  /// One of themeNames in theme.dart.
  String get themeName => _p.getString('themeName') ?? 'Showroom';
  Future<void> setThemeName(String v) => _set(() => _p.setString('themeName', v));
  ThemeMode get themeMode => _enum(ThemeMode.values, 'theme', ThemeMode.system);
  /// Defaults for anything not chosen yet come from the phone's country.
  static ({String currency, Volume volume, Units units}) get _region =>
      regionDefaults(WidgetsBinding.instance.platformDispatcher.locale.countryCode);

  Units get units => _enum(Units.values, 'units', _region.units);
  String get currency => _p.getString('currency') ?? _region.currency;
  Volume get volume => _enum(Volume.values, 'volume', _region.volume);
  String get datePattern {
    final p = _p.getString('datePattern');
    return datePatterns.contains(p) ? p! : datePatterns.first;
  }

  bool get remindersOn => _p.getBool('remindersOn') ?? true;
  int get leadDays => _p.getInt('leadDays') ?? 7;
  int get reminderHour => _p.getInt('reminderHour') ?? 9;
  bool get odometerCheck => _p.getBool('odometerCheck') ?? true;
  /// The day of the month for the odometer check: the day it was first asked for, then fixed.
  int get odometerDay {
    final d = _p.getInt('odometerDay');
    if (d != null) return d;
    final today = DateTime.now().day;
    _p.setInt('odometerDay', today);
    return today;
  }

  /// When this phone last saw a reading for [carId] (Log entry, car form or check-in).
  DateTime? lastReading(String carId) {
    final ms = _p.getInt('reading.$carId');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> markReading(String carId) =>
      _set(() => _p.setInt('reading.$carId', DateTime.now().millisecondsSinceEpoch));

  /// Which of the paints (theme.dart) this car wears: the owner's choice, else a stable pick from its id.
  int paintOf(String carId, int count) =>
      _p.getInt('paint.$carId') ?? carId.codeUnits.fold<int>(0, (a, b) => a + b) % count;
  Future<void> setPaint(String carId, int i) => _set(() => _p.setInt('paint.$carId', i));

  Future<void> setThemeMode(ThemeMode v) => _set(() => _p.setString('theme', v.name));
  Future<void> setUnits(Units v) => _set(() => _p.setString('units', v.name));
  /// The car the last log entry was for, so the next one starts there.
  String? get lastLogCar => _p.getString('lastLogCar');
  Future<void> setLastLogCar(String id) => _p.setString('lastLogCar', id);

  Future<void> setCurrency(String v) => _set(() => _p.setString('currency', v));
  Future<void> setVolume(Volume v) => _set(() => _p.setString('volume', v.name));
  Future<void> setDatePattern(String v) => _set(() => _p.setString('datePattern', v));
  Future<void> setRemindersOn(bool v) => _set(() => _p.setBool('remindersOn', v));
  Future<void> setLeadDays(int v) => _set(() => _p.setInt('leadDays', v));
  Future<void> setReminderHour(int v) => _set(() => _p.setInt('reminderHour', v));
  Future<void> setOdometerCheck(bool v) => _set(() => _p.setBool('odometerCheck', v));

  Future<void> _set(Future<bool> Function() write) async {
    await write();
    _apply();
    notifyListeners();
  }

  void _apply() {
    Fmt.units = units;
    Fmt.datePattern = datePattern;
    Fmt.reminders = remindersOn;
    Fmt.leadDays = leadDays;
    Fmt.currency = currency;
    Fmt.volume = volume;
  }

  T _enum<T extends Enum>(List<T> values, String key, T fallback) {
    final name = _p.getString(key);
    return values.where((v) => v.name == name).firstOrNull ?? fallback;
  }
}
