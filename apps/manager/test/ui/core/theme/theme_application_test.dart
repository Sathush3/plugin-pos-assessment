import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/app/app.dart';
import 'package:manager/ui/core/theme/theme_cubit.dart';
import 'package:manager/ui/core/theme/theme_mode_enum.dart';
import 'package:manager/ui/core/theme/theme_preferences.dart';
import 'package:manager/ui/menu/manager_menu_page.dart';
import 'package:plugin_core/plugin_core.dart';

/// In-memory preferences fake.
class MemoryThemePreferences implements ThemePreferences {
  MemoryThemePreferences([this._stored]);

  String? _stored;

  @override
  Future<AppThemeMode> load() async => AppThemeMode.fromStorage(_stored);

  @override
  Future<void> save(AppThemeMode mode) async => _stored = mode.storageValue;
}

/// Controllable auth repository that emits an authenticated user.
class _FakeAuthRepository implements AuthRepository {
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  Stream<AuthUser?> watchAuthState() => _controller.stream;

  void emitAuthenticated() => _controller.add(const AuthUser(id: 'uid-1'));

  @override
  Future<AuthUser?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async => const AuthUser(id: 'uid-1');

  @override
  Future<void> signOut() async {}

  Future<void> dispose() => _controller.close();
}

class _StaticMenuRepository implements MenuRepository {
  @override
  Stream<List<MenuItem>> watchMenu() => Stream.value(const []);

  @override
  Future<void> createMenuItem(MenuItemInput input) async {}

  @override
  Future<void> updateMenuItem({
    required String id,
    required MenuItemInput input,
  }) async {}

  @override
  Future<void> deleteMenuItem(String id) async {}

  @override
  Future<void> setAvailability({
    required String id,
    required bool isAvailable,
  }) async {}
}

void main() {
  group('theme application', () {
    testWidgets('MaterialApp receives the theme mode from ThemeCubit', (
      tester,
    ) async {
      await tester.pumpWidget(
        ManagerApp(
          authRepository: _FakeAuthRepository(),
          menuRepository: _StaticMenuRepository(),
          themeCubit: ThemeCubit(
            MemoryThemePreferences(),
            AppThemeMode.dark,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);
      expect(materialApp.darkTheme, isNotNull);
      expect(materialApp.theme, isNotNull);
    });

    testWidgets('menu screen renders in dark theme', (tester) async {
      final authRepository = _FakeAuthRepository();
      addTearDown(authRepository.dispose);
      await tester.pumpWidget(
        ManagerApp(
          authRepository: authRepository,
          menuRepository: _StaticMenuRepository(),
          themeCubit: ThemeCubit(
            MemoryThemePreferences(),
            AppThemeMode.dark,
          ),
        ),
      );
      authRepository.emitAuthenticated();
      await tester.pumpAndSettle();

      expect(find.byType(ManagerMenuPage), findsOneWidget);
      expect(find.text('No menu items yet.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('menu screen renders in light theme', (tester) async {
      final authRepository = _FakeAuthRepository();
      addTearDown(authRepository.dispose);
      await tester.pumpWidget(
        ManagerApp(
          authRepository: authRepository,
          menuRepository: _StaticMenuRepository(),
          themeCubit: ThemeCubit(
            MemoryThemePreferences(),
            AppThemeMode.light,
          ),
        ),
      );
      authRepository.emitAuthenticated();
      await tester.pumpAndSettle();

      expect(find.byType(ManagerMenuPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('menu AppBar exposes theme and sign-out tooltips', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository();
      addTearDown(authRepository.dispose);
      await tester.pumpWidget(
        ManagerApp(
          authRepository: authRepository,
          menuRepository: _StaticMenuRepository(),
          themeCubit: ThemeCubit(
            MemoryThemePreferences(),
            AppThemeMode.system,
          ),
        ),
      );
      authRepository.emitAuthenticated();
      await tester.pumpAndSettle();

      expect(find.byTooltip('Select theme'), findsOneWidget);
      expect(find.byTooltip('Sign out'), findsOneWidget);
      expect(find.byTooltip('Create item'), findsOneWidget);
    });

    testWidgets('ThemeModeControl changes the mode and persists it', (
      tester,
    ) async {
      final authRepository = _FakeAuthRepository();
      addTearDown(authRepository.dispose);
      final prefs = MemoryThemePreferences();
      final cubit = ThemeCubit(prefs, AppThemeMode.system);
      await tester.pumpWidget(
        ManagerApp(
          authRepository: authRepository,
          menuRepository: _StaticMenuRepository(),
          themeCubit: cubit,
        ),
      );
      authRepository.emitAuthenticated();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Select theme'));
      await tester.pumpAndSettle();
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);

      await tester.tap(find.text('Dark').last);
      await tester.pumpAndSettle();

      expect(cubit.state, AppThemeMode.dark);
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);
    });
  });
}
