import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:manager/services/menu_image_processor.dart';
import 'package:manager/ui/auth/auth_cubit.dart';
import 'package:manager/ui/auth/auth_state.dart';
import 'package:manager/ui/auth/login_page.dart';
import 'package:manager/ui/auth/startup_page.dart';
import 'package:manager/ui/menu/manager_menu_page.dart';
import 'package:manager/ui/menu/menu_editor_cubit.dart';
import 'package:manager/ui/menu/menu_editor_page.dart';
import 'package:plugin_core/plugin_core.dart';

/// Builds the Manager router with auth-aware redirects.
///
/// The router reads the current [AuthCubit] state for redirect decisions and
/// refreshes whenever the auth state changes, so signed-out users can never
/// reach protected routes and authenticated users skip the login screen.
/// No second Firebase subscription is created here; the cubit owns the only
/// one.
GoRouter buildRouter(
  AuthCubit authCubit,
  MenuRepository menuRepository, {
  MenuImageProcessor imageProcessor = const MenuImageProcessor(
    compressJpegWithFlutter,
  ),
}) {
  return GoRouter(
    initialLocation: StartupPage.route,
    refreshListenable: authCubit,
    redirect: (context, state) {
      final authState = authCubit.state;
      final isInitializing = authState is AuthInitializing;
      final isSignedIn = authState is AuthAuthenticated;

      if (isInitializing) {
        return state.matchedLocation == StartupPage.route
            ? null
            : StartupPage.route;
      }

      final loggingIn = state.matchedLocation == LoginPage.route;
      if (!isSignedIn) {
        return loggingIn ? null : LoginPage.route;
      }
      if (loggingIn || state.matchedLocation == StartupPage.route) {
        return ManagerMenuPage.route;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: StartupPage.route,
        builder: (context, state) => const StartupPage(),
      ),
      GoRoute(
        path: LoginPage.route,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: ManagerMenuPage.route,
        builder: (context, state) => const ManagerMenuPage(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => BlocProvider(
              create: (context) => MenuEditorCubit(
                menuRepository,
                imageProcessor: imageProcessor,
              ),
              child: const MenuEditorPage(),
            ),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (context, state) => BlocProvider(
              create: (context) => MenuEditorCubit(
                menuRepository,
                imageProcessor: imageProcessor,
              ),
              child: MenuEditorPage(itemId: state.pathParameters['id']),
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.uri}')),
    ),
  );
}
