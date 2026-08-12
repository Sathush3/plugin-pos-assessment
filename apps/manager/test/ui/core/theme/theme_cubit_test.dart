import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/ui/core/theme/app_theme.dart';
import 'package:manager/ui/core/theme/theme_cubit.dart';
import 'package:manager/ui/core/theme/theme_mode_enum.dart';
import 'package:manager/ui/core/theme/theme_preferences.dart';

/// In-memory [ThemePreferences] fake that can simulate missing, invalid, and
/// failing storage without platform plugins. Like the real store, [load] and
/// [save] swallow errors so they never break startup or interaction.
class MemoryThemePreferences implements ThemePreferences {
  MemoryThemePreferences([this._stored]);

  String? _stored;
  int saveCount = 0;
  Exception? loadError;
  Exception? saveError;

  @override
  Future<AppThemeMode> load() async {
    final error = loadError;
    if (error != null) {
      return AppThemeMode.system;
    }
    return AppThemeMode.fromStorage(_stored);
  }

  @override
  Future<void> save(AppThemeMode mode) async {
    final error = saveError;
    if (error != null) {
      return;
    }
    saveCount++;
    _stored = mode.storageValue;
  }
}

void main() {
  group('AppThemeMode', () {
    test('parses allowed storage values', () {
      expect(AppThemeMode.fromStorage('system'), AppThemeMode.system);
      expect(AppThemeMode.fromStorage('light'), AppThemeMode.light);
      expect(AppThemeMode.fromStorage('dark'), AppThemeMode.dark);
    });

    test('invalid and missing values fall back to system', () {
      expect(AppThemeMode.fromStorage('blurple'), AppThemeMode.system);
      expect(AppThemeMode.fromStorage(''), AppThemeMode.system);
      expect(AppThemeMode.fromStorage(null), AppThemeMode.system);
    });

    test('exposes the material mode for MaterialApp', () {
      expect(AppThemeMode.system.materialMode, ThemeMode.system);
      expect(AppThemeMode.light.materialMode, ThemeMode.light);
      expect(AppThemeMode.dark.materialMode, ThemeMode.dark);
    });
  });

  group('ThemePreferences', () {
    test('missing stored value restores system', () async {
      final prefs = MemoryThemePreferences();
      expect(await prefs.load(), AppThemeMode.system);
    });

    test('stored light restores light', () async {
      final prefs = MemoryThemePreferences('light');
      expect(await prefs.load(), AppThemeMode.light);
    });

    test('stored dark restores dark', () async {
      final prefs = MemoryThemePreferences('dark');
      expect(await prefs.load(), AppThemeMode.dark);
    });

    test('invalid stored value restores system', () async {
      final prefs = MemoryThemePreferences('banana');
      expect(await prefs.load(), AppThemeMode.system);
    });

    test('persists the exact allowed string', () async {
      final prefs = MemoryThemePreferences();
      await prefs.save(AppThemeMode.dark);
      expect(prefs.saveCount, 1);
      expect(await prefs.load(), AppThemeMode.dark);
    });

    test('a load failure falls back to system', () async {
      final prefs = MemoryThemePreferences()..loadError = Exception('boom');
      expect(await prefs.load(), AppThemeMode.system);
    });

    test('a save failure does not throw', () async {
      final prefs = MemoryThemePreferences()..saveError = Exception('boom');
      await prefs.save(AppThemeMode.light); // must not throw
      expect(prefs.saveCount, 0);
    });
  });

  group('ThemeCubit', () {
    test('starts at the given initial mode', () async {
      final cubit = ThemeCubit(MemoryThemePreferences(), AppThemeMode.dark);
      expect(cubit.state, AppThemeMode.dark);
      await cubit.close();
    });

    test('setMode changes the mode and persists it', () async {
      final prefs = MemoryThemePreferences();
      final cubit = ThemeCubit(prefs, AppThemeMode.system);

      // Explicit statements read better than cascades when asserting between
      // each call.
      // ignore: cascade_invocations
      cubit.setMode(AppThemeMode.light);
      expect(cubit.state, AppThemeMode.light);
      expect(prefs.saveCount, 1);

      cubit.setMode(AppThemeMode.dark);
      expect(cubit.state, AppThemeMode.dark);
      expect(prefs.saveCount, 2);
      await cubit.close();
    });

    test('setMode to the same mode does not persist again', () async {
      final prefs = MemoryThemePreferences();
      final cubit = ThemeCubit(prefs, AppThemeMode.system);

      // Asserting between calls is clearer than a cascade here.
      // ignore: cascade_invocations
      cubit.setMode(AppThemeMode.system);
      expect(prefs.saveCount, 0);
      await cubit.close();
    });

    test('recreating the cubit restores the persisted choice', () async {
      final prefs = MemoryThemePreferences();
      final first = ThemeCubit(prefs, AppThemeMode.system);
      // A cascade would obscure the intent here.
      // ignore: cascade_invocations
      first.setMode(AppThemeMode.dark);
      await Future<void>.delayed(Duration.zero);
      await first.close();

      // A fresh cubit created via `create` reads the persisted value.
      final second = await ThemeCubit.create(prefs);
      expect(second.state, AppThemeMode.dark);
      await second.close();
    });

    test('create resolves the initial mode from storage', () async {
      final cubit = await ThemeCubit.create(
        MemoryThemePreferences('light'),
      );
      expect(cubit.state, AppThemeMode.light);
      await cubit.close();
    });

    test('a preference failure during create falls back to system', () async {
      final prefs = MemoryThemePreferences('dark')
        ..loadError = Exception('boom');
      final cubit = await ThemeCubit.create(prefs);
      expect(cubit.state, AppThemeMode.system);
      await cubit.close();
    });
  });

  group('ManagerTheme', () {
    test('dark theme exposes the expected primary/surface colors', () {
      final theme = ManagerTheme.dark();
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, const Color(0xFF00BCD4));
      expect(theme.colorScheme.surfaceContainerLowest, const Color(0xFF0B0F14));
      expect(theme.colorScheme.surface, const Color(0xFF121820));
    });

    test('light theme exposes the expected primary/surface colors', () {
      final theme = ManagerTheme.light();
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, const Color(0xFF00BCD4));
      expect(theme.colorScheme.surface, const Color(0xFFF5F7FA));
      expect(theme.colorScheme.surfaceContainerLowest, const Color(0xFFFFFFFF));
    });
  });
}
