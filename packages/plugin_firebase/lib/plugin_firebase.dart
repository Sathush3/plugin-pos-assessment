/// Flutter package implementing the shared `plugin_core` repository contracts
/// against Firebase (Firestore and Auth).
///
/// Provides services, mappers, and repository implementations. Firebase
/// configuration stays in each application and is supplied during startup.
library;

export 'src/auth/repositories/firebase_auth_repository.dart';
export 'src/auth/services/firebase_auth_service.dart';
export 'src/config/firebase_bootstrap.dart';
export 'src/menu/mappers/menu_item_mapper.dart';
export 'src/menu/models/firestore_menu_document.dart';
export 'src/menu/repositories/firestore_menu_repository.dart';
export 'src/menu/services/firestore_menu_service.dart';
