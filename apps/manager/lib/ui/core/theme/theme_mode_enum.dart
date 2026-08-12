import 'package:flutter/material.dart';

/// The theme mode persisted for the Manager app, as an allowed string value.
///
/// `system` is the fallback for a missing or invalid stored value.
enum AppThemeMode {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemeMode(this.storageValue);

  /// The exact string stored in preferences under the `theme_mode` key.
  final String storageValue;

  /// Maps a raw stored string to a mode; invalid values safely default to
  /// [system].
  static AppThemeMode fromStorage(String? value) {
    return AppThemeMode.values.firstWhere(
      (mode) => mode.storageValue == value,
      orElse: () => AppThemeMode.system,
    );
  }

  ThemeMode get materialMode {
    return switch (this) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };
  }
}
