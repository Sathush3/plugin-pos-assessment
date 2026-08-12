import 'package:flutter_test/flutter_test.dart';
import 'package:manager/ui/menu/menu_editor_cubit.dart';
import 'package:manager/ui/menu/menu_editor_state.dart';
import 'package:plugin_core/plugin_core.dart';

import '../../fakes.dart';

void main() {
  group('MenuEditorCubit', () {
    MenuItemInput validInput() => const MenuItemInput(
      name: 'Lemonade',
      priceCents: 299,
      category: 'Drinks',
      isAvailable: true,
      imageUrl: 'https://example.com/lemonade.jpg',
    );

    test('valid create produces a normalized MenuItemInput', () async {
      final repository = FakeMenuRepository();
      final cubit = MenuEditorCubit(repository);

      final ok = await cubit.create(validInput());
      expect(ok, isTrue);
      expect(repository.created.length, 1);
      expect(repository.created.single.name, 'Lemonade');
      expect(repository.created.single.priceCents, 299);
      await cubit.close();
    });

    test('edit calls update with the correct ID', () async {
      final repository = FakeMenuRepository();
      final cubit = MenuEditorCubit(repository);

      final ok = await cubit.update('item-9', validInput());
      expect(ok, isTrue);
      expect(repository.updated.single.id, 'item-9');
      expect(repository.updated.single.input.name, 'Lemonade');
      await cubit.close();
    });

    test(
      'validation rejects bad input without touching the repository',
      () async {
        final repository = FakeMenuRepository();
        final cubit = MenuEditorCubit(repository);

        final state =
            (cubit..validate(
                      const MenuItemInput(
                        name: '   ',
                        priceCents: 0,
                        category: '',
                        isAvailable: true,
                        imageUrl: 'not a url',
                      ),
                      0,
                    ))
                    .state
                as MenuEditorIdle;
        expect(state.fieldErrors.name, isNotNull);
        expect(state.fieldErrors.price, isNotNull);
        expect(state.fieldErrors.category, isNotNull);
        expect(state.fieldErrors.imageUrl, isNotNull);
        expect(repository.created, isEmpty);
        await cubit.close();
      },
    );

    test('price parsing uses integer cents', () async {
      expect(tryParseCents('12.99'), 1299);
      expect(tryParseCents('12.5'), 1250);
      expect(tryParseCents('0.99'), 99);
      expect(tryParseCents('12.999'), isNull);
      expect(tryParseCents('abc'), isNull);
    });

    test('prevents repeated submission while submitting', () async {
      final repository = FakeMenuRepository();
      final cubit = MenuEditorCubit(repository);

      final first = cubit.create(validInput());
      final second = cubit.create(validInput());
      final results = await Future.wait([first, second]);

      expect(results.where((ok) => ok).length, 1);
      expect(repository.created.length, 1);
      await cubit.close();
    });

    test('delete calls the correct item ID only after confirmation', () async {
      final repository = FakeMenuRepository();
      final cubit = MenuEditorCubit(repository);

      final ok = await cubit.delete('item-9');
      expect(ok, isTrue);
      expect(repository.deleted, ['item-9']);
      await cubit.close();
    });

    test('a repository failure preserves the editor and shows friendly '
        'feedback', () async {
      final repository = FakeMenuRepository()
        ..createError = const MenuRepositoryException('fail');
      final cubit = MenuEditorCubit(repository);

      final ok = await cubit.create(validInput());
      expect(ok, isFalse);
      final state = cubit.state;
      expect(state, isA<MenuEditorFailure>());
      expect(
        (state as MenuEditorFailure).message,
        'Could not save this item. Please try again.',
      );
      await cubit.close();
    });

    test('permission failure explains that the account lacks access', () async {
      final repository = FakeMenuRepository()
        ..createError = const MenuRepositoryException(
          'You do not have permission to manage menu items.',
          reason: MenuFailureReason.permissionDenied,
        );
      final cubit = MenuEditorCubit(repository);

      final ok = await cubit.create(validInput());
      expect(ok, isFalse);
      expect(
        (cubit.state as MenuEditorFailure).message,
        'You do not have permission to manage menu items.',
      );
      await cubit.close();
    });
  });
}
