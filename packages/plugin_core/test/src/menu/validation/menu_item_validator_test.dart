import 'package:plugin_core/plugin_core.dart';
import 'package:test/test.dart';

void main() {
  const validator = MenuItemValidator();

  MenuItemInput validInput() => const MenuItemInput(
    name: 'Classic Burger',
    priceCents: 1299,
    category: 'Burgers',
    isAvailable: true,
  );

  group('valid input', () {
    test('accepts a complete valid input', () {
      final result = validator.validate(validInput());
      expect(result.isValid, isTrue);
    });

    test('trims whitespace around name and category when validating', () {
      const input = MenuItemInput(
        name: '  Classic Burger  ',
        priceCents: 1299,
        category: '  Burgers  ',
        isAvailable: true,
      );
      final result = validator.validate(input);
      expect(result.isValid, isTrue);
    });
  });

  group('name', () {
    test('rejects empty name', () {
      const input = MenuItemInput(
        name: '',
        priceCents: 1299,
        category: 'Burgers',
        isAvailable: true,
      );
      final result = validator.validate(input);
      expect(result.isValid, isFalse);
      expect(result.nameError, isNotNull);
    });

    test('rejects whitespace-only name', () {
      const input = MenuItemInput(
        name: '   ',
        priceCents: 1299,
        category: 'Burgers',
        isAvailable: true,
      );
      final result = validator.validate(input);
      expect(result.isValid, isFalse);
      expect(result.nameError, isNotNull);
    });
  });

  group('price', () {
    test('rejects zero price', () {
      const input = MenuItemInput(
        name: 'Classic Burger',
        priceCents: 0,
        category: 'Burgers',
        isAvailable: true,
      );
      final result = validator.validate(input);
      expect(result.isValid, isFalse);
      expect(result.priceError, isNotNull);
    });

    test('rejects negative price', () {
      const input = MenuItemInput(
        name: 'Classic Burger',
        priceCents: -100,
        category: 'Burgers',
        isAvailable: true,
      );
      final result = validator.validate(input);
      expect(result.isValid, isFalse);
      expect(result.priceError, isNotNull);
    });
  });

  group('category', () {
    test('rejects empty category', () {
      const input = MenuItemInput(
        name: 'Classic Burger',
        priceCents: 1299,
        category: '',
        isAvailable: true,
      );
      final result = validator.validate(input);
      expect(result.isValid, isFalse);
      expect(result.categoryError, isNotNull);
    });

    test('rejects whitespace-only category', () {
      const input = MenuItemInput(
        name: 'Classic Burger',
        priceCents: 1299,
        category: '  ',
        isAvailable: true,
      );
      final result = validator.validate(input);
      expect(result.isValid, isFalse);
      expect(result.categoryError, isNotNull);
    });
  });

  group('image URL', () {
    test('accepts absent image URL', () {
      final result = validator.validate(validInput());
      expect(result.isValid, isTrue);
      expect(result.imageUrlError, isNull);
    });

    test('accepts valid absolute http URL', () {
      final result = validator.validate(
        validInput().copyWith(
          imageUrl: 'http://example.com/burger.jpg',
        ),
      );
      expect(result.isValid, isTrue);
    });

    test('accepts valid absolute https URL', () {
      final result = validator.validate(
        validInput().copyWith(
          imageUrl: 'https://example.com/burger.jpg',
        ),
      );
      expect(result.isValid, isTrue);
    });

    test('accepts a URL with surrounding whitespace', () {
      final result = validator.validate(
        validInput().copyWith(
          imageUrl: '  https://example.com/burger.jpg  ',
        ),
      );
      expect(result.isValid, isTrue);
    });

    test('copyWith can clear an existing image URL', () {
      final withImage = validInput().copyWith(
        imageUrl: 'https://example.com/burger.jpg',
      );
      expect(withImage.copyWith(imageUrl: null).imageUrl, isNull);
    });

    test('rejects non-absolute URL', () {
      const input = MenuItemInput(
        name: 'Classic Burger',
        priceCents: 1299,
        category: 'Burgers',
        isAvailable: true,
        imageUrl: '/images/burger.jpg',
      );
      final result = validator.validate(input);
      expect(result.isValid, isFalse);
      expect(result.imageUrlError, isNotNull);
    });

    test('rejects non-http scheme', () {
      const input = MenuItemInput(
        name: 'Classic Burger',
        priceCents: 1299,
        category: 'Burgers',
        isAvailable: true,
        imageUrl: 'ftp://example.com/burger.jpg',
      );
      final result = validator.validate(input);
      expect(result.isValid, isFalse);
      expect(result.imageUrlError, isNotNull);
    });

    test('rejects garbage URL', () {
      const input = MenuItemInput(
        name: 'Classic Burger',
        priceCents: 1299,
        category: 'Burgers',
        isAvailable: true,
        imageUrl: 'not a url',
      );
      final result = validator.validate(input);
      expect(result.isValid, isFalse);
      expect(result.imageUrlError, isNotNull);
    });

    test('rejects an HTML page URL', () {
      final result = validator.validate(
        validInput().copyWith(
          imageUrl: 'https://example.com/products/burger.html',
        ),
      );
      expect(result.isValid, isFalse);
      expect(result.imageUrlError, contains('direct image'));
    });

    test('accepts an image extension before query parameters', () {
      final result = validator.validate(
        validInput().copyWith(
          imageUrl: 'https://example.com/burger.jpg?w=740&q=80',
        ),
      );
      expect(result.isValid, isTrue);
    });
  });
}
