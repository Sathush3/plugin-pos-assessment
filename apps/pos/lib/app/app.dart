import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plugin_core/plugin_core.dart';

import 'package:pos/ui/cart/cart_cubit.dart';
import 'package:pos/ui/menu/menu_cubit.dart';
import 'package:pos/ui/menu/menu_page.dart';

/// Root widget for the PLUGIN POS app.
///
/// Dependencies were resolved in `configureDependencies`; this widget only
/// wires cubits into the tree through [BlocProvider].
class PosApp extends StatelessWidget {
  const PosApp({required this.menuRepository, super.key});

  final MenuRepository menuRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PLUGIN POS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00BCD4)),
        useMaterial3: true,
      ),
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
    );
  }
}
