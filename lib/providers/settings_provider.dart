import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum UserRole { user, admin }

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  UserRole _role = UserRole.user;
  String _language = 'Indonesia';
  SharedPreferences? _prefs;

  ThemeMode get themeMode => _themeMode;
  UserRole get role => _role;
  String get language => _language;
  bool get isAdmin => _role == UserRole.admin;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final mode = _prefs!.getString('theme_mode');
    if (mode == 'light') _themeMode = ThemeMode.light;
    if (mode == 'dark') _themeMode = ThemeMode.dark;
    if (mode == 'system') _themeMode = ThemeMode.system;
    final r = _prefs!.getString('role');
    if (r == 'admin') _role = UserRole.admin;
    if (r == 'user') _role = UserRole.user;
    _language = _prefs!.getString('language') ?? 'Indonesia';
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode m) async {
    _themeMode = m;
    await _prefs?.setString('theme_mode', m.name);
    notifyListeners();
  }

  Future<void> setRole(UserRole r) async {
    _role = r;
    await _prefs?.setString('role', r.name);
    notifyListeners();
  }

  Future<void> setLanguage(String l) async {
    _language = l;
    await _prefs?.setString('language', l);
    notifyListeners();
  }
}
