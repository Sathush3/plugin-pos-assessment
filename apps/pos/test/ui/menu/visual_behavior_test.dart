import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_core/plugin_core.dart';
import 'package:pos/ui/cart/cart_cubit.dart';
import 'package:pos/ui/core/theme/app_theme.dart';
import 'package:pos/ui/core/theme/theme_cubit.dart';
import 'package:pos/ui/core/theme/theme_mode_enum.dart';
import 'package:pos/ui/core/theme/theme_preferences.dart';
import 'package:pos/ui/menu/menu_cubit.dart';
import 'package:pos/ui/menu/menu_page.dart';
import 'package:pos/ui/menu/widgets/cart_panel.dart';
import 'package:pos/ui/menu/widgets/menu_item_card.dart';

class _FakeThemePreferences implements ThemePreferences {
  @override
  Future<AppThemeMode> load() async => AppThemeMode.system;

  @override
  Future<void> save(AppThemeMode mode) async {}
}

class _StaticMenuRepository implements MenuRepository {
  _StaticMenuRepository(this.menu);

  final List<MenuItem> menu;

  @override
  Stream<List<MenuItem>> watchMenu() => Stream.value(menu);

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

const _longName = MenuItem(
  id: 'long',
  name: 'Extra Long Double Cheeseburger With Everything On It And Fries',
  priceCents: 1299,
  category: 'Burgers And Extremely Long Category Names That Should Truncate',
  isAvailable: true,
);

const _soldOutItem = MenuItem(
  id: 'sold',
  name: 'Shake',
  priceCents: 699,
  category: 'Drinks',
  isAvailable: false,
);

const _soldOutLong = MenuItem(
  id: 'long',
  name: 'Extra Long Double Cheeseburger With Everything On It And Fries',
  priceCents: 1299,
  category: 'Burgers And Extremely Long Category Names That Should Truncate',
  isAvailable: false,
);

final _itemWithImage = MenuItem(
  id: 'image',
  name: 'Burger',
  priceCents: 899,
  category: 'Burgers',
  isAvailable: true,
  imageBytes: base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8A'
    'AQUBAScY42YAAAAASUVORK5CYII=',
  ),
);

final _itemWithMalformedImage = MenuItem(
  id: 'broken-image',
  name: 'Burger',
  priceCents: 899,
  category: 'Burgers',
  isAvailable: true,
  imageBytes: Uint8List.fromList([0, 1, 2]),
);

Widget _app(List<MenuItem> menu) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<PosThemeCubit>(
        create: (_) =>
            PosThemeCubit(_FakeThemePreferences(), AppThemeMode.system),
      ),
      BlocProvider<MenuCubit>(
        create: (_) => MenuCubit(_StaticMenuRepository(menu)),
      ),
      BlocProvider<CartCubit>(create: (_) => CartCubit()),
    ],
    child: MaterialApp(
      theme: PosTheme.light(),
      darkTheme: PosTheme.dark(),
      home: const MenuPage(),
    ),
  );
}

void _useSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('visual behavior', () {
    testWidgets('long item and category text produces no overflow', (
      tester,
    ) async {
      _useSize(tester, const Size(1200, 800));
      await tester.pumpWidget(_app([_longName]));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(MenuItemCard), findsOneWidget);
      expect(find.textContaining('Extra Long'), findsOneWidget);
    });

    testWidgets('available and sold-out states include text plus icon', (
      tester,
    ) async {
      _useSize(tester, const Size(1200, 800));
      await tester.pumpWidget(_app([_longName, _soldOutItem]));
      await tester.pumpAndSettle();

      // Text labels are always present (never color-only).
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('Sold out'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      // The sold-out card's add control is disabled.
      final unavailable = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Unavailable'),
      );
      expect(unavailable.onPressed, isNull);
    });

    testWidgets('missing image renders a placeholder', (tester) async {
      _useSize(tester, const Size(1200, 800));
      await tester.pumpWidget(_app([_longName]));
      await tester.pumpAndSettle();

      // The no-image item shows the restaurant placeholder icon.
      expect(find.byIcon(Icons.restaurant_menu), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Firestore image bytes render with a memory image', (
      tester,
    ) async {
      _useSize(tester, const Size(1200, 800));
      await tester.pumpWidget(_app([_itemWithImage]));
      await tester.pump();

      final image = tester.widget<Image>(
        find.byKey(const Key('pos-menu-image')),
      );
      expect(image.image, isA<MemoryImage>());
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('malformed image bytes render the error placeholder', (
      tester,
    ) async {
      _useSize(tester, const Size(1200, 800));
      await tester.pumpWidget(_app([_itemWithMalformedImage]));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('invalid cart keeps readable warning and disabled complete', (
      tester,
    ) async {
      _useSize(tester, const Size(1200, 800));
      final cartCubit = CartCubit()
        ..addItem(_longName)
        ..reconcile(const [_soldOutLong]);
      addTearDown(cartCubit.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<PosThemeCubit>(
              create: (_) => PosThemeCubit(
                _FakeThemePreferences(),
                AppThemeMode.system,
              ),
            ),
            BlocProvider<MenuCubit>(
              create: (_) => MenuCubit(_StaticMenuRepository(const [])),
            ),
            BlocProvider<CartCubit>.value(value: cartCubit),
          ],
          child: MaterialApp(
            theme: PosTheme.light(),
            darkTheme: PosTheme.dark(),
            home: const MenuPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Some items are unavailable'),
        findsOneWidget,
      );
      final completeButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Complete Order'),
      );
      expect(completeButton.onPressed, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('narrow POS cart sheet works with cart badge', (tester) async {
      _useSize(tester, const Size(600, 800));
      await tester.pumpWidget(_app([_longName]));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cart (0)'));
      await tester.pumpAndSettle();
      expect(find.byType(CartPanel), findsOneWidget);
      expect(find.text('Current Order'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('cart line shows explicit deleted badge with text', (
      tester,
    ) async {
      _useSize(tester, const Size(1200, 800));
      final cartCubit = CartCubit()
        ..addItem(_longName)
        ..reconcile(const []);
      addTearDown(cartCubit.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<PosThemeCubit>(
              create: (_) => PosThemeCubit(
                _FakeThemePreferences(),
                AppThemeMode.system,
              ),
            ),
            BlocProvider<MenuCubit>(
              create: (_) => MenuCubit(_StaticMenuRepository(const [])),
            ),
            BlocProvider<CartCubit>.value(value: cartCubit),
          ],
          child: MaterialApp(
            theme: PosTheme.light(),
            darkTheme: PosTheme.dark(),
            home: const MenuPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Deleted'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
