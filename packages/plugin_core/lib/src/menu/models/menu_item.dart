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
    String? imageUrl,
  }) = _MenuItem;
}
