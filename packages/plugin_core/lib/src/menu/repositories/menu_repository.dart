import 'package:plugin_core/src/menu/models/menu_item.dart';
import 'package:plugin_core/src/menu/models/menu_item_input.dart';

/// Domain-facing contract for menu data, implemented later by the Firebase
/// package. The domain depends only on this contract — never on Firestore.
abstract interface class MenuRepository {
  /// Emits the complete live menu; the POS reconciles against every snapshot.
  Stream<List<MenuItem>> watchMenu();

  Future<void> createMenuItem(MenuItemInput input);

  Future<void> updateMenuItem({
    required String id,
    required MenuItemInput input,
  });

  Future<void> deleteMenuItem(String id);

  Future<void> setAvailability({
    required String id,
    required bool isAvailable,
  });
}
