import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'menu_item.freezed.dart';

/// An immutable menu item shown to customers and managed by the Manager app.
///
/// Prices are integer cents; floating-point is never used for money in the
/// domain. `createdAt`/`updatedAt` are persistence metadata and intentionally
/// not part of the domain model.
@freezed
abstract class MenuItem with _$MenuItem {
  const factory MenuItem({
    required String id,
    required String name,
    required int priceCents,
    required String category,
    required bool isAvailable,
    Uint8List? imageBytes,
    // Retained temporarily so existing URL-only Firestore documents still
    // render while uploaded byte images replace them.
    String? imageUrl,
  }) = _MenuItem;
}
