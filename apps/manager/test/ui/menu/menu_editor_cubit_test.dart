import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:manager/services/menu_image_picker.dart';
import 'package:manager/services/menu_image_processor.dart';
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

    test('selected image is processed and stored in editor state', () async {
      final repository = FakeMenuRepository();
      final processedBytes = Uint8List.fromList([8, 0, 8]);
      final cubit = MenuEditorCubit(
        repository,
        imageProcessor: MenuImageProcessor(
          (sourceBytes, {required quality}) async => processedBytes,
        ),
      );

      await cubit.selectImage(
        () async => PickedMenuImage(
          bytes: Uint8List.fromList([1, 2, 3]),
          name: 'burger.png',
          mimeType: 'image/png',
        ),
      );

      expect(cubit.state, isA<MenuEditorIdle>());
      expect(cubit.state.selectedImageBytes, orderedEquals(processedBytes));
      expect(cubit.state.imageError, isNull);
      await cubit.close();
    });

    test('cancelled image selection preserves the previous image', () async {
      final repository = FakeMenuRepository();
      final firstBytes = Uint8List.fromList([4, 5, 6]);
      final cubit = MenuEditorCubit(
        repository,
        imageProcessor: MenuImageProcessor(
          (sourceBytes, {required quality}) async => firstBytes,
        ),
      );
      await cubit.selectImage(
        () async => PickedMenuImage(
          bytes: Uint8List.fromList([1]),
          name: 'first.jpg',
        ),
      );

      await cubit.selectImage(() async => null);

      expect(cubit.state.selectedImageBytes, orderedEquals(firstBytes));
      expect(cubit.state.imageError, isNull);
      await cubit.close();
    });

    test('unsupported image leaves the previous image unchanged', () async {
      final repository = FakeMenuRepository();
      final previousBytes = Uint8List.fromList([7, 7]);
      var compressionCalls = 0;
      final cubit = MenuEditorCubit(
        repository,
        imageProcessor: MenuImageProcessor(
          (sourceBytes, {required quality}) async {
            compressionCalls += 1;
            return previousBytes;
          },
        ),
      );
      await cubit.selectImage(
        () async => PickedMenuImage(
          bytes: Uint8List.fromList([1]),
          name: 'first.jpg',
        ),
      );

      await cubit.selectImage(
        () async => PickedMenuImage(
          bytes: Uint8List.fromList([2]),
          name: 'notes.txt',
          mimeType: 'text/plain',
        ),
      );

      expect(compressionCalls, 1);
      expect(cubit.state.selectedImageBytes, orderedEquals(previousBytes));
      expect(
        cubit.state.imageError,
        'Choose a JPEG, PNG, HEIC, or HEIF image.',
      );
      await cubit.close();
    });

    test('processing failure preserves the previous image', () async {
      final repository = FakeMenuRepository();
      final previousBytes = Uint8List.fromList([9, 9]);
      var shouldFail = false;
      final cubit = MenuEditorCubit(
        repository,
        imageProcessor: MenuImageProcessor(
          (sourceBytes, {required quality}) async {
            if (shouldFail) {
              throw const MenuImageProcessingException(
                MenuImageProcessingFailure.tooLarge,
              );
            }
            return previousBytes;
          },
        ),
      );
      await cubit.selectImage(
        () async => PickedMenuImage(
          bytes: Uint8List.fromList([1]),
          name: 'first.jpg',
        ),
      );
      shouldFail = true;

      await cubit.selectImage(
        () async => PickedMenuImage(
          bytes: Uint8List.fromList([2]),
          name: 'replacement.jpg',
        ),
      );

      expect(cubit.state.selectedImageBytes, orderedEquals(previousBytes));
      expect(
        cubit.state.imageError,
        'The compressed image is still larger than 500 KiB.',
      );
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
