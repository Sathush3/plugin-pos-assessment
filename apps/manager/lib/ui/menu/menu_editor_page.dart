import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:manager/services/menu_image_picker.dart';
import 'package:manager/ui/menu/manager_menu_cubit.dart';
import 'package:manager/ui/menu/manager_menu_state.dart';
import 'package:manager/ui/menu/menu_editor_cubit.dart';
import 'package:manager/ui/menu/menu_editor_state.dart';
import 'package:plugin_core/plugin_core.dart';

/// Shared create/edit item form. Create mode starts blank; edit mode
/// initializes once from the live menu item matching [itemId] and shows a
/// Delete Item action.
class MenuEditorPage extends StatefulWidget {
  const MenuEditorPage({
    this.itemId,
    this.imagePicker = pickMenuImageFromGallery,
    super.key,
  });

  /// Present in edit mode (`/menu/:id/edit`); null in create mode (`/menu/new`).
  final String? itemId;
  final MenuImagePicker imagePicker;

  @override
  State<MenuEditorPage> createState() => _MenuEditorPageState();
}

class _MenuEditorPageState extends State<MenuEditorPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _categoryController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _isAvailable = true;
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menuCubit = context.watch<ManagerMenuCubit>();
    final menuState = menuCubit.state;

    // Edit mode: resolve the item from the live menu by ID. If the menu is
    // still loading, show a loading state. If the ID is absent from a loaded
    // menu, show a safe "not found" state.
    if (widget.itemId != null) {
      if (menuState is ManagerMenuLoading) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }
      if (menuState is ManagerMenuFailure) {
        return Scaffold(
          appBar: AppBar(title: const Text('Edit Item')),
          body: const Center(child: Text('Unable to load the menu.')),
        );
      }
      final item = (menuState as ManagerMenuLoaded).items
          .where((candidate) => candidate.id == widget.itemId)
          .firstOrNull;
      if (item == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Edit Item')),
          body: const Center(child: Text('Item not found.')),
        );
      }
      if (!_initialized) {
        _initialized = true;
        _nameController.text = item.name;
        _priceController.text = _centsToPriceText(item.priceCents);
        _categoryController.text = item.category;
        _imageUrlController.text = item.imageUrl ?? '';
        _isAvailable = item.isAvailable;
      }
    }

    final isEditing = widget.itemId != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Item' : 'Create Item')),
      body: SafeArea(
        child: BlocBuilder<MenuEditorCubit, MenuEditorState>(
          builder: (context, state) {
            final submitting = state is MenuEditorSubmitting;
            final processingImage = state is MenuEditorImageProcessing;
            final busy = submitting || processingImage;
            final fieldErrors = state is MenuEditorIdle
                ? state.fieldErrors
                : const MenuEditorFieldErrors();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nameController,
                    enabled: !busy,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Name',
                      errorText: fieldErrors.name,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _priceController,
                    enabled: !busy,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Price (USD)',
                      errorText: fieldErrors.price,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _categoryController,
                    enabled: !busy,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      errorText: fieldErrors.category,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isEditing)
                    TextField(
                      controller: _imageUrlController,
                      enabled: !busy,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => unawaited(_submit()),
                      decoration: InputDecoration(
                        labelText: 'Image URL (optional)',
                        errorText: fieldErrors.imageUrl,
                      ),
                    )
                  else
                    _CreateImagePicker(
                      imageBytes: state.selectedImageBytes,
                      error: state.imageError,
                      processing: processingImage,
                      enabled: !busy,
                      onSelect: () => unawaited(
                        context.read<MenuEditorCubit>().selectImage(
                          widget.imagePicker,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Available'),
                    subtitle: Text(_isAvailable ? 'In stock' : 'Sold out'),
                    value: _isAvailable,
                    onChanged: busy
                        ? null
                        : (value) => setState(() => _isAvailable = value),
                  ),
                  if (state is MenuEditorFailure) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 18,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.message,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: busy ? null : () => unawaited(_submit()),
                    child: submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isEditing ? 'Save Changes' : 'Create Item'),
                  ),
                  if (isEditing) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => unawaited(_confirmDelete()),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      child: const Text('Delete Item'),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final editorCubit = context.read<MenuEditorCubit>();
    final priceCents = tryParseCents(_priceController.text);

    final input = MenuItemInput(
      name: _nameController.text,
      priceCents: priceCents ?? 0,
      category: _categoryController.text,
      isAvailable: _isAvailable,
      imageBytes: editorCubit.state.selectedImageBytes,
      imageUrl: _trimmedImageUrl(),
    );

    final validation = const MenuItemValidator().validate(input);
    if (!validation.isValid || priceCents == null) {
      context.read<MenuEditorCubit>().validate(input, priceCents);
      return;
    }

    final normalized = MenuItemInput(
      name: input.name.trim(),
      priceCents: priceCents,
      category: input.category.trim(),
      isAvailable: input.isAvailable,
      imageBytes: input.imageBytes,
      imageUrl: _trimmedImageUrl(),
    );

    final isEditing = widget.itemId != null;
    final ok = isEditing
        ? await editorCubit.update(widget.itemId!, normalized)
        : await editorCubit.create(normalized);
    if (!mounted) {
      return;
    }
    if (ok) {
      _showFeedback(
        context,
        isEditing ? 'Changes saved.' : 'Menu item created.',
      );
      context.go('/menu');
    }
  }

  String? _trimmedImageUrl() {
    final value = _imageUrlController.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _confirmDelete() async {
    final name = _nameController.text.trim();
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $name?'),
        content: const Text(
          'This removes it from the live menu.\n'
          'POS devices will update immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final editorCubit = context.read<MenuEditorCubit>();
    final ok = await editorCubit.delete(widget.itemId!);
    if (!mounted) {
      return;
    }
    if (ok) {
      _showFeedback(context, 'Menu item deleted.');
      context.go('/menu');
    }
  }

  void _showFeedback(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _centsToPriceText(int cents) {
    final whole = cents ~/ 100;
    final fraction = cents % 100;
    final fractionText = fraction.toString().padLeft(2, '0');
    return '$whole.$fractionText';
  }
}

class _CreateImagePicker extends StatelessWidget {
  const _CreateImagePicker({
    required this.imageBytes,
    required this.error,
    required this.processing,
    required this.enabled,
    required this.onSelect,
  });

  final Uint8List? imageBytes;
  final String? error;
  final bool processing;
  final bool enabled;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final bytes = imageBytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (bytes != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              bytes,
              key: const Key('selected-menu-image-preview'),
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const SizedBox(
                height: 160,
                child: Center(child: Icon(Icons.broken_image_outlined)),
              ),
            ),
          ),
        if (bytes != null) const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: enabled && !processing ? onSelect : null,
          icon: processing
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_photo_alternate_outlined),
          label: Text(bytes == null ? 'Choose image' : 'Choose another image'),
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}
