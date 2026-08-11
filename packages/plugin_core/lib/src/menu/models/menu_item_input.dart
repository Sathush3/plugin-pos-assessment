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
    String? imageUrl,
  }) = _MenuItemInput;
}
