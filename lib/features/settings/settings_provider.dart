import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ggt_assignment/core/format.dart';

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

  ThemeMode get themeMode => _enum(ThemeMode.values, 'theme', ThemeMode.system);
  Units get units => _enum(Units.values, 'units', Units.km);
  String get datePattern {
    final p = _p.getString('datePattern');
    return datePatterns.contains(p) ? p! : datePatterns.first;
  }

  bool get remindersOn => _p.getBool('remindersOn') ?? true;
  int get leadDays => _p.getInt('leadDays') ?? 7;
  int get reminderHour => _p.getInt('reminderHour') ?? 9;

  Future<void> setThemeMode(ThemeMode v) => _set(() => _p.setString('theme', v.name));
  Future<void> setUnits(Units v) => _set(() => _p.setString('units', v.name));
  Future<void> setDatePattern(String v) => _set(() => _p.setString('datePattern', v));
  Future<void> setRemindersOn(bool v) => _set(() => _p.setBool('remindersOn', v));
  Future<void> setLeadDays(int v) => _set(() => _p.setInt('leadDays', v));
  Future<void> setReminderHour(int v) => _set(() => _p.setInt('reminderHour', v));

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
  }

  T _enum<T extends Enum>(List<T> values, String key, T fallback) {
    final name = _p.getString(key);
    return values.where((v) => v.name == name).firstOrNull ?? fallback;
  }
}
