import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plugin_core/plugin_core.dart';

import 'package:pos/ui/cart/cart_cubit.dart';
import 'package:pos/ui/core/theme/app_theme.dart';
import 'package:pos/ui/core/theme/theme_cubit.dart';
import 'package:pos/ui/core/theme/theme_mode_enum.dart';
import 'package:pos/ui/menu/menu_cubit.dart';
import 'package:pos/ui/menu/menu_page.dart';

/// Root widget for the PLUGIN POS app.
///
/// Provides the menu, cart, and theme state to the ordering interface.
class PosApp extends StatelessWidget {
  const PosApp({
    required this.menuRepository,
    required this.themeCubit,
    super.key,
  });

  final MenuRepository menuRepository;
  final PosThemeCubit themeCubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PosThemeCubit>.value(
      value: themeCubit,
      child: BlocBuilder<PosThemeCubit, AppThemeMode>(
        builder: (context, mode) => MaterialApp(
          title: 'Plugin POS',
          theme: PosTheme.light(),
          darkTheme: PosTheme.dark(),
          themeMode: mode.materialMode,
          debugShowCheckedModeBanner: false,
          home: MultiBlocProvider(
            providers: [
              BlocProvider<MenuCubit>(
                create: (context) => MenuCubit(menuRepository),
              ),
              BlocProvider<CartCubit>(
                create: (context) => CartCubit(),
              ),
            ],
            child: const MenuPage(),
          ),
        ),
      ),
    );
  }
}
