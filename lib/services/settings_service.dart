import 'package:flutter/material.dart';
import 'package:finguard/models/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _themeKey = 'theme_mode';
  static const _currencyKey = 'currency';
  static const _notificationsKey = 'notifications';
  static const _languageKey = 'language';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_themeKey) ?? ThemeMode.system.index;

    return AppSettings(
      themeMode: ThemeMode.values[themeIndex],
      currency: prefs.getString(_currencyKey) ?? 'USD',
      notificationsEnabled: prefs.getBool(_notificationsKey) ?? true,
      languageCode: prefs.getString(_languageKey) ?? 'en',
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, settings.themeMode.index);
    await prefs.setString(_currencyKey, settings.currency);
    await prefs.setBool(_notificationsKey, settings.notificationsEnabled);
    await prefs.setString(_languageKey, settings.languageCode);
  }
}
