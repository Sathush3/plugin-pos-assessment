/// Pure Dart shared domain for the Plug-In Promotions POS system.
///
/// Phase 1: shared menu domain (models, validation, price parsing, repository
/// contracts) and the auth contract. This package intentionally has no Flutter
/// or Firebase dependencies.
library;

export 'src/auth/models/auth_user.dart';
export 'src/auth/repositories/auth_repository.dart';
export 'src/menu/models/menu_item.dart';
export 'src/menu/models/menu_item_input.dart';
export 'src/menu/repositories/menu_repository.dart';
export 'src/menu/validation/menu_item_validator.dart';
export 'src/menu/validation/price_parser.dart';
