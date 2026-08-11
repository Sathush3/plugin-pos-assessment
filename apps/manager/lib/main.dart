import 'package:flutter/material.dart';

import 'package:manager/app/app.dart';
import 'package:manager/app/dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase is initialized and the repository graph is built here, once,
  // before the widget tree runs.
  final dependencies = await configureDependencies();
  runApp(
    ManagerApp(
      authRepository: dependencies.authRepository,
      menuRepository: dependencies.menuRepository,
    ),
  );
}
