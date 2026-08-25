import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_it/get_it.dart';
import 'package:manager/firebase_options.dart';
import 'package:manager/services/menu_image_processor.dart';
import 'package:plugin_core/plugin_core.dart';
import 'package:plugin_firebase/plugin_firebase.dart';

/// The domain-facing repositories resolved for the Manager app.
class AppDependencies {
  const AppDependencies({
    required this.authRepository,
    required this.menuImageProcessor,
    required this.menuRepository,
  });

  final AuthRepository authRepository;
  final MenuImageProcessor menuImageProcessor;
  final MenuRepository menuRepository;
}

/// Builds the Manager dependency graph. Called once from the entrypoint;
/// widgets never call `get_it` or Firebase singletons directly.
Future<AppDependencies> configureDependencies() async {
  final getIt = GetIt.instance;

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final authRepository = FirebaseAuthRepository(
    FirebaseAuthService(FirebaseAuth.instance),
  );

  final firestore = FirebaseFirestore.instance;
  const mapper = MenuItemMapper();
  final menuRepository = FirestoreMenuRepository(
    FirestoreMenuService(firestore, mapper),
    mapper,
  );
  const menuImageProcessor = MenuImageProcessor(compressJpegWithFlutter);

  getIt
    ..registerSingleton<AuthRepository>(authRepository)
    ..registerSingleton<MenuImageProcessor>(menuImageProcessor)
    ..registerSingleton<MenuRepository>(menuRepository);

  return AppDependencies(
    authRepository: getIt<AuthRepository>(),
    menuImageProcessor: getIt<MenuImageProcessor>(),
    menuRepository: getIt<MenuRepository>(),
  );
}
