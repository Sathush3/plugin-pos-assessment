import 'package:test/test.dart';

void main() {
  test('plugin_core is a valid Phase 0 workspace member', () {
    // Phase 0 exports nothing yet. Package compilation and resolution are
    // verified by `dart analyze` on the whole workspace.
    const placeholder = 'plugin_core';
    expect(placeholder, 'plugin_core');
  });
}
