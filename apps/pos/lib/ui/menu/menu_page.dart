import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plugin_core/plugin_core.dart';

import 'package:pos/ui/cart/cart_cubit.dart';
import 'package:pos/ui/cart/cart_state.dart';
import 'package:pos/ui/core/format_cents.dart';
import 'package:pos/ui/menu/menu_cubit.dart';
import 'package:pos/ui/menu/widgets/cart_panel.dart';
import 'package:pos/ui/menu/widgets/category_rail.dart';
import 'package:pos/ui/menu/widgets/menu_item_card.dart';
import 'package:pos/ui/menu/widgets/pos_header.dart';

/// The POS home page: header, category filter, menu grid, and current-order
/// panel. Reconciles every complete menu snapshot into the cart and drives
/// order completion (local only, no Firestore write).
class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    return BlocListener<MenuCubit, MenuState>(
      listenWhen: (previous, current) => current is MenuLoaded,
      listener: (context, state) {
        if (state is MenuLoaded) {
          context.read<CartCubit>().reconcile(state.items);
        }
      },
      child: Scaffold(
        body: BlocBuilder<MenuCubit, MenuState>(
          builder: (context, menuState) {
            return switch (menuState) {
              MenuLoading() => const _LoadingView(),
              MenuInitial() => const _LoadingView(),
              MenuFailure() => _FailureView(
                onRetry: () => unawaited(context.read<MenuCubit>().retry()),
              ),
              MenuLoaded() => _LoadedView(
                menuState: menuState,
                selectedCategory: _selectedCategory,
                onCategorySelected: (category) {
                  setState(() => _selectedCategory = category);
                },
              ),
            };
          },
        ),
      ),
    );
  }
}

class _LoadedView extends StatelessWidget {
  const _LoadedView({
    required this.menuState,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final MenuLoaded menuState;
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final categories = _distinctCategories(menuState.items);
    // If the selected category no longer exists, safely return to All.
    final effectiveCategory =
        (selectedCategory != null && categories.contains(selectedCategory))
        ? selectedCategory
        : null;

    final filtered = effectiveCategory == null
        ? menuState.items
        : menuState.items
              .where((item) => item.category == effectiveCategory)
              .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        return Column(
          children: [
            const PosHeader(status: MenuLoaded([])),
            Expanded(
              child: wide
                  ? Row(
                      children: [
                        CategoryRail(
                          categories: categories,
                          selected: effectiveCategory,
                          onSelected: onCategorySelected,
                        ),
                        Expanded(
                          child: _MenuGrid(
                            items: filtered,
                            quantitiesById: context
                                .watch<CartCubit>()
                                .state
                                .quantitiesById,
                            emptyMessage: effectiveCategory == null
                                ? 'The menu is empty.'
                                : 'No items in this category.',
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth * 0.33,
                          child: _CartPanelBoundary(),
                        ),
                      ],
                    )
                  : _NarrowView(
                      categories: categories,
                      selectedCategory: effectiveCategory,
                      onCategorySelected: onCategorySelected,
                      items: filtered,
                    ),
            ),
          ],
        );
      },
    );
  }

  List<String> _distinctCategories(List<MenuItem> items) {
    final seen = <String>{};
    final result = <String>[];
    for (final item in items) {
      if (seen.add(item.category)) {
        result.add(item.category);
      }
    }
    return result;
  }
}

class _MenuGrid extends StatelessWidget {
  const _MenuGrid({
    required this.items,
    required this.quantitiesById,
    required this.emptyMessage,
  });

  final List<MenuItem> items;
  final Map<String, int> quantitiesById;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(child: Text(emptyMessage));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 380,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final cartCubit = context.read<CartCubit>();
        return MenuItemCard(
          item: item,
          quantity: quantitiesById[item.id] ?? 0,
          onAdd: () => cartCubit.addItem(item),
          onIncrement: () => cartCubit.increment(item.id),
          onDecrement: () => cartCubit.decrement(item.id),
        );
      },
    );
  }
}

class _CartPanelBoundary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cartCubit = context.watch<CartCubit>();
    return CartPanel(
      state: cartCubit.state,
      onIncrement: cartCubit.increment,
      onDecrement: cartCubit.decrement,
      onRemove: cartCubit.remove,
      onClear: cartCubit.clear,
      onComplete: () => _confirmComplete(context),
    );
  }
}

class _NarrowView extends StatelessWidget {
  const _NarrowView({
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.items,
  });

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;
  final List<MenuItem> items;

  @override
  Widget build(BuildContext context) {
    final cartCubit = context.watch<CartCubit>();
    final itemCount = cartCubit.state.lines.fold(
      0,
      (sum, line) => sum + line.quantity,
    );
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: [
              _Chip(
                label: 'All',
                selected: selectedCategory == null,
                onTap: () => onCategorySelected(null),
              ),
              for (final category in categories)
                _Chip(
                  label: category,
                  selected: selectedCategory == category,
                  onTap: () => onCategorySelected(category),
                ),
            ],
          ),
        ),
        Expanded(
          child: _MenuGrid(
            items: items,
            quantitiesById: cartCubit.state.quantitiesById,
            emptyMessage: selectedCategory == null
                ? 'The menu is empty.'
                : 'No items in this category.',
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _openCartSheet(context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shopping_cart_outlined, size: 18),
                      const SizedBox(width: 8),
                      Text('Cart ($itemCount)'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openCartSheet(BuildContext context) {
    final cartCubit = context.read<CartCubit>();
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) => BlocProvider.value(
          value: cartCubit,
          child: FractionallySizedBox(
            heightFactor: 0.8,
            child: _CartPanelBoundary(),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        PosHeader(status: MenuLoading()),
        Expanded(
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const PosHeader(status: MenuFailure('')),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_outlined,
                  size: 48,
                  color: Colors.red,
                ),
                const SizedBox(height: 12),
                const Text('Unable to load the menu.'),
                const SizedBox(height: 4),
                const Text('Please try again.'),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> _confirmComplete(BuildContext context) async {
  final cartCubit = context.read<CartCubit>();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => BlocProvider.value(
      value: cartCubit,
      child: const _CompleteOrderDialog(),
    ),
  );
  if (confirmed != true || !context.mounted) {
    return;
  }
  final currentCart = cartCubit.state;
  if (!currentCart.canComplete) {
    return;
  }
  final totalText = formatCents(currentCart.totalCents);
  cartCubit.clear();
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Order complete'),
      content: Text('Total $totalText. The cart has been cleared.'),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

class _CompleteOrderDialog extends StatelessWidget {
  const _CompleteOrderDialog();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        return AlertDialog(
          title: const Text('Complete order?'),
          content: Text('Total: ${formatCents(state.totalCents)}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: state.canComplete
                  ? () => Navigator.of(context).pop(true)
                  : null,
              child: const Text('Complete'),
            ),
          ],
        );
      },
    );
  }
}
