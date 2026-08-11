import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_it/get_it.dart';
import 'package:plugin_core/plugin_core.dart';
import 'package:plugin_firebase/plugin_firebase.dart';

import 'package:pos/firebase_options.dart';

/// Registers the POS dependency graph and returns its domain-facing root.
/// Called once from the app entrypoint before the widget tree runs; widgets
/// never call `get_it` or Firebase singletons directly.
Future<MenuRepository> configureDependencies() async {
  final getIt = GetIt.instance;

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final firestore = FirebaseFirestore.instance;
  const mapper = MenuItemMapper();
  final menuRepository = FirestoreMenuRepository(
    FirestoreMenuService(firestore, mapper),
    mapper,
  );

  getIt.registerSingleton<MenuRepository>(menuRepository);
  return getIt<MenuRepository>();
}
