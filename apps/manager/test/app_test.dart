import 'package:flutter_test/flutter_test.dart';

import 'package:manager/app.dart';

void main() {
  testWidgets('Manager placeholder identifies PLUGIN POS Manager',
      (tester) async {
    await tester.pumpWidget(const ManagerApp());

    expect(find.text('PLUGIN POS Manager'), findsWidgets);
    expect(
      find.text('PLUGIN POS Manager - Phase 0 scaffold. Login coming soon.'),
      findsOneWidget,
    );
  });
}
