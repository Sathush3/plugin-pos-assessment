import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_core/plugin_core.dart';
import 'package:pos/ui/cart/cart_cubit.dart';
import 'package:pos/ui/cart/cart_line.dart';
import 'package:pos/ui/cart/cart_state.dart';

MenuItem item({
  required String id,
  String name = 'Item',
  int priceCents = 1000,
  String category = 'Burgers',
  bool isAvailable = true,
}) {
  return MenuItem(
    id: id,
    name: name,
    priceCents: priceCents,
    category: category,
    isAvailable: isAvailable,
  );
}

void main() {
  const burger = MenuItem(
    id: 'burger',
    name: 'Classic Burger',
    priceCents: 1299,
    category: 'Burgers',
    isAvailable: true,
  );
  const fries = MenuItem(
    id: 'fries',
    name: 'Fries',
    priceCents: 499,
    category: 'Sides',
    isAvailable: true,
  );
  const soldOut = MenuItem(
    id: 'soldout',
    name: 'Shake',
    priceCents: 699,
    category: 'Drinks',
    isAvailable: false,
  );

  group('CartCubit', () {
    blocTest<CartCubit, CartState>(
      'starts with an empty cart',
      build: CartCubit.new,
      expect: () => const <CartState>[],
      verify: (cubit) {
        expect(cubit.state.isEmpty, isTrue);
        expect(cubit.state.totalCents, 0);
        expect(cubit.state.canComplete, isFalse);
      },
    );

    blocTest<CartCubit, CartState>(
      'adds an available item',
      build: CartCubit.new,
      act: (cubit) => cubit.addItem(burger),
      expect: () => [
        isA<CartState>()
            .having((s) => s.lines.length, 'lines.length', 1)
            .having((s) => s.lines.first.quantity, 'quantity', 1)
            .having((s) => s.totalCents, 'totalCents', 1299)
            .having((s) => s.canComplete, 'canComplete', isTrue),
      ],
    );

    blocTest<CartCubit, CartState>(
      'adding a sold-out item is a safe no-op',
      build: CartCubit.new,
      act: (cubit) => cubit.addItem(soldOut),
      expect: () => const <CartState>[],
      verify: (cubit) => expect(cubit.state.isEmpty, isTrue),
    );

    blocTest<CartCubit, CartState>(
      'adding an existing available item increments its quantity',
      build: CartCubit.new,
      act: (cubit) => cubit
        ..addItem(burger)
        ..addItem(burger),
      expect: () => [
        isA<CartState>().having((s) => s.lines.length, 'lines.length', 1),
        isA<CartState>()
            .having((s) => s.lines.first.quantity, 'quantity', 2)
            .having((s) => s.totalCents, 'totalCents', 2598),
      ],
    );

    blocTest<CartCubit, CartState>(
      'increments an existing line',
      build: CartCubit.new,
      act: (cubit) => cubit
        ..addItem(burger)
        ..increment('burger'),
      expect: () => [
        isA<CartState>().having((s) => s.lines.first.quantity, 'quantity', 1),
        isA<CartState>().having((s) => s.lines.first.quantity, 'quantity', 2),
      ],
    );

    blocTest<CartCubit, CartState>(
      'decrements an existing line',
      build: CartCubit.new,
      act: (cubit) => cubit
        ..addItem(burger)
        ..addItem(burger)
        ..decrement('burger'),
      expect: () => [
        isA<CartState>().having((s) => s.lines.first.quantity, 'quantity', 1),
        isA<CartState>().having((s) => s.lines.first.quantity, 'quantity', 2),
        isA<CartState>().having((s) => s.lines.first.quantity, 'quantity', 1),
      ],
    );

    blocTest<CartCubit, CartState>(
      'decrementing a line at quantity 1 removes it',
      build: CartCubit.new,
      act: (cubit) => cubit
        ..addItem(burger)
        ..decrement('burger'),
      expect: () => [
        isA<CartState>().having((s) => s.lines.length, 'lines.length', 1),
        isA<CartState>()
            .having((s) => s.lines.length, 'lines.length', 0)
            .having((s) => s.isEmpty, 'isEmpty', isTrue),
      ],
    );

    blocTest<CartCubit, CartState>(
      'remove removes the requested line',
      build: CartCubit.new,
      act: (cubit) => cubit
        ..addItem(burger)
        ..addItem(fries)
        ..remove('burger'),
      expect: () => [
        isA<CartState>().having((s) => s.lines.length, 'lines.length', 1),
        isA<CartState>().having((s) => s.lines.length, 'lines.length', 2),
        isA<CartState>()
            .having((s) => s.lines.length, 'lines.length', 1)
            .having(
              (s) => s.lines.single.itemSnapshot.id,
              'remaining id',
              'fries',
            ),
      ],
    );

    blocTest<CartCubit, CartState>(
      'clear empties the cart',
      build: CartCubit.new,
      act: (cubit) => cubit
        ..addItem(burger)
        ..addItem(fries)
        ..clear(),
      expect: () => [
        isA<CartState>().having((s) => s.lines.length, 'lines.length', 1),
        isA<CartState>().having((s) => s.lines.length, 'lines.length', 2),
        isA<CartState>()
            .having((s) => s.isEmpty, 'isEmpty', isTrue)
            .having((s) => s.totalCents, 'totalCents', 0),
      ],
    );

    test('running total for multiple lines', () async {
      final cubit = CartCubit()
        ..addItem(burger)
        ..addItem(fries)
        ..addItem(burger);
      expect(cubit.state.totalCents, 1299 * 2 + 499);
      expect(cubit.state.quantitiesById, {'burger': 2, 'fries': 1});
      expect(cubit.state.canComplete, isTrue);
      await cubit.close();
    });

    test('emitted cart lines cannot be mutated externally', () async {
      final cubit = CartCubit()..addItem(burger);

      expect(
        () => cubit.state.lines.add(
          const CartLine(itemSnapshot: fries, quantity: 1),
        ),
        throwsUnsupportedError,
      );
      expect(cubit.state.lines.single.itemSnapshot.id, 'burger');
      await cubit.close();
    });

    group('reconciliation', () {
      test('sold-out item snapshot replaces and blocks completion', () async {
        final cubit = CartCubit()
          ..addItem(burger)
          ..reconcile(const [
            MenuItem(
              id: 'burger',
              name: 'Classic Burger',
              priceCents: 1299,
              category: 'Burgers',
              isAvailable: false,
            ),
          ]);

        final line = cubit.state.lines.single;
        expect(line.itemSnapshot.isAvailable, isFalse);
        expect(line.quantity, 1);
        expect(line.isDeleted, isFalse);
        expect(line.isAvailableForOrdering, isFalse);
        expect(cubit.state.hasInvalidLines, isTrue);
        expect(cubit.state.canComplete, isFalse);

        cubit.increment('burger');
        expect(cubit.state.lines.single.quantity, 1);

        cubit.addItem(burger);
        expect(cubit.state.lines.single.quantity, 1);

        cubit.decrement('burger');
        expect(cubit.state.isEmpty, isTrue);
        await cubit.close();
      });

      test(
        'deleted line keeps last snapshot, blocks completion, cannot increment',
        () async {
          final cubit = CartCubit()
            ..addItem(burger)
            ..reconcile(const []);

          final line = cubit.state.lines.single;
          expect(line.isDeleted, isTrue);
          expect(line.itemSnapshot, burger);
          expect(line.itemSnapshot.name, 'Classic Burger');
          expect(line.quantity, 1);
          expect(line.isAvailableForOrdering, isFalse);
          expect(cubit.state.hasInvalidLines, isTrue);
          expect(cubit.state.canComplete, isFalse);

          cubit.increment('burger');
          expect(cubit.state.lines.single.quantity, 1);

          cubit.addItem(burger);
          expect(cubit.state.lines.single.quantity, 1);

          cubit.decrement('burger');
          expect(cubit.state.isEmpty, isTrue);
          await cubit.close();
        },
      );

      test('live price change updates line and cart totals', () async {
        final cubit = CartCubit()
          ..addItem(burger)
          ..addItem(burger)
          ..reconcile(const [
            MenuItem(
              id: 'burger',
              name: 'Classic Burger',
              priceCents: 1599,
              category: 'Burgers',
              isAvailable: true,
            ),
          ]);

        expect(cubit.state.lines.single.lineTotalCents, 3198);
        expect(cubit.state.totalCents, 3198);
        expect(cubit.state.quantitiesById, {'burger': 2});
        await cubit.close();
      });

      test('reconciliation preserves quantity and line order', () async {
        final cubit = CartCubit()
          ..addItem(fries)
          ..addItem(burger)
          ..addItem(burger)
          ..reconcile(const [burger, fries]);

        expect(
          cubit.state.lines.map((l) => l.itemSnapshot.id).toList(),
          ['fries', 'burger'],
        );
        expect(
          cubit.state.lines.map((l) => l.quantity).toList(),
          [1, 2],
        );
        await cubit.close();
      });

      test('re-available item restores valid behavior', () async {
        final cubit = CartCubit()
          ..addItem(burger)
          ..reconcile(const [
            MenuItem(
              id: 'burger',
              name: 'Classic Burger',
              priceCents: 1299,
              category: 'Burgers',
              isAvailable: false,
            ),
          ]);
        expect(cubit.state.canComplete, isFalse);

        cubit.reconcile(const [
          MenuItem(
            id: 'burger',
            name: 'Classic Burger',
            priceCents: 1299,
            category: 'Burgers',
            isAvailable: true,
          ),
        ]);
        expect(cubit.state.lines.single.isAvailableForOrdering, isTrue);
        expect(cubit.state.canComplete, isTrue);

        cubit.increment('burger');
        expect(cubit.state.lines.single.quantity, 2);
        await cubit.close();
      });

      test('reappearing deleted ID clears deleted state', () async {
        final cubit = CartCubit()
          ..addItem(burger)
          ..reconcile(const []);
        expect(cubit.state.lines.single.isDeleted, isTrue);

        cubit.reconcile(const [
          MenuItem(
            id: 'burger',
            name: 'Classic Burger',
            priceCents: 1299,
            category: 'Burgers',
            isAvailable: true,
          ),
        ]);
        final line = cubit.state.lines.single;
        expect(line.isDeleted, isFalse);
        expect(line.itemSnapshot.isAvailable, isTrue);
        expect(line.quantity, 1);
        expect(cubit.state.canComplete, isTrue);
        await cubit.close();
      });

      test(
        'removing the final invalid line restores completion eligibility',
        () async {
          final cubit = CartCubit()
            ..addItem(burger)
            ..addItem(fries)
            ..reconcile(const [
              MenuItem(
                id: 'burger',
                name: 'Classic Burger',
                priceCents: 1299,
                category: 'Burgers',
                isAvailable: false,
              ),
              fries,
            ]);

          expect(cubit.state.canComplete, isFalse);
          cubit.remove('burger');
          expect(cubit.state.hasInvalidLines, isFalse);
          expect(cubit.state.canComplete, isTrue);
          await cubit.close();
        },
      );

      test('empty cart cannot complete', () async {
        final cubit = CartCubit();
        expect(cubit.state.canComplete, isFalse);
        cubit
          ..addItem(burger)
          ..clear();
        expect(cubit.state.canComplete, isFalse);
        await cubit.close();
      });
    });

    group('unknown IDs', () {
      blocTest<CartCubit, CartState>(
        'removing an unknown ID does not emit a new state',
        build: CartCubit.new,
        act: (cubit) => cubit
          ..addItem(burger)
          ..remove('missing'),
        expect: () => [
          isA<CartState>().having((s) => s.lines.length, 'lines.length', 1),
        ],
      );

      test(
        'increment, decrement, and remove of unknown IDs do not throw',
        () async {
          final cubit = CartCubit()..addItem(burger);

          expect(() => cubit.increment('missing'), returnsNormally);
          expect(() => cubit.decrement('missing'), returnsNormally);
          expect(() => cubit.remove('missing'), returnsNormally);
          expect(cubit.state.lines.length, 1);
          await cubit.close();
        },
      );
    });
  });
}
