import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../utils/app_theme.dart';

class ThemeProvider with ChangeNotifier {
  static const String _themeKey = 'selectedTheme';
  
  // Default to dark theme
  ThemeMode _themeMode = ThemeMode.dark;
  
  ThemeMode get themeMode => _themeMode;
  
  ThemeData get currentTheme {
    switch (_themeMode) {
      case ThemeMode.light:
        return AppTheme.lightTheme;
      case ThemeMode.dark:
      default:
        return AppTheme.darkTheme;
    }
  }
  
  ThemeProvider() {
    _loadTheme();
  }
  
  Future<void> _loadTheme() async {
    try {
      final settingsBox = Hive.box('settingsBox');
      final themeValue = settingsBox.get(_themeKey, defaultValue: 'dark');
      
      _themeMode = themeValue == 'light' ? ThemeMode.light : ThemeMode.dark;
      notifyListeners();
    } catch (e) {
      // If there's an error, default to dark theme
      _themeMode = ThemeMode.dark;
      notifyListeners();
    }
  }
  
  Future<void> toggleTheme() async {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    
    // Save to Hive
    final settingsBox = Hive.box('settingsBox');
    await settingsBox.put(_themeKey, _themeMode == ThemeMode.dark ? 'dark' : 'light');
    
    notifyListeners();
  }
  
  Future<void> setTheme(ThemeMode themeMode) async {
    _themeMode = themeMode;
    
    // Save to Hive
    final settingsBox = Hive.box('settingsBox');
    await settingsBox.put(_themeKey, themeMode == ThemeMode.dark ? 'dark' : 'light');
    
    notifyListeners();
  }
}
