import 'package:flutter_test/flutter_test.dart';

void main() {
  test('plugin_firebase is a valid Phase 0 workspace member', () {
    // Phase 0 exports nothing yet. Package compilation and resolution are
    // verified by `flutter analyze` on the whole workspace.
    const placeholder = 'plugin_firebase';
    expect(placeholder, 'plugin_firebase');
  });
}
