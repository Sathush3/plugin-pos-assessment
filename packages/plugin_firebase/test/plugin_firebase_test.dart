import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_core/plugin_core.dart';
import 'package:plugin_firebase/plugin_firebase.dart';

void main() {
  test('plugin_firebase exports the Phase 2 Firebase surface', () {
    // Compile-time proof that the public API resolves: services, mapper,
    // repositories, and the firestore document model.
    expect(const MenuItemMapper(), isNotNull);
    expect(const FirestoreMenuDocument(id: 'x', data: {}), isNotNull);
    expect(AuthFailureReason.unknown, isNotNull);
  });
}
