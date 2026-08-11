import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_core/plugin_core.dart';
import 'package:pos/ui/menu/menu_cubit.dart';

/// Controllable fake [MenuRepository] driven by a broadcast [StreamController].
class FakeMenuRepository implements MenuRepository {
  FakeMenuRepository() {
    _controller = StreamController<List<MenuItem>>.broadcast(
      onCancel: () => cancellationCount++,
    );
  }

  late final StreamController<List<MenuItem>> _controller;
  int subscriptionCount = 0;
  int cancellationCount = 0;

  final created = <MenuItemInput>[];
  final updated = <({String id, MenuItemInput input})>[];
  final deleted = <String>[];
  final availability = <({String id, bool isAvailable})>[];

  @override
  Stream<List<MenuItem>> watchMenu() {
    subscriptionCount++;
    return _controller.stream;
  }

  void emitMenu(List<MenuItem> items) => _controller.add(items);

  void emitError(Object error) => _controller.addError(error);

  @override
  Future<void> createMenuItem(MenuItemInput input) async {
    created.add(input);
  }

  @override
  Future<void> updateMenuItem({
    required String id,
    required MenuItemInput input,
  }) async {
    updated.add((id: id, input: input));
  }

  @override
  Future<void> deleteMenuItem(String id) async {
    deleted.add(id);
  }

  @override
  Future<void> setAvailability({
    required String id,
    required bool isAvailable,
  }) async {
    availability.add((id: id, isAvailable: isAvailable));
  }
}

MenuItem item(String id, {String category = 'Burgers'}) => MenuItem(
  id: id,
  name: 'Item $id',
  priceCents: 1000,
  category: category,
  isAvailable: true,
);

void main() {
  group('MenuCubit', () {
    test('emits loading then loaded data', () async {
      final repository = FakeMenuRepository();
      final cubit = MenuCubit(repository);

      expect(cubit.state, isA<MenuLoading>());

      repository.emitMenu([item('a')]);
      await Future<void>.delayed(Duration.zero);

      final state = cubit.state;
      expect(state, isA<MenuLoaded>());
      expect((state as MenuLoaded).items.length, 1);
      expect(state.items.single.id, 'a');
      await cubit.close();
    });

    test('represents an empty menu', () async {
      final repository = FakeMenuRepository();
      final cubit = MenuCubit(repository);

      repository.emitMenu(const []);
      await Future<void>.delayed(Duration.zero);

      final state = cubit.state;
      expect(state, isA<MenuLoaded>());
      expect((state as MenuLoaded).isEmpty, isTrue);
      await cubit.close();
    });

    test('a stream failure becomes a safe failure state', () async {
      final repository = FakeMenuRepository();
      final cubit = MenuCubit(repository);

      repository.emitError(StateError('boom'));
      await Future<void>.delayed(Duration.zero);

      final state = cubit.state;
      expect(state, isA<MenuFailure>());
      expect((state as MenuFailure).message, contains('Unable to load'));
      await cubit.close();
    });

    test('retry resubscribes after a failure', () async {
      final repository = FakeMenuRepository();
      final cubit = MenuCubit(repository);
      expect(repository.subscriptionCount, 1);

      repository.emitError(StateError('boom'));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<MenuFailure>());

      await cubit.retry();
      expect(repository.subscriptionCount, 2);
      expect(cubit.state, isA<MenuLoading>());

      repository.emitMenu([item('a')]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<MenuLoaded>());
      await cubit.close();
    });

    test('close cancels the stream subscription', () async {
      final repository = FakeMenuRepository();
      final cubit = MenuCubit(repository);
      expect(repository.subscriptionCount, 1);

      await cubit.close();
      expect(repository.cancellationCount, 1);
    });

    test('later menu snapshots update the loaded state', () async {
      final repository = FakeMenuRepository();
      final cubit = MenuCubit(repository);

      repository.emitMenu([item('a')]);
      await Future<void>.delayed(Duration.zero);
      expect((cubit.state as MenuLoaded).items.length, 1);

      repository.emitMenu([item('a'), item('b')]);
      await Future<void>.delayed(Duration.zero);
      expect((cubit.state as MenuLoaded).items.length, 2);
      await cubit.close();
    });
  });
}
