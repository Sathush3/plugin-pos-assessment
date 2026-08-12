import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:manager/ui/menu/manager_menu_cubit.dart';
import 'package:manager/ui/menu/manager_menu_state.dart';
import 'package:plugin_core/plugin_core.dart';

import '../../fakes.dart';

void main() {
  group('ManagerMenuCubit', () {
    test('emits loading, loaded, empty, and failure states', () async {
      final repository = FakeMenuRepository();
      final cubit = ManagerMenuCubit(repository);
      expect(cubit.state, isA<ManagerMenuLoading>());

      repository.emitMenu(const []);
      await Future<void>.delayed(Duration.zero);
      final empty = cubit.state;
      expect(empty, isA<ManagerMenuLoaded>());
      expect((empty as ManagerMenuLoaded).isEmpty, isTrue);

      repository.emitMenu([item('a')]);
      await Future<void>.delayed(Duration.zero);
      expect((cubit.state as ManagerMenuLoaded).items.length, 1);

      // A later stream error surfaces as failure.
      final failingRepo = FakeMenuRepository();
      final failingCubit = ManagerMenuCubit(failingRepo);
      failingRepo.emitError(StateError('boom'));
      await Future<void>.delayed(Duration.zero);
      expect(failingCubit.state, isA<ManagerMenuFailure>());
      await failingCubit.close();
      await cubit.close();
    });

    test('retry resubscribes after a failure', () async {
      final repository = FakeMenuRepository();
      final cubit = ManagerMenuCubit(repository);
      expect(repository.subscriptionCount, 1);

      repository.emitError(StateError('boom'));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<ManagerMenuFailure>());

      await cubit.retry();
      expect(repository.subscriptionCount, 2);

      repository.emitMenu([item('a')]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<ManagerMenuLoaded>());
      await cubit.close();
    });

    test('close cancels the stream subscription', () async {
      final repository = FakeMenuRepository();
      final cubit = ManagerMenuCubit(repository);
      expect(repository.subscriptionCount, 1);

      await cubit.close();
      expect(repository.menuCancellationCount, 1);
    });

    test('toggle calls setAvailability with the correct values', () async {
      final repository = FakeMenuRepository();
      final cubit = ManagerMenuCubit(repository);
      repository.emitMenu([item('a')]);
      await Future<void>.delayed(Duration.zero);

      await cubit.toggleAvailability('a');
      expect(repository.availability.single.id, 'a');
      expect(repository.availability.single.isAvailable, isFalse);
      await cubit.close();
    });

    test('a pending ID ignores duplicate rapid toggles', () async {
      final repository = FakeMenuRepository();
      final gate = Completer<void>();
      repository.availabilityGate = gate;
      final cubit = ManagerMenuCubit(repository);
      repository.emitMenu([item('a')]);
      await Future<void>.delayed(Duration.zero);

      final first = cubit.toggleAvailability('a');
      final second = cubit.toggleAvailability('a');
      gate.complete();
      await Future.wait([first, second]);

      expect(repository.availability.length, 1);
      await cubit.close();
    });

    test('a pending toggle does not affect unrelated items', () async {
      final repository = FakeMenuRepository();
      final gate = Completer<void>();
      repository.availabilityGate = gate;
      final cubit = ManagerMenuCubit(repository);
      repository.emitMenu([item('a'), item('b')]);
      await Future<void>.delayed(Duration.zero);

      final pending = cubit.toggleAvailability('a');
      final loaded = cubit.state as ManagerMenuLoaded;
      expect(loaded.pendingAvailabilityIds, {'a'});

      // The unrelated item's toggle is not pending and can be requested.
      final second = cubit.toggleAvailability('b');
      gate.complete();
      await Future.wait([pending, second]);

      expect(repository.availability.length, 2);
      await cubit.close();
    });

    test('pending ID clears after success with friendly feedback', () async {
      final repository = FakeMenuRepository();
      final cubit = ManagerMenuCubit(repository);
      repository.emitMenu([item('a', name: 'Classic Burger')]);
      await Future<void>.delayed(Duration.zero);

      await cubit.toggleAvailability('a');
      final loaded = cubit.state as ManagerMenuLoaded;
      expect(loaded.pendingAvailabilityIds, isEmpty);
      expect(loaded.message, 'Classic Burger marked sold out.');
      await cubit.close();
    });

    test('pending ID clears after failure with friendly feedback', () async {
      final repository = FakeMenuRepository()
        ..availabilityError = const MenuRepositoryException('fail');
      final cubit = ManagerMenuCubit(repository);
      repository.emitMenu([item('a')]);
      await Future<void>.delayed(Duration.zero);

      await cubit.toggleAvailability('a');
      final loaded = cubit.state as ManagerMenuLoaded;
      expect(loaded.pendingAvailabilityIds, isEmpty);
      expect(loaded.message, 'Could not update this item. Please try again.');
      await cubit.close();
    });

    test('permission failure explains that the account lacks access', () async {
      final repository = FakeMenuRepository()
        ..availabilityError = const MenuRepositoryException(
          'You do not have permission to manage menu items.',
          reason: MenuFailureReason.permissionDenied,
        );
      final cubit = ManagerMenuCubit(repository);
      repository.emitMenu([item('a')]);
      await Future<void>.delayed(Duration.zero);

      await cubit.toggleAvailability('a');
      expect(
        (cubit.state as ManagerMenuLoaded).message,
        'You do not have permission to manage menu items.',
      );
      await cubit.close();
    });

    test('clearFeedback clears the one-shot message', () async {
      final repository = FakeMenuRepository();
      final cubit = ManagerMenuCubit(repository);
      repository.emitMenu([item('a', name: 'Classic Burger')]);
      await Future<void>.delayed(Duration.zero);

      await cubit.toggleAvailability('a');
      expect((cubit.state as ManagerMenuLoaded).message, isNotNull);

      cubit.clearFeedback();
      expect((cubit.state as ManagerMenuLoaded).message, isNull);
      await cubit.close();
    });
  });
}
