import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/storage/storage_service.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref.watch(storageServiceProvider));
});

class SettingsState {
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final bool biometricLockEnabled;
  final String language;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.notificationsEnabled = true,
    this.biometricLockEnabled = false,
    this.language = 'English',
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    bool? biometricLockEnabled,
    String? language,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      language: language ?? this.language,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final StorageService _storage;
  
  static const _themeKey = 'settings_theme';
  static const _notificationsKey = 'settings_notifications';
  static const _biometricKey = 'settings_biometric';
  static const _languageKey = 'settings_language';

  SettingsNotifier(this._storage) : super(const SettingsState()) {
    _loadSettings();
  }

  void _loadSettings() {
    final themeIndex = _storage.getString(_themeKey);
    final notifications = _storage.getBool(_notificationsKey, defaultValue: true);
    final biometric = _storage.getBool(_biometricKey, defaultValue: false);
    final language = _storage.getString(_languageKey) ?? 'English';

    ThemeMode themeMode = ThemeMode.system;
    if (themeIndex != null) {
      themeMode = ThemeMode.values.byName(themeIndex);
    }

    state = SettingsState(
      themeMode: themeMode,
      notificationsEnabled: notifications,
      biometricLockEnabled: biometric,
      language: language,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _storage.setString(_themeKey, mode.name);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _storage.setBool(_notificationsKey, enabled);
  }

  Future<void> setBiometricLockEnabled(bool enabled) async {
    state = state.copyWith(biometricLockEnabled: enabled);
    await _storage.setBool(_biometricKey, enabled);
  }

  Future<void> setLanguage(String language) async {
    state = state.copyWith(language: language);
    await _storage.setString(_languageKey, language);
  }

  Future<void> clearCache() async {
    // Simulated clear cache
    await Future.delayed(const Duration(seconds: 1));
  }
}
