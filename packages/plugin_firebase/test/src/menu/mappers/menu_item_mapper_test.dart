import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_core/plugin_core.dart';
import 'package:plugin_firebase/plugin_firebase.dart';

void main() {
  const mapper = MenuItemMapper();

  FirestoreMenuDocument document({
    String id = 'item-1',
    Map<String, dynamic>? data,
  }) {
    return FirestoreMenuDocument(
      id: id,
      data:
          data ??
          {
            'name': 'Classic Burger',
            'priceCents': 1299,
            'category': 'Burgers',
            'isAvailable': true,
          },
    );
  }

  group('toMenuItem', () {
    test('maps a valid document', () {
      final item = mapper.toMenuItem(
        document(
          data: {
            'name': 'Classic Burger',
            'priceCents': 1299,
            'category': 'Burgers',
            'isAvailable': true,
            'imageUrl': 'https://example.com/burger.jpg',
            'createdAt': DateTime(2026),
            'updatedAt': DateTime(2026),
          },
        ),
      );

      expect(item.id, 'item-1');
      expect(item.name, 'Classic Burger');
      expect(item.priceCents, 1299);
      expect(item.category, 'Burgers');
      expect(item.isAvailable, isTrue);
      expect(item.imageUrl, 'https://example.com/burger.jpg');
    });

    test('maps a document without an image URL', () {
      final item = mapper.toMenuItem(document());
      expect(item.imageUrl, isNull);
    });

    test('trims name, category, and imageUrl', () {
      final item = mapper.toMenuItem(
        document(
          data: {
            'name': '  Classic Burger  ',
            'priceCents': 1299,
            'category': '  Burgers  ',
            'isAvailable': true,
            'imageUrl': '  https://example.com/burger.jpg  ',
          },
        ),
      );
      expect(item.name, 'Classic Burger');
      expect(item.category, 'Burgers');
      expect(item.imageUrl, 'https://example.com/burger.jpg');
    });

    test('uses the document ID, never a map field', () {
      final item = mapper.toMenuItem(
        document(
          id: 'doc-id',
          data: {
            'id': 'map-id',
            'name': 'Classic Burger',
            'priceCents': 1299,
            'category': 'Burgers',
            'isAvailable': true,
          },
        ),
      );
      expect(item.id, 'doc-id');
    });

    test('rejects a missing required field', () {
      final data = {
        'name': 'Classic Burger',
        'priceCents': 1299,
        'category': 'Burgers',
      }; // isAvailable missing
      expect(
        () => mapper.toMenuItem(document(data: data)),
        throwsA(isA<MenuMappingException>()),
      );
    });

    test('rejects a wrong field type', () {
      final data = {
        'name': 'Classic Burger',
        'priceCents': '1299',
        'category': 'Burgers',
        'isAvailable': true,
      };
      expect(
        () => mapper.toMenuItem(document(data: data)),
        throwsA(isA<MenuMappingException>()),
      );
    });

    test('rejects a double price (never converts to cents)', () {
      final data = {
        'name': 'Classic Burger',
        'priceCents': 12.99,
        'category': 'Burgers',
        'isAvailable': true,
      };
      expect(
        () => mapper.toMenuItem(document(data: data)),
        throwsA(isA<MenuMappingException>()),
      );
    });

    test('rejects zero price', () {
      final data = {
        'name': 'Classic Burger',
        'priceCents': 0,
        'category': 'Burgers',
        'isAvailable': true,
      };
      expect(
        () => mapper.toMenuItem(document(data: data)),
        throwsA(isA<MenuMappingException>()),
      );
    });

    test('rejects a negative price', () {
      final data = {
        'name': 'Classic Burger',
        'priceCents': -100,
        'category': 'Burgers',
        'isAvailable': true,
      };
      expect(
        () => mapper.toMenuItem(document(data: data)),
        throwsA(isA<MenuMappingException>()),
      );
    });
  });

  group('toWriteMap', () {
    MenuItemInput input({String? imageUrl}) => MenuItemInput(
      name: '  Classic Burger  ',
      priceCents: 1299,
      category: '  Burgers  ',
      isAvailable: true,
      imageUrl: imageUrl,
    );

    test('builds a normalized write map', () {
      final map = mapper.toWriteMap(input(imageUrl: '  https://e.com/b  '));
      expect(map['name'], 'Classic Burger');
      expect(map['priceCents'], 1299);
      expect(map['category'], 'Burgers');
      expect(map['isAvailable'], isTrue);
      expect(map['imageUrl'], 'https://e.com/b');
    });

    test('omits imageUrl when null', () {
      final map = mapper.toWriteMap(input());
      expect(map.containsKey('imageUrl'), isFalse);
    });

    test('omits imageUrl when empty', () {
      final map = mapper.toWriteMap(input(imageUrl: '   '));
      expect(map.containsKey('imageUrl'), isFalse);
    });
  });
}
