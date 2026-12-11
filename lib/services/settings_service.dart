import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Пайдаланушы параметрлерін құрылғыда сақтау (shared_preferences).
/// Негізгі қаржылық деректер Firestore-да, ал мұнда тек баптаулар:
/// тақырып, соңғы енгізілген email және операциялар сүзгісі.
class SettingsService {
  /// Қосымшаның ағымдағы тақырыбы (MaterialApp осыны тыңдайды)
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier(ThemeMode.light);

  static const String _darkModeKey = 'dark_mode';
  static const String _lastEmailKey = 'last_email';
  static const String _typeFilterKey = 'type_filter';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<bool> loadDarkMode() async {
    try {
      return await _prefs.getBool(_darkModeKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveDarkMode(bool value) =>
      _prefs.setBool(_darkModeKey, value);

  Future<String?> loadLastEmail() async {
    try {
      return await _prefs.getString(_lastEmailKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastEmail(String email) =>
      _prefs.setString(_lastEmailKey, email.trim());

  /// 'all', 'income' немесе 'expense'
  Future<String> loadTypeFilter() async {
    try {
      return await _prefs.getString(_typeFilterKey) ?? 'all';
    } catch (_) {
      return 'all';
    }
  }

  Future<void> saveTypeFilter(String value) =>
      _prefs.setString(_typeFilterKey, value);
}
