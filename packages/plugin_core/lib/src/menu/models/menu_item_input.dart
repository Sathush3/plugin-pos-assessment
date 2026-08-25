import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'menu_item_input.freezed.dart';

/// Immutable input for creating or updating a menu item.
///
/// Deliberately excludes the item `id`: creation must not require a fake ID,
/// and updates pass the target ID alongside this input.
@freezed
abstract class MenuItemInput with _$MenuItemInput {
  const factory MenuItemInput({
    required String name,
    required int priceCents,
    required String category,
    required bool isAvailable,

    /// New bytes for create/replace. Null preserves an existing stored image.
    Uint8List? imageBytes,
    // Temporary legacy input until the URL field is removed from the form.
    String? imageUrl,
  }) = _MenuItemInput;
}
