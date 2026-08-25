import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:manager/app/router.dart';
import 'package:manager/services/menu_image_processor.dart';
import 'package:manager/ui/auth/auth_cubit.dart';
import 'package:manager/ui/core/theme/app_theme.dart';
import 'package:manager/ui/core/theme/theme_cubit.dart';
import 'package:manager/ui/core/theme/theme_mode_enum.dart';
import 'package:manager/ui/menu/manager_menu_cubit.dart';
import 'package:plugin_core/plugin_core.dart';

/// Root widget for the PLUGIN POS Manager app.
///
/// Provides the application repositories and state to the router and widget
/// tree.
class ManagerApp extends StatefulWidget {
  const ManagerApp({
    required this.authRepository,
    required this.menuRepository,
    required this.themeCubit,
    this.menuImageProcessor = const MenuImageProcessor(
      compressJpegWithFlutter,
    ),
    super.key,
  });

  final AuthRepository authRepository;
  final MenuRepository menuRepository;
  final MenuImageProcessor menuImageProcessor;
  final ThemeCubit themeCubit;

  @override
  State<ManagerApp> createState() => _ManagerAppState();
}

class _ManagerAppState extends State<ManagerApp> {
  late final AuthCubit _authCubit;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authCubit = AuthCubit(widget.authRepository);
    _router = buildRouter(
      _authCubit,
      widget.menuRepository,
      imageProcessor: widget.menuImageProcessor,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    unawaited(_authCubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: widget.themeCubit),
        BlocProvider<AuthCubit>.value(value: _authCubit),
        BlocProvider<ManagerMenuCubit>(
          create: (context) => ManagerMenuCubit(widget.menuRepository),
        ),
      ],
      child: BlocBuilder<ThemeCubit, AppThemeMode>(
        builder: (context, mode) => MaterialApp.router(
          title: 'Plugin Manager',
          theme: ManagerTheme.light(),
          darkTheme: ManagerTheme.dark(),
          themeMode: mode.materialMode,
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
        ),
      ),
    );
  }
}
