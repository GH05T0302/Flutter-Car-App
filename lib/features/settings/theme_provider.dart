import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  // shortcut: not persisted, resets to system on restart; store it if users ask.
  ThemeMode themeMode = ThemeMode.system;

  void setMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }
}
