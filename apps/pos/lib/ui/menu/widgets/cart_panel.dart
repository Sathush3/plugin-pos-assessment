import 'package:flutter/material.dart';

import 'package:pos/ui/cart/cart_state.dart';
import 'package:pos/ui/core/format_cents.dart';
import 'package:pos/ui/core/theme/app_colors.dart';

/// The current-order panel: title + item count, empty state, warning banner,
/// lines with quantity controls and remove, total, Clear Cart and Complete
/// Order. Renders [CartState]; all business state comes from the cubit.
class CartPanel extends StatelessWidget {
  const CartPanel({
    required this.state,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onClear,
    required this.onComplete,
    super.key,
  });

  final CartState state;
  final ValueChanged<String> onIncrement;
  final ValueChanged<String> onDecrement;
  final ValueChanged<String> onRemove;
  final VoidCallback onClear;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return ColoredBox(
      color: scheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  'Current Order',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(width: 8),
                Text(
                  state.isEmpty ? '' : '(${_itemCount()})',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
          if (state.hasInvalidLines) const _WarningBanner(),
          const Divider(height: 1),
          Expanded(
            child: state.isEmpty
                ? const _EmptyCart()
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: state.lines.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final line = state.lines[index];
                      return _CartLineTile(
                        name: line.itemSnapshot.name,
                        unitPriceCents: line.itemSnapshot.priceCents,
                        lineTotalCents: line.lineTotalCents,
                        quantity: line.quantity,
                        isDeleted: line.isDeleted,
                        isSoldOut:
                            !line.isDeleted && !line.itemSnapshot.isAvailable,
                        onIncrement: () => onIncrement(line.itemSnapshot.id),
                        onDecrement: () => onDecrement(line.itemSnapshot.id),
                        onRemove: () => onRemove(line.itemSnapshot.id),
                      );
                    },
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Text(
                      formatCents(state.totalCents),
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: state.canComplete ? onComplete : null,
                  child: const Text('Complete Order'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: state.isEmpty ? null : onClear,
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.error,
                  ),
                  child: const Text('Clear Cart'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _itemCount() => state.lines.fold(0, (sum, line) => sum + line.quantity);
}

class _WarningBanner extends StatelessWidget {
  const _WarningBanner();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    return Container(
      color: colors.warningContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: colors.warning,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Some items are unavailable. '
              'Remove them before completing the order.',
              style: TextStyle(color: colors.onWarningContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 40,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          const Text(
            'No items yet',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Select a menu item to start an order.',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({
    required this.name,
    required this.unitPriceCents,
    required this.lineTotalCents,
    required this.quantity,
    required this.isDeleted,
    required this.isSoldOut,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final String name;
  final int unitPriceCents;
  final int lineTotalCents;
  final int quantity;
  final bool isDeleted;
  final bool isSoldOut;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final invalid = isDeleted || isSoldOut;
    final invalidLabel = isDeleted ? 'Deleted' : 'Sold out';
    final invalidColor = scheme.error;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (invalid)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    invalidLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: invalidColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${formatCents(unitPriceCents)} each',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              IconButton(
                onPressed: onDecrement,
                icon: const Icon(Icons.remove_circle_outline),
                tooltip: 'Decrease quantity',
                visualDensity: VisualDensity.compact,
              ),
              Semantics(
                label: 'Quantity: $quantity',
                child: Text('$quantity'),
              ),
              IconButton(
                onPressed: invalid ? null : onIncrement,
                icon: const Icon(Icons.add_circle_outline),
                tooltip: 'Increase quantity',
                visualDensity: VisualDensity.compact,
              ),
              const Spacer(),
              Text(
                formatCents(lineTotalCents),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close),
                tooltip: 'Remove item',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
