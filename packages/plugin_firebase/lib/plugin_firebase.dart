/// Flutter package implementing the shared `plugin_core` repository contracts
/// against Firebase (Firestore and Auth).
///
/// Phase 2: local Firebase foundation — services, mappers, and repository
/// implementations. No Firebase configuration is bundled; applications must
/// provide generated Firebase options (e.g. via FlutterFire CLI) at startup.
library;

export 'src/auth/repositories/firebase_auth_repository.dart';
export 'src/auth/services/firebase_auth_service.dart';
export 'src/menu/mappers/menu_item_mapper.dart';
export 'src/menu/models/firestore_menu_document.dart';
export 'src/menu/repositories/firestore_menu_repository.dart';
export 'src/menu/services/firestore_menu_service.dart';
