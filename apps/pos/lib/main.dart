import 'package:flutter/material.dart';

import 'package:pos/app/app.dart';
import 'package:pos/app/dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase is initialized and the dependency graph registered here, once,
  // before the app tree runs.
  final menuRepository = await configureDependencies();
  runApp(PosApp(menuRepository: menuRepository));
}
