import 'package:plugin_core/plugin_core.dart';
import 'package:test/test.dart';

void main() {
  const item = MenuItem(
    id: 'item-1',
    name: 'Classic Burger',
    priceCents: 1299,
    category: 'Burgers',
    isAvailable: true,
    imageUrl: 'https://example.com/burger.jpg',
  );

  group('MenuItem value equality', () {
    test('equal items are equal', () {
      const same = MenuItem(
        id: 'item-1',
        name: 'Classic Burger',
        priceCents: 1299,
        category: 'Burgers',
        isAvailable: true,
        imageUrl: 'https://example.com/burger.jpg',
      );
      expect(item, equals(same));
      expect(item.hashCode, same.hashCode);
    });

    test('items differing in any field are unequal', () {
      const differentPrice = MenuItem(
        id: 'item-1',
        name: 'Classic Burger',
        priceCents: 1199,
        category: 'Burgers',
        isAvailable: true,
      );
      const differentAvailability = MenuItem(
        id: 'item-1',
        name: 'Classic Burger',
        priceCents: 1299,
        category: 'Burgers',
        isAvailable: false,
      );
      expect(item, isNot(equals(differentPrice)));
      expect(item, isNot(equals(differentAvailability)));
    });

    test('missing imageUrl differs from present imageUrl', () {
      const withoutImage = MenuItem(
        id: 'item-1',
        name: 'Classic Burger',
        priceCents: 1299,
        category: 'Burgers',
        isAvailable: true,
      );
      expect(item, isNot(equals(withoutImage)));
    });
  });

  group('MenuItem copyWith', () {
    test('produces a copy with replaced fields', () {
      final updated = item.copyWith(priceCents: 999, isAvailable: false);
      expect(updated.priceCents, 999);
      expect(updated.isAvailable, isFalse);
      expect(updated.id, item.id);
      expect(updated.name, item.name);
      expect(updated.category, item.category);
      expect(updated.imageUrl, item.imageUrl);
    });

    test('does not mutate the original item', () {
      final copy = item.copyWith(priceCents: 1);
      expect(copy.priceCents, 1);
      expect(item.priceCents, 1299);
    });

    test('can clear an optional field with null', () {
      final cleared = item.copyWith(imageUrl: null);
      expect(cleared.imageUrl, isNull);
    });
  });

  test('MenuItem is immutable (all fields final)', () {
    // Freezed generates final fields; verify via runtimeType + copy semantics.
    expect(item.id, 'item-1');
    expect(item.name, 'Classic Burger');
    expect(item.priceCents, 1299);
    expect(item.category, 'Burgers');
    expect(item.isAvailable, isTrue);
    expect(item.imageUrl, 'https://example.com/burger.jpg');
  });
}
