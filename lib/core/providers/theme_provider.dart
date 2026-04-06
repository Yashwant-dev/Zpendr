import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _boxName = 'settings';
  static const String _themeKey = 'isDarkMode';

  late bool _isDarkMode;

  ThemeProvider() {
    final box = Hive.box(_boxName);
    _isDarkMode = box.get(_themeKey, defaultValue: false);
  }

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    Hive.box(_boxName).put(_themeKey, _isDarkMode);
    notifyListeners();
  }
}
