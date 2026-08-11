import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plugin_core/plugin_core.dart';

import 'package:pos/ui/cart/cart_line.dart';
import 'package:pos/ui/cart/cart_state.dart';

/// Local cart state for the POS order.
///
/// Deliberately has no knowledge of repositories or Firestore: the future
/// presentation layer subscribes to the live menu and calls [reconcile] with
/// each complete snapshot.
class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState());

  /// Adds an available item. Adding a sold-out item is a safe no-op; adding
  /// an existing item increments its quantity.
  void addItem(MenuItem item) {
    if (!item.isAvailable) {
      return;
    }
    final lineIndex = _indexOf(item.id);
    if (lineIndex == -1) {
      _updateLines([...state.lines, CartLine(itemSnapshot: item, quantity: 1)]);
    } else {
      final line = state.lines[lineIndex];
      if (!line.isAvailableForOrdering) {
        return;
      }
      _updateLines(
        _replaceAt(lineIndex, line.copyWith(quantity: line.quantity + 1)),
      );
    }
  }

  /// Increments a line's quantity. Sold-out and deleted lines are safe no-ops.
  void increment(String itemId) {
    final line = _lineById(itemId);
    if (line == null || !line.isAvailableForOrdering) {
      return;
    }
    _updateLines(
      _replaceAt(
        _indexOf(itemId),
        line.copyWith(quantity: line.quantity + 1),
      ),
    );
  }

  /// Decrements a line's quantity; a line at quantity 1 is removed.
  void decrement(String itemId) {
    final line = _lineById(itemId);
    if (line == null) {
      return;
    }
    if (line.quantity <= 1) {
      remove(itemId);
    } else {
      _updateLines(
        _replaceAt(
          _indexOf(itemId),
          line.copyWith(quantity: line.quantity - 1),
        ),
      );
    }
  }

  /// Removes a line by item ID; unknown IDs are safe no-ops.
  void remove(String itemId) {
    final index = _indexOf(itemId);
    if (index == -1) {
      return;
    }
    final lines = [...state.lines]..removeAt(index);
    _updateLines(lines);
  }

  /// Empties the cart.
  void clear() {
    _updateLines(const []);
  }

  /// Reconciles the cart against a complete new live-menu snapshot.
  ///
  /// - Existing available item: snapshot replaced, quantity preserved,
  ///   deleted state cleared.
  /// - Existing sold-out item: snapshot replaced, quantity preserved, no
  ///   increment, completion blocked.
  /// - Deleted item: last-known snapshot kept, `isDeleted` set, quantity
  ///   preserved, completion blocked.
  /// - Price change: snapshot replaced and totals recalculate automatically.
  /// - A previously deleted ID that reappears becomes current again.
  /// - Invalid lines are never silently removed.
  void reconcile(List<MenuItem> menu) {
    final menuById = {for (final item in menu) item.id: item};

    final reconciled = <CartLine>[];
    for (final line in state.lines) {
      final current = menuById[line.itemSnapshot.id];
      if (current == null) {
        // Item deleted from the live menu: keep the last snapshot, mark
        // deleted, preserve quantity.
        reconciled.add(line.copyWith(isDeleted: true));
      } else {
        // Present again (reappearing ID included): replace snapshot, preserve
        // quantity, clear any deleted state.
        reconciled.add(line.copyWith(itemSnapshot: current, isDeleted: false));
      }
    }

    _updateLines(reconciled);
  }

  void _updateLines(List<CartLine> lines) {
    emit(CartState(lines: lines));
  }

  int _indexOf(String itemId) {
    return state.lines.indexWhere((line) => line.itemSnapshot.id == itemId);
  }

  CartLine? _lineById(String itemId) {
    final index = _indexOf(itemId);
    return index == -1 ? null : state.lines[index];
  }

  List<CartLine> _replaceAt(int index, CartLine line) {
    final lines = [...state.lines];
    lines[index] = line;
    return lines;
  }
}
