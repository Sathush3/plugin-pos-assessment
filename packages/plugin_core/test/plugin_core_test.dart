import 'package:plugin_core/plugin_core.dart';
import 'package:test/test.dart';

void main() {
  test('plugin_core exports the Phase 1 domain surface', () {
    // Compile-time proof that the public API resolves from the package
    // entrypoint: models, validation, and contracts.
    const item = MenuItem(
      id: 'item-1',
      name: 'Classic Burger',
      priceCents: 1299,
      category: 'Burgers',
      isAvailable: true,
    );
    const input = MenuItemInput(
      name: 'Classic Burger',
      priceCents: 1299,
      category: 'Burgers',
      isAvailable: true,
    );
    expect(item.name, input.name);
    expect(tryParseCents('12.99'), 1299);
    expect(const MenuItemValidator().validate(input).isValid, isTrue);
  });
}
