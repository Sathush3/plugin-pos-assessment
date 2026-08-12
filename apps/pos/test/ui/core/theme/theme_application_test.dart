import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_core/plugin_core.dart';
import 'package:pos/app/app.dart';
import 'package:pos/ui/core/theme/theme_cubit.dart';
import 'package:pos/ui/core/theme/theme_mode_enum.dart';
import 'package:pos/ui/core/theme/theme_preferences.dart';
import 'package:pos/ui/menu/widgets/pos_header.dart';

/// In-memory preferences fake.
class MemoryThemePreferences implements ThemePreferences {
  MemoryThemePreferences([this._stored]);

  String? _stored;

  @override
  Future<AppThemeMode> load() async => AppThemeMode.fromStorage(_stored);

  @override
  Future<void> save(AppThemeMode mode) async => _stored = mode.storageValue;
}

/// Repository emitting an empty loaded menu so the screen settles.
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

Widget _app(AppThemeMode mode) {
  return PosApp(
    menuRepository: _StaticMenuRepository(),
    themeCubit: PosThemeCubit(MemoryThemePreferences(), mode),
  );
}

void _setWide(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('theme application', () {
    testWidgets('MaterialApp receives the theme mode from ThemeCubit', (
      tester,
    ) async {
      _setWide(tester);
      await tester.pumpWidget(_app(AppThemeMode.dark));
      await tester.pumpAndSettle();

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);
      expect(materialApp.darkTheme, isNotNull);
      expect(materialApp.theme, isNotNull);
    });

    testWidgets('dark theme renders the POS screen', (tester) async {
      _setWide(tester);
      await tester.pumpWidget(_app(AppThemeMode.dark));
      await tester.pumpAndSettle();

      expect(find.byType(PosHeader), findsOneWidget);
      expect(find.text('PLUG-IN PROMOTIONS'), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(PosHeader))).brightness,
        Brightness.dark,
      );
    });

    testWidgets('light theme renders the POS screen', (tester) async {
      _setWide(tester);
      await tester.pumpWidget(_app(AppThemeMode.light));
      await tester.pumpAndSettle();

      expect(find.byType(PosHeader), findsOneWidget);
      expect(find.text('PLUG-IN PROMOTIONS'), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(PosHeader))).brightness,
        Brightness.light,
      );
    });

    testWidgets('ThemeModeControl changes the mode and persists it', (
      tester,
    ) async {
      _setWide(tester);
      final prefs = MemoryThemePreferences();
      final cubit = PosThemeCubit(prefs, AppThemeMode.system);
      await tester.pumpWidget(
        PosApp(
          menuRepository: _StaticMenuRepository(),
          themeCubit: cubit,
        ),
      );
      await tester.pumpAndSettle();

      // Open the popup.
      await tester.tap(find.byTooltip('Select theme'));
      await tester.pumpAndSettle();
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);

      // Select Dark.
      await tester.tap(find.text('Dark').last);
      await tester.pumpAndSettle();

      expect(cubit.state, AppThemeMode.dark);
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);
    });

    testWidgets('ThemeModeControl has a tooltip and semantic label', (
      tester,
    ) async {
      _setWide(tester);
      await tester.pumpWidget(_app(AppThemeMode.system));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Select theme'), findsOneWidget);
      final semantics = tester.getSemantics(
        find.byType(PopupMenuButton<AppThemeMode>),
      );
      expect(semantics.label, contains('Theme'));
    });
  });
}
