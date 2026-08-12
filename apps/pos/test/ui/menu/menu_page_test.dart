import 'dart:async';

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

/// In-memory preferences fake so widget tests never touch platform plugins.
class FakePosThemePreferences implements ThemePreferences {
  FakePosThemePreferences({this.initial = AppThemeMode.system});

  AppThemeMode initial;
  int saveCount = 0;

  @override
  Future<AppThemeMode> load() async => initial;

  @override
  Future<void> save(AppThemeMode mode) async {
    saveCount++;
    initial = mode;
  }
}

/// ThemeCubit wired with an in-memory store, at the given mode.
PosThemeCubit themeCubit([AppThemeMode mode = AppThemeMode.system]) {
  return PosThemeCubit(FakePosThemePreferences(), mode);
}

/// Themed MaterialApp so the POS theme extensions are present in tests.
Widget themedApp(Widget child) {
  return MaterialApp(
    theme: PosTheme.light(),
    darkTheme: PosTheme.dark(),
    home: child,
  );
}

/// Fake repository emitting a fixed menu, used to drive the widget tree.
class FakeMenuRepository implements MenuRepository {
  FakeMenuRepository(this._menu);

  final List<MenuItem> _menu;

  @override
  Stream<List<MenuItem>> watchMenu() => Stream.value(_menu);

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

class ControlledMenuRepository extends FakeMenuRepository {
  ControlledMenuRepository() : super(const []);

  final _controller = StreamController<List<MenuItem>>.broadcast();

  @override
  Stream<List<MenuItem>> watchMenu() => _controller.stream;

  void emitMenu(List<MenuItem> items) => _controller.add(items);

  Future<void> dispose() => _controller.close();
}

const _available = MenuItem(
  id: 'burger',
  name: 'Classic Burger',
  priceCents: 1299,
  category: 'Burgers',
  isAvailable: true,
);

const _soldOut = MenuItem(
  id: 'shake',
  name: 'Shake',
  priceCents: 699,
  category: 'Drinks',
  isAvailable: false,
);

Widget buildApp(List<MenuItem> menu) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<PosThemeCubit>(create: (_) => themeCubit()),
      BlocProvider<MenuCubit>(
        create: (_) => MenuCubit(FakeMenuRepository(menu)),
      ),
      BlocProvider<CartCubit>(create: (_) => CartCubit()),
    ],
    child: themedApp(const MenuPage()),
  );
}

/// Uses a wide test surface so the cart panel is rendered inline (the wide
/// layout activates at 900 px and above).
void useWideSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('menu update reaches cart reconciliation', (tester) async {
    useWideSurface(tester);
    final repository = ControlledMenuRepository();
    final cartCubit = CartCubit();
    addTearDown(repository.dispose);
    addTearDown(cartCubit.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PosThemeCubit>(create: (_) => themeCubit()),
          BlocProvider<MenuCubit>(create: (_) => MenuCubit(repository)),
          BlocProvider<CartCubit>.value(value: cartCubit),
        ],
        child: themedApp(const MenuPage()),
      ),
    );

    repository.emitMenu(const [_available]);
    await tester.pumpAndSettle();

    // Add the burger to the cart.
    await tester.tap(find.text('Add'));
    await tester.pump();

    repository.emitMenu(const [
      MenuItem(
        id: 'burger',
        name: 'Classic Burger',
        priceCents: 1499,
        category: 'Burgers',
        isAvailable: false,
      ),
    ]);
    await tester.pump();

    expect(cartCubit.state.lines.single.itemSnapshot.priceCents, 1499);
    expect(cartCubit.state.hasInvalidLines, isTrue);
    expect(
      find.text(
        'Some items are unavailable. '
        'Remove them before completing the order.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('narrow cart sheet retains access to cart state', (tester) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildApp(const [_available]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cart (0)'));
    await tester.pumpAndSettle();

    expect(find.text('Current Order'), findsOneWidget);
    expect(find.text(r'$0.00'), findsOneWidget);
  });

  testWidgets('sold-out controls cannot add or increment', (tester) async {
    useWideSurface(tester);
    await tester.pumpWidget(buildApp(const [_available, _soldOut]));
    await tester.pumpAndSettle();

    // The sold-out item shows an Unavailable control, not Add.
    expect(find.text('Unavailable'), findsOneWidget);
    expect(find.text('Sold out'), findsWidgets);

    // Tapping Add only adds the available item.
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(find.text('Current Order'), findsOneWidget);

    // The cart line for the available item shows a quantity stepper.
    expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
  });

  testWidgets('invalid cart disables completion and shows warning', (
    tester,
  ) async {
    useWideSurface(tester);
    final cartCubit = CartCubit();
    // Add the available item, then simulate a menu snapshot where it is sold
    // out: the cart line becomes invalid.
    const soldOutMenu = [
      MenuItem(
        id: 'burger',
        name: 'Classic Burger',
        priceCents: 1299,
        category: 'Burgers',
        isAvailable: false,
      ),
    ];
    cartCubit
      ..addItem(_available)
      ..reconcile(soldOutMenu);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PosThemeCubit>(create: (_) => themeCubit()),
          BlocProvider<MenuCubit>(
            create: (_) => MenuCubit(
              FakeMenuRepository(const [
                MenuItem(
                  id: 'burger',
                  name: 'Classic Burger',
                  priceCents: 1299,
                  category: 'Burgers',
                  isAvailable: false,
                ),
              ]),
            ),
          ),
          BlocProvider<CartCubit>.value(value: cartCubit),
        ],
        child: themedApp(const MenuPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Some items are unavailable. '
        'Remove them before completing the order.',
      ),
      findsOneWidget,
    );
    final completeButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Complete Order'),
    );
    expect(completeButton.onPressed, isNull);
  });

  testWidgets('empty cart displays 0.00 and disables completion', (
    tester,
  ) async {
    useWideSurface(tester);
    await tester.pumpWidget(buildApp(const [_available]));
    await tester.pumpAndSettle();

    expect(find.text(r'$0.00'), findsOneWidget);
    expect(find.text('No items yet'), findsOneWidget);
    expect(
      find.text('Select a menu item to start an order.'),
      findsOneWidget,
    );
    final completeButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Complete Order'),
    );
    expect(completeButton.onPressed, isNull);
  });
}
