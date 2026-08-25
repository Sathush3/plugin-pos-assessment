import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:manager/services/menu_image_processor.dart';

class _FakeJpegImageCompressor {
  final outputs = <Uint8List>[];
  final qualities = <int>[];
  final sources = <Uint8List>[];
  Error? errorToThrow;

  Future<Uint8List> call(
    Uint8List sourceBytes, {
    required int quality,
  }) async {
    qualities.add(quality);
    sources.add(sourceBytes);
    final error = errorToThrow;
    if (error != null) {
      throw error;
    }
    return outputs.removeAt(0);
  }
}

void main() {
  group('MenuImageProcessor', () {
    test('returns the quality-80 JPEG when it is within the limit', () async {
      final compressor = _FakeJpegImageCompressor()
        ..outputs.add(Uint8List(128));
      final processor = MenuImageProcessor(compressor.call);
      final source = Uint8List.fromList([1, 2, 3]);

      final result = await processor.process(source);

      expect(result.lengthInBytes, 128);
      expect(compressor.qualities, [80]);
      expect(compressor.sources.single, same(source));
    });

    test('retries quality 70 from the original source', () async {
      final compressor = _FakeJpegImageCompressor()
        ..outputs.addAll([
          Uint8List(MenuImageProcessor.maxBytes + 1),
          Uint8List(256),
        ]);
      final processor = MenuImageProcessor(compressor.call);
      final source = Uint8List.fromList([4, 5, 6]);

      final result = await processor.process(source);

      expect(result.lengthInBytes, 256);
      expect(compressor.qualities, [80, 70]);
      expect(compressor.sources, everyElement(same(source)));
    });

    test('reports tooLarge when both JPEG attempts exceed the limit', () async {
      final compressor = _FakeJpegImageCompressor()
        ..outputs.addAll([
          Uint8List(MenuImageProcessor.maxBytes + 1),
          Uint8List(MenuImageProcessor.maxBytes + 1),
        ]);
      final processor = MenuImageProcessor(compressor.call);

      await expectLater(
        processor.process(Uint8List.fromList([1])),
        throwsA(
          isA<MenuImageProcessingException>().having(
            (error) => error.reason,
            'reason',
            MenuImageProcessingFailure.tooLarge,
          ),
        ),
      );
      expect(compressor.qualities, [80, 70]);
    });

    test('maps compressor failures to a typed failure', () async {
      final compressor = _FakeJpegImageCompressor()
        ..errorToThrow = StateError('decoder failed');
      final processor = MenuImageProcessor(compressor.call);

      await expectLater(
        processor.process(Uint8List.fromList([1])),
        throwsA(
          isA<MenuImageProcessingException>()
              .having(
                (error) => error.reason,
                'reason',
                MenuImageProcessingFailure.processingFailed,
              )
              .having((error) => error.cause, 'cause', isA<StateError>()),
        ),
      );
    });

    test(
      'rejects empty source bytes without invoking the compressor',
      () async {
        final compressor = _FakeJpegImageCompressor();
        final processor = MenuImageProcessor(compressor.call);

        await expectLater(
          processor.process(Uint8List(0)),
          throwsA(
            isA<MenuImageProcessingException>().having(
              (error) => error.reason,
              'reason',
              MenuImageProcessingFailure.invalidImage,
            ),
          ),
        );
        expect(compressor.qualities, isEmpty);
      },
    );
  });
}
