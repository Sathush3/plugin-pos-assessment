import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:manager/app/app.dart';
import 'package:manager/ui/auth/login_page.dart';
import 'package:manager/ui/core/theme/theme_cubit.dart';
import 'package:manager/ui/core/theme/theme_mode_enum.dart';
import 'package:plugin_core/plugin_core.dart';

import '../fakes.dart';

void main() {
  GoRouter goRouterOf(WidgetTester tester) {
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    return materialApp.routerConfig! as GoRouter;
  }

  Widget app({
    required FakeAuthRepository authRepository,
    required FakeMenuRepository menuRepository,
  }) {
    return ManagerApp(
      authRepository: authRepository,
      menuRepository: menuRepository,
      themeCubit: ThemeCubit(FakeThemePreferences(), AppThemeMode.system),
    );
  }

  testWidgets('restored session goes from startup directly to menu', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    final menuRepository = FakeMenuRepository();

    await tester.pumpWidget(
      app(authRepository: authRepository, menuRepository: menuRepository),
    );
    await tester.pump();

    expect(goRouterOf(tester).state.matchedLocation, '/startup');
    expect(find.byType(LoginPage), findsNothing);
    expect(find.text('Sign In'), findsNothing);

    authRepository.emitUser(const AuthUser(id: 'uid-1'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(LoginPage), findsNothing);
    expect(find.text('Sign In'), findsNothing);

    menuRepository.emitMenu(const []);
    await tester.pump(const Duration(milliseconds: 100));
    expect(goRouterOf(tester).state.matchedLocation, '/menu');
    expect(find.text('No menu items yet.'), findsOneWidget);
  });

  testWidgets('signed-out user on a protected route redirects to /login', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    final menuRepository = FakeMenuRepository();

    await tester.pumpWidget(
      app(authRepository: authRepository, menuRepository: menuRepository),
    );
    // Let the initializing state resolve to signed out.
    authRepository.emitUser(null);
    await tester.pumpAndSettle();

    goRouterOf(tester).go('/menu');
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('authenticated user visiting /login redirects to /menu', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    final menuRepository = FakeMenuRepository();

    await tester.pumpWidget(
      app(authRepository: authRepository, menuRepository: menuRepository),
    );
    authRepository.emitUser(const AuthUser(id: 'uid-1'));
    await tester.pump(const Duration(milliseconds: 50));

    goRouterOf(tester).go('/login');
    await tester.pump(const Duration(milliseconds: 50));
    // The menu cubit is subscribed by now; emit the empty menu so the list
    // renders instead of the loading spinner.
    menuRepository.emitMenu(const []);
    await tester.pumpAndSettle();

    // Redirected away from the login screen.
    expect(find.text('Sign In'), findsNothing);
    expect(find.text('No menu items yet.'), findsOneWidget);
  });

  testWidgets('signing out returns to /login', (tester) async {
    final authRepository = FakeAuthRepository();
    final menuRepository = FakeMenuRepository();

    await tester.pumpWidget(
      app(authRepository: authRepository, menuRepository: menuRepository),
    );
    authRepository.emitUser(const AuthUser(id: 'uid-1'));
    menuRepository.emitMenu(const []);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    // Sign out via the repository stream.
    authRepository.emitUser(null);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    // Back on the login screen (route transition may briefly keep two
    // instances, so findsWidgets is used).
    expect(find.text('Sign In'), findsWidgets);
  });

  testWidgets('no redirect loop while initializing', (tester) async {
    final authRepository = FakeAuthRepository();
    final menuRepository = FakeMenuRepository();

    await tester.pumpWidget(
      app(authRepository: authRepository, menuRepository: menuRepository),
    );
    // Keep the auth stream silent so the cubit stays initializing.
    await tester.pump(const Duration(milliseconds: 100));

    // Protected navigation waits on startup until the session is known.
    goRouterOf(tester).go('/menu');
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(goRouterOf(tester).state.matchedLocation, '/startup');
    expect(find.byType(LoginPage), findsNothing);
  });
}
