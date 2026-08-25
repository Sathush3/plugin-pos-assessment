import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Neutral result from selecting one menu image.
class PickedMenuImage {
  const PickedMenuImage({
    required this.bytes,
    required this.name,
    this.mimeType,
  });

  final Uint8List bytes;
  final String name;
  final String? mimeType;

  bool get isSupported {
    final normalizedMime = mimeType?.toLowerCase().split(';').first.trim();
    if (normalizedMime != null && normalizedMime.isNotEmpty) {
      return const {
        'image/jpeg',
        'image/jpg',
        'image/png',
        'image/heic',
        'image/heif',
      }.contains(normalizedMime);
    }

    final extension = name.toLowerCase().split('.').last;
    return const {'jpg', 'jpeg', 'png', 'heic', 'heif'}.contains(extension);
  }
}

typedef MenuImagePicker = Future<PickedMenuImage?> Function();

/// Opens the system gallery and reads one selected image into memory.
Future<PickedMenuImage?> pickMenuImageFromGallery() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    requestFullMetadata: false,
  );
  if (file == null) {
    return null;
  }
  return PickedMenuImage(
    bytes: await file.readAsBytes(),
    name: file.name,
    mimeType: file.mimeType,
  );
}
