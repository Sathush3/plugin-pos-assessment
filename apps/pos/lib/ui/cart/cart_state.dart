import 'package:pos/ui/cart/cart_line.dart';

/// Immutable cart state for the current POS order.
///
/// All business state is derived from [lines] on access; no independently
/// mutable cached totals are stored, so derived values can never go stale.
class CartState {
  CartState({List<CartLine> lines = const []})
    : lines = List<CartLine>.unmodifiable(lines);

  /// Cart lines in insertion order (reconciliation preserves order).
  final List<CartLine> lines;

  /// Order subtotal in cents across all lines.
  int get totalCents => lines.fold(0, (sum, line) => sum + line.lineTotalCents);

  bool get isEmpty => lines.isEmpty;

  /// Quantities keyed by menu item ID, convenient for later UI rendering.
  Map<String, int> get quantitiesById => {
    for (final line in lines) line.itemSnapshot.id: line.quantity,
  };

  /// Whether any line is sold out or deleted.
  bool get hasInvalidLines => lines.any((line) => !line.isAvailableForOrdering);

  /// Completion rule: cart is not empty AND every line still exists AND every
  /// line is currently available.
  bool get canComplete => !isEmpty && !hasInvalidLines;

  CartState copyWith({List<CartLine>? lines}) {
    return CartState(lines: lines ?? this.lines);
  }
}
