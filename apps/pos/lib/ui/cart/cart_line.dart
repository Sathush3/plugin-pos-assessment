import 'package:plugin_core/plugin_core.dart';

/// One line in the current POS order.
///
/// Holds the latest (or last-known, when deleted from the live menu)
/// [MenuItem] snapshot plus the quantity. `isDeleted` marks a line whose item
/// disappeared from the menu stream; the snapshot is kept so the order can
/// still display name/price/image until the operator removes it.
class CartLine {
  const CartLine({
    required this.itemSnapshot,
    required this.quantity,
    this.isDeleted = false,
  }) : assert(quantity > 0, 'Cart line quantity must be positive.');

  final MenuItem itemSnapshot;
  final int quantity;
  final bool isDeleted;

  /// Line subtotal in cents: snapshot price times quantity.
  int get lineTotalCents => itemSnapshot.priceCents * quantity;

  /// Whether this line can still be ordered: the item still exists in the
  /// live menu and is currently available.
  bool get isAvailableForOrdering => !isDeleted && itemSnapshot.isAvailable;

  CartLine copyWith({
    MenuItem? itemSnapshot,
    int? quantity,
    bool? isDeleted,
  }) {
    return CartLine(
      itemSnapshot: itemSnapshot ?? this.itemSnapshot,
      quantity: quantity ?? this.quantity,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
