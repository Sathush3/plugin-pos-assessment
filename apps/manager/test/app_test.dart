import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:manager/app/app.dart';

import 'fakes.dart';

void main() {
  testWidgets('ManagerApp boots without crashing', (tester) async {
    await tester.pumpWidget(
      ManagerApp(
        authRepository: FakeAuthRepository(),
        menuRepository: FakeMenuRepository(),
      ),
    );
    await tester.pump();

    // Credentials are not shown until the existing Firebase session resolves.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Sign In'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
