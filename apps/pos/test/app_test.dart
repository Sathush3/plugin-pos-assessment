import 'package:flutter_test/flutter_test.dart';

import 'package:pos/app.dart';

void main() {
  testWidgets('POS placeholder identifies PLUGIN POS', (tester) async {
    await tester.pumpWidget(const PosApp());

    expect(find.text('PLUGIN POS'), findsWidgets);
    expect(
      find.text('PLUGIN POS - Phase 0 scaffold. Menu coming soon.'),
      findsOneWidget,
    );
  });
}
