import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:manager/ui/auth/auth_cubit.dart';
import 'package:manager/ui/core/format_cents.dart';
import 'package:manager/ui/menu/manager_menu_cubit.dart';
import 'package:manager/ui/menu/manager_menu_state.dart';
import 'package:plugin_core/plugin_core.dart';

/// Phone-oriented live menu management screen: list rows with availability
/// toggles, create/edit navigation, and one-shot operation feedback.
class ManagerMenuPage extends StatelessWidget {
  const ManagerMenuPage({super.key});

  static const route = '/menu';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PLUGIN POS Manager'),
        actions: [
          IconButton(
            onPressed: () => context.read<AuthCubit>().signOut(),
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/menu/new'),
        tooltip: 'Create item',
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<ManagerMenuCubit, ManagerMenuState>(
        builder: (context, state) {
          return switch (state) {
            ManagerMenuLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            ManagerMenuFailure() => _FailureView(
              onRetry: () =>
                  unawaited(context.read<ManagerMenuCubit>().retry()),
            ),
            ManagerMenuLoaded() => _MenuList(
              state: state,
              onToggle: (id) =>
                  context.read<ManagerMenuCubit>().toggleAvailability(id),
              onEdit: (id) => context.push('/menu/$id/edit'),
            ),
          };
        },
      ),
    );
  }
}

class _MenuList extends StatefulWidget {
  const _MenuList({
    required this.state,
    required this.onToggle,
    required this.onEdit,
  });

  final ManagerMenuLoaded state;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onEdit;

  @override
  State<_MenuList> createState() => _MenuListState();
}

class _MenuListState extends State<_MenuList> {
  String? _lastShownMessage;

  @override
  Widget build(BuildContext context) {
    final message = widget.state.message;
    if (message != null && message != _lastShownMessage) {
      _lastShownMessage = message;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        context.read<ManagerMenuCubit>().clearFeedback();
      });
    }

    if (widget.state.isEmpty) {
      return _EmptyView(
        onCreate: () => context.push('/menu/new'),
      );
    }

    final pendingIds = widget.state.pendingAvailabilityIds;
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: widget.state.items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = widget.state.items[index];
        return _MenuRow(
          item: item,
          isPending: pendingIds.contains(item.id),
          onToggle: () => widget.onToggle(item.id),
          onEdit: () => widget.onEdit(item.id),
        );
      },
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.item,
    required this.isPending,
    required this.onToggle,
    required this.onEdit,
  });

  final MenuItem item;
  final bool isPending;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final available = item.isAvailable;
    final statusColor = available ? Colors.green : Colors.red;

    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _Thumbnail(imageUrl: item.imageUrl),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatCents(item.priceCents),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        available
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        size: 14,
                        color: statusColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        available ? 'Available' : 'Sold out',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isPending)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              Switch(
                value: available,
                onChanged: (_) => onToggle(),
              ),
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit item',
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: 56,
      height: 56,
      color: scheme.surfaceContainerHighest,
      child: Icon(Icons.restaurant_menu, color: scheme.onSurfaceVariant),
    );
    if (imageUrl == null || imageUrl!.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: placeholder,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        imageUrl!,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : placeholder,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.menu_book_outlined, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('No menu items yet.'),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text('Create Item'),
          ),
        ],
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          const Text('Unable to load the menu.'),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
