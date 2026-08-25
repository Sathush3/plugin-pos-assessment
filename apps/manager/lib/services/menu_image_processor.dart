import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Why a selected menu image could not be prepared for persistence.
enum MenuImageProcessingFailure {
  unsupportedFormat,
  invalidImage,
  tooLarge,
  processingFailed,
}

/// A presentation-safe image-processing failure.
class MenuImageProcessingException implements Exception {
  const MenuImageProcessingException(this.reason, {this.cause});

  final MenuImageProcessingFailure reason;
  final Object? cause;

  @override
  String toString() => 'MenuImageProcessingException: ${reason.name}';
}

/// JPEG encoder boundary used to keep size-decision tests plugin-independent.
typedef JpegImageCompressor =
    Future<Uint8List> Function(
      Uint8List sourceBytes, {
      required int quality,
    });

/// `flutter_image_compress` implementation of [JpegImageCompressor].
Future<Uint8List> compressJpegWithFlutter(
  Uint8List sourceBytes, {
  required int quality,
}) {
  return FlutterImageCompress.compressWithList(
    sourceBytes,
    // Explicit output constraints are part of the persisted-image contract.
    // ignore: avoid_redundant_argument_values
    format: CompressFormat.jpeg,
    quality: quality,
    // Keep orientation handling explicit because it is an upload requirement.
    // ignore: avoid_redundant_argument_values
    autoCorrectionAngle: true,
    // Keep metadata removal explicit because uploaded images may contain EXIF.
    // ignore: avoid_redundant_argument_values
    keepExif: false,
  );
}

/// Converts a selected image into a bounded JPEG suitable for Firestore.
class MenuImageProcessor {
  const MenuImageProcessor(this._compressor);

  static const int maxBytes = 500 * 1024;
  static const _preferredQuality = 80;
  static const _fallbackQuality = 70;

  final JpegImageCompressor _compressor;

  Future<Uint8List> process(Uint8List sourceBytes) async {
    if (sourceBytes.isEmpty) {
      throw const MenuImageProcessingException(
        MenuImageProcessingFailure.invalidImage,
      );
    }

    try {
      final preferred = await _compressor(
        sourceBytes,
        quality: _preferredQuality,
      );
      _ensureNonEmpty(preferred);
      if (preferred.lengthInBytes <= maxBytes) {
        return preferred;
      }

      // Retry from the original source to avoid compounding JPEG artifacts.
      final fallback = await _compressor(
        sourceBytes,
        quality: _fallbackQuality,
      );
      _ensureNonEmpty(fallback);
      if (fallback.lengthInBytes <= maxBytes) {
        return fallback;
      }

      throw const MenuImageProcessingException(
        MenuImageProcessingFailure.tooLarge,
      );
    } on MenuImageProcessingException {
      rethrow;
    } on Object catch (error) {
      throw MenuImageProcessingException(
        MenuImageProcessingFailure.processingFailed,
        cause: error,
      );
    }
  }

  static void _ensureNonEmpty(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const MenuImageProcessingException(
        MenuImageProcessingFailure.invalidImage,
      );
    }
  }
}
