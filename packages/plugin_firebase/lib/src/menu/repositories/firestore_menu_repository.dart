import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:plugin_core/plugin_core.dart';

import 'package:plugin_firebase/src/menu/mappers/menu_item_mapper.dart';
import 'package:plugin_firebase/src/menu/services/firestore_menu_service.dart';

/// [MenuRepository] implementation backed by Firestore.
///
/// All Firebase SDK types stay inside this layer; anything crossing the
/// repository boundary is a domain type or a [MenuRepositoryException].
class FirestoreMenuRepository implements MenuRepository {
  FirestoreMenuRepository(this._service, this._mapper);

  final FirestoreMenuService _service;
  final MenuItemMapper _mapper;

  /// Emits the live menu sorted client-side by category, then name (both
  /// case-insensitive), then ID as a deterministic final tie-breaker.
  ///
  /// Stream and mapping errors are translated to [MenuRepositoryException];
  /// malformed documents surface as errors rather than being skipped.
  @override
  Stream<List<MenuItem>> watchMenu() {
    return _service
        .watchMenu()
        .map((documents) {
          final items = <MenuItem>[];
          for (final document in documents) {
            try {
              items.add(_mapper.toMenuItem(document));
            } on MenuMappingException catch (error) {
              throw MenuRepositoryException(
                'A menu document could not be read.',
                cause: error,
              );
            }
          }
          _sortItems(items);
          return items;
        })
        .handleError((Object error) {
          if (error is MenuRepositoryException) {
            throw error;
          }
          throw MenuRepositoryException(
            'Unable to load the menu.',
            cause: error,
          );
        });
  }

  @override
  Future<void> createMenuItem(MenuItemInput input) async {
    try {
      await _service.createMenuItem(input);
    } on FirebaseException catch (error) {
      throw _writeException(error, 'Could not create this item.');
    }
  }

  @override
  Future<void> updateMenuItem({
    required String id,
    required MenuItemInput input,
  }) async {
    try {
      await _service.updateMenuItem(id: id, input: input);
    } on FirebaseException catch (error) {
      throw _writeException(error, 'Could not update this item.');
    }
  }

  @override
  Future<void> deleteMenuItem(String id) async {
    try {
      await _service.deleteMenuItem(id);
    } on FirebaseException catch (error) {
      throw _writeException(error, 'Could not delete this item.');
    }
  }

  @override
  Future<void> setAvailability({
    required String id,
    required bool isAvailable,
  }) async {
    try {
      await _service.setAvailability(id: id, isAvailable: isAvailable);
    } on FirebaseException catch (error) {
      throw _writeException(error, 'Could not update this item.');
    }
  }

  MenuRepositoryException _writeException(
    FirebaseException error,
    String fallbackMessage,
  ) {
    if (error.code == 'permission-denied' || error.code == 'unauthenticated') {
      return MenuRepositoryException(
        'You do not have permission to manage menu items.',
        reason: MenuFailureReason.permissionDenied,
        cause: error,
      );
    }
    return MenuRepositoryException(fallbackMessage, cause: error);
  }

  void _sortItems(List<MenuItem> items) {
    int compareCategory(MenuItem a, MenuItem b) {
      final byCategory = a.category.toLowerCase().compareTo(
        b.category.toLowerCase(),
      );
      if (byCategory != 0) {
        return byCategory;
      }
      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      if (byName != 0) {
        return byName;
      }
      return a.id.compareTo(b.id);
    }

    items.sort(compareCategory);
  }
}
