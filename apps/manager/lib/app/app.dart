import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:manager/app/router.dart';
import 'package:manager/ui/auth/auth_cubit.dart';
import 'package:manager/ui/menu/manager_menu_cubit.dart';
import 'package:plugin_core/plugin_core.dart';

/// Root widget for the PLUGIN POS Manager app.
/// Repositories are injected from the composition root; cubits are created and
/// owned here via [BlocProvider]. The router reads auth state through the
/// [AuthCubit] for redirects.
class ManagerApp extends StatefulWidget {
  const ManagerApp({
    required this.authRepository,
    required this.menuRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final MenuRepository menuRepository;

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
    _router = buildRouter(_authCubit, widget.menuRepository);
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
        BlocProvider<AuthCubit>.value(value: _authCubit),
        BlocProvider<ManagerMenuCubit>(
          create: (context) => ManagerMenuCubit(widget.menuRepository),
        ),
      ],
      child: MaterialApp.router(
        title: 'PLUGIN POS Manager',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00BCD4)),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
