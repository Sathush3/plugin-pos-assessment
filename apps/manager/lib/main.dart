import 'package:flutter/material.dart';
import 'package:manager/app/app.dart';
import 'package:manager/app/dependencies.dart';
import 'package:manager/ui/core/theme/theme_cubit.dart';
import 'package:manager/ui/core/theme/theme_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase is initialized and the repository graph is built here, once,
  // before the widget tree runs.
  final dependencies = await configureDependencies();
  // Resolve the persisted theme before runApp to avoid a wrong-theme flash.
  final themeCubit = await ThemeCubit.create(
    SharedPreferencesThemePreferences(SharedPreferencesAsync()),
  );
  runApp(
    ManagerApp(
      authRepository: dependencies.authRepository,
      menuImageProcessor: dependencies.menuImageProcessor,
      menuRepository: dependencies.menuRepository,
      themeCubit: themeCubit,
    ),
  );
}
