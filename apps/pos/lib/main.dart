import 'package:flutter/material.dart';
import 'package:pos/app/app.dart';
import 'package:pos/app/dependencies.dart';
import 'package:pos/ui/core/theme/theme_cubit.dart';
import 'package:pos/ui/core/theme/theme_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase is initialized and the dependency graph registered here, once,
  // before the app tree runs.
  final menuRepository = await configureDependencies();
  // Resolve the persisted theme before runApp to avoid a wrong-theme flash.
  final themeCubit = await PosThemeCubit.create(
    SharedPreferencesThemePreferences(SharedPreferencesAsync()),
  );
  runApp(PosApp(menuRepository: menuRepository, themeCubit: themeCubit));
}
