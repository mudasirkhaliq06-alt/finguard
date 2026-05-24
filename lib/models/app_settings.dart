import 'package:flutter/material.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.currency = 'USD',
    this.notificationsEnabled = true,
    this.languageCode = 'en',
  });

  final ThemeMode themeMode;
  final String currency;
  final bool notificationsEnabled;
  final String languageCode;

  Locale get locale => Locale(languageCode);

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? currency,
    bool? notificationsEnabled,
    String? languageCode,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      currency: currency ?? this.currency,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}
