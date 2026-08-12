import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pos/ui/core/theme/theme_mode_enum.dart';
import 'package:pos/ui/core/theme/theme_preferences.dart';

/// Owns the app's [AppThemeMode] selection and its persistence.
///
/// The initial mode is passed in (resolved before `runApp` to avoid a
/// theme flash); [setMode] persists best-effort without blocking.
class PosThemeCubit extends Cubit<AppThemeMode> {
  PosThemeCubit(this._preferences, AppThemeMode initial) : super(initial);

  final ThemePreferences _preferences;
  bool _disposed = false;

  /// Changes the theme mode and persists it. Persistence is fire-and-forget
  /// and never blocks interaction; failures are handled inside the preference
  /// store.
  void setMode(AppThemeMode mode) {
    if (_disposed || mode == state) {
      return;
    }
    emit(mode);
    unawaited(_preferences.save(mode));
  }

  /// Creates a cubit from the persisted value (falling back to system).
  static Future<PosThemeCubit> create(ThemePreferences preferences) async {
    return PosThemeCubit(preferences, await preferences.load());
  }

  @override
  Future<void> close() async {
    _disposed = true;
    await super.close();
  }
}
