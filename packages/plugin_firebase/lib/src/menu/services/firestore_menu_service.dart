import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:plugin_core/plugin_core.dart';

import 'package:plugin_firebase/src/menu/mappers/menu_item_mapper.dart';
import 'package:plugin_firebase/src/menu/models/firestore_menu_document.dart';

/// Owns all Firestore access for the `menu_items` collection: paths,
/// snapshots, write maps, server timestamps, and Firebase exception context.
///
/// The repository layer depends on this service rather than on Firestore
/// directly, which keeps the repository unit-testable with a fake service.
class FirestoreMenuService {
  FirestoreMenuService(this._firestore, this._mapper);

  static const menuCollectionPath = 'menu_items';

  final FirebaseFirestore _firestore;
  final MenuItemMapper _mapper;

  CollectionReference<Map<String, dynamic>> get _menuCollection =>
      _firestore.collection(menuCollectionPath);

  /// Emits every complete `menu_items` snapshot. Real-time only: no polling.
  Stream<List<FirestoreMenuDocument>> watchMenu() {
    // Simple collection snapshot with no filters/ordering keeps the query
    // index-free; sorting happens client-side in the repository.
    return _menuCollection.snapshots().map(
      (snapshot) => [
        for (final doc in snapshot.docs)
          FirestoreMenuDocument(id: doc.id, data: doc.data()),
      ],
    );
  }

  /// Creates a menu item with server timestamps.
  Future<void> createMenuItem(MenuItemInput input) async {
    await _menuCollection.add({
      ..._mapper.toWriteMap(input),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Updates a menu item while preserving its existing image when no
  /// replacement bytes are supplied. A byte replacement removes the legacy
  /// URL so new data has one authoritative image representation.
  Future<void> updateMenuItem({
    required String id,
    required MenuItemInput input,
  }) async {
    final data = _mapper.toWriteMap(input);
    if (input.imageBytes != null) {
      data['imageUrl'] = FieldValue.delete();
    }
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _menuCollection.doc(id).update(data);
  }

  /// Toggles availability, refreshing `updatedAt`.
  Future<void> setAvailability({
    required String id,
    required bool isAvailable,
  }) async {
    await _menuCollection.doc(id).update({
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Physically deletes a document; no soft deletion.
  Future<void> deleteMenuItem(String id) async {
    await _menuCollection.doc(id).delete();
  }
}
