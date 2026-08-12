import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:manager/app/app.dart';
import 'package:manager/ui/auth/startup_page.dart';
import 'package:manager/ui/core/theme/theme_cubit.dart';
import 'package:manager/ui/core/theme/theme_mode_enum.dart';

import 'fakes.dart';

void main() {
  testWidgets('ManagerApp boots without crashing', (tester) async {
    final themeCubit = ThemeCubit(FakeThemePreferences(), AppThemeMode.system);
    await tester.pumpWidget(
      ManagerApp(
        authRepository: FakeAuthRepository(),
        menuRepository: FakeMenuRepository(),
        themeCubit: themeCubit,
      ),
    );
    await tester.pump();

    // Credentials are not shown until the existing Firebase session resolves.
    expect(find.byType(StartupPage), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Sign In'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
