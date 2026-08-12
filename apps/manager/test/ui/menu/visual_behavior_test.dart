import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/app/app.dart';
import 'package:manager/ui/core/theme/theme_cubit.dart';
import 'package:manager/ui/core/theme/theme_mode_enum.dart';
import 'package:manager/ui/core/theme/theme_preferences.dart';
import 'package:manager/ui/menu/manager_menu_page.dart';
import 'package:plugin_core/plugin_core.dart';

class _FakeThemePreferences implements ThemePreferences {
  @override
  Future<AppThemeMode> load() async => AppThemeMode.system;

  @override
  Future<void> save(AppThemeMode mode) async {}
}

class _ControllableAuth implements AuthRepository {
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

class _LongMenuRepository implements MenuRepository {
  _LongMenuRepository(this.items);

  final List<MenuItem> items;

  @override
  Stream<List<MenuItem>> watchMenu() => Stream.value(items);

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

const _longItem = MenuItem(
  id: 'long',
  name: 'Extra Long Double Cheeseburger With Everything On It And Fries',
  priceCents: 1299,
  category: 'Burgers And Extremely Long Category Names That Should Truncate',
  isAvailable: true,
);

Widget _app({
  required _ControllableAuth auth,
  required MenuRepository menu,
  AppThemeMode mode = AppThemeMode.system,
}) {
  return ManagerApp(
    authRepository: auth,
    menuRepository: menu,
    themeCubit: ThemeCubit(_FakeThemePreferences(), mode),
  );
}

void _useSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('manager visual behavior', () {
    testWidgets('menu list with a long name renders without overflow', (
      tester,
    ) async {
      _useSize(tester, const Size(390, 844));
      final auth = _ControllableAuth();
      addTearDown(auth.dispose);
      await tester.pumpWidget(
        _app(auth: auth, menu: _LongMenuRepository(const [_longItem])),
      );
      auth.emitAuthenticated();
      await tester.pumpAndSettle();

      expect(find.byType(ManagerMenuPage), findsOneWidget);
      expect(find.textContaining('Extra Long'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('menu list renders in dark theme with status text', (
      tester,
    ) async {
      _useSize(tester, const Size(390, 844));
      final auth = _ControllableAuth();
      addTearDown(auth.dispose);
      await tester.pumpWidget(
        _app(
          auth: auth,
          menu: _LongMenuRepository(const [_longItem]),
          mode: AppThemeMode.dark,
        ),
      );
      auth.emitAuthenticated();
      await tester.pumpAndSettle();

      // Availability is conveyed by text/icon, not color alone.
      expect(find.text('Available'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('small phone width renders the login screen without overflow', (
      tester,
    ) async {
      _useSize(tester, const Size(320, 568));
      final auth = _ControllableAuth();
      addTearDown(auth.dispose);
      await tester.pumpWidget(
        _app(auth: auth, menu: _LongMenuRepository(const [])),
      );
      // The auth stream stays silent (initializing), so use bounded pumps.
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byTooltip('Select theme'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
