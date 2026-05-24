import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finguard/models/app_settings.dart';
import 'package:finguard/services/settings_service.dart';

final settingsServiceProvider = Provider<SettingsService>((ref) => SettingsService());

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() => ref.read(settingsServiceProvider).load();

  Future<void> update(AppSettings settings) async {
    state = AsyncData(settings);
    await ref.read(settingsServiceProvider).save(settings);
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

extension SettingsValue on AsyncValue<AppSettings> {
  ThemeMode get themeMode => valueOrNull?.themeMode ?? ThemeMode.system;
  Locale get locale => valueOrNull?.locale ?? const Locale('en');
}
