import 'package:manager/ui/core/theme/theme_mode_enum.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Storage contract for the app's theme mode.
abstract interface class ThemePreferences {
  /// Loads the saved mode, defaulting to system when no valid value exists.
  Future<AppThemeMode> load();

  /// Persists the given mode.
  Future<void> save(AppThemeMode mode);
}

/// [SharedPreferencesAsync] implementation of [ThemePreferences].
///
/// Stores the selection under the `theme_mode` key. Storage errors are treated
/// as non-fatal because the selected theme can still apply in memory.
class SharedPreferencesThemePreferences implements ThemePreferences {
  SharedPreferencesThemePreferences(this._prefs);

  static const _themeModeKey = 'theme_mode';

  final SharedPreferencesAsync _prefs;

  @override
  Future<AppThemeMode> load() async {
    try {
      final value = await _prefs.getString(_themeModeKey);
      return AppThemeMode.fromStorage(value);
    } on Exception {
      return AppThemeMode.system;
    }
  }

  @override
  Future<void> save(AppThemeMode mode) async {
    try {
      await _prefs.setString(_themeModeKey, mode.storageValue);
    } on Exception {
      // Persistence is best-effort; the in-memory choice still applies.
    }
  }
}
