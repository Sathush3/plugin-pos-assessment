import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:manager/services/menu_image_picker.dart';

void main() {
  group('PickedMenuImage.isSupported', () {
    test('accepts the supported MIME types case-insensitively', () {
      for (final mimeType in [
        'image/jpeg',
        'IMAGE/PNG',
        'image/heic',
        'image/heif; charset=binary',
      ]) {
        final image = PickedMenuImage(
          bytes: Uint8List.fromList([1]),
          name: 'selection',
          mimeType: mimeType,
        );

        expect(image.isSupported, isTrue, reason: mimeType);
      }
    });

    test('uses the file extension when MIME type is unavailable', () {
      for (final name in ['meal.jpg', 'meal.JPEG', 'meal.png', 'meal.heic']) {
        final image = PickedMenuImage(
          bytes: Uint8List.fromList([1]),
          name: name,
        );

        expect(image.isSupported, isTrue, reason: name);
      }
    });

    test('rejects unsupported MIME types even with a supported extension', () {
      final image = PickedMenuImage(
        bytes: Uint8List.fromList([1]),
        name: 'not-an-image.jpg',
        mimeType: 'text/plain',
      );

      expect(image.isSupported, isFalse);
    });

    test('rejects an unsupported extension when MIME type is unavailable', () {
      final image = PickedMenuImage(
        bytes: Uint8List.fromList([1]),
        name: 'menu-image.gif',
      );

      expect(image.isSupported, isFalse);
    });
  });
}
