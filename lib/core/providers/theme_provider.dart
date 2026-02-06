import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 1. State class for Theme
class ThemeState extends StateNotifier<ThemeMode> {
  ThemeState() : super(ThemeMode.light) {
    _loadTheme();
  }

  static const String _themeKey = 'theme_mode';

  // Load saved theme
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_themeKey) ?? false;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  // Toggle and save theme
  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = state == ThemeMode.light; 
    
    state = isDark ? ThemeMode.dark : ThemeMode.light;
    await prefs.setBool(_themeKey, isDark);
  }
}

// 2. Provider definition
final themeProvider = StateNotifierProvider<ThemeState, ThemeMode>((ref) {
  return ThemeState();
});
