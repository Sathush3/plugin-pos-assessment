import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manager/ui/core/theme/theme_mode_enum.dart';
import 'package:manager/ui/core/theme/theme_preferences.dart';

/// Owns the Manager app's [AppThemeMode] selection and its persistence.
///
/// The initial mode is passed in (resolved before `runApp` to avoid a
/// theme flash); [setMode] persists best-effort without blocking.
class ThemeCubit extends Cubit<AppThemeMode> {
  ThemeCubit(this._preferences, AppThemeMode initial) : super(initial);

  final ThemePreferences _preferences;
  bool _disposed = false;

  /// Changes the theme mode and persists it. Persistence is fire-and-forget
  /// and never blocks interaction; failures are handled inside
  /// [ThemePreferences.save].
  void setMode(AppThemeMode mode) {
    if (_disposed || mode == state) {
      return;
    }
    emit(mode);
    unawaited(_preferences.save(mode));
  }

  /// Creates a cubit from the persisted value (falling back to system).
  static Future<ThemeCubit> create(ThemePreferences preferences) async {
    return ThemeCubit(preferences, await preferences.load());
  }

  @override
  Future<void> close() async {
    _disposed = true;
    await super.close();
  }
}
