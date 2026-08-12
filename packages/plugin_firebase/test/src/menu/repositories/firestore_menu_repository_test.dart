import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_core/plugin_core.dart';
import 'package:plugin_firebase/plugin_firebase.dart';

/// Minimal fake service so the repository is testable without Firebase.
class FakeMenuService implements FirestoreMenuService {
  FakeMenuService({Stream<List<FirestoreMenuDocument>>? watchStream})
    : watchStream = watchStream ?? const Stream.empty();

  final Stream<List<FirestoreMenuDocument>> watchStream;
  final creates = <MenuItemInput>[];
  final updates = <({String id, MenuItemInput input})>[];
  final deletes = <String>[];
  final availability = <({String id, bool isAvailable})>[];
  Exception? createError;
  Exception? updateError;
  Exception? deleteError;
  Exception? availabilityError;

  @override
  Stream<List<FirestoreMenuDocument>> watchMenu() => watchStream;

  @override
  Future<void> createMenuItem(MenuItemInput input) async {
    final error = createError;
    if (error != null) {
      throw error;
    }
    creates.add(input);
  }

  @override
  Future<void> updateMenuItem({
    required String id,
    required MenuItemInput input,
  }) async {
    final error = updateError;
    if (error != null) {
      throw error;
    }
    updates.add((id: id, input: input));
  }

  @override
  Future<void> deleteMenuItem(String id) async {
    final error = deleteError;
    if (error != null) {
      throw error;
    }
    deletes.add(id);
  }

  @override
  Future<void> setAvailability({
    required String id,
    required bool isAvailable,
  }) async {
    final error = availabilityError;
    if (error != null) {
      throw error;
    }
    availability.add((id: id, isAvailable: isAvailable));
  }
}

void main() {
  const mapper = MenuItemMapper();

  FirestoreMenuDocument doc({
    required String id,
    required String name,
    required int priceCents,
    required String category,
  }) {
    return FirestoreMenuDocument(
      id: id,
      data: {
        'name': name,
        'priceCents': priceCents,
        'category': category,
        'isAvailable': true,
      },
    );
  }

  group('FirestoreMenuRepository.watchMenu', () {
    test('maps the menu stream to sorted domain items', () async {
      final service = FakeMenuService(
        watchStream: Stream.value([
          doc(
            id: 'c',
            name: 'Zebra Cake',
            priceCents: 500,
            category: 'Desserts',
          ),
          doc(
            id: 'a',
            name: 'Apple Pie',
            priceCents: 700,
            category: 'Desserts',
          ),
          doc(
            id: 'b',
            name: 'burger',
            priceCents: 1299,
            category: 'BURGERS',
          ),
        ]),
      );
      final repository = FirestoreMenuRepository(service, mapper);

      final menu = await repository.watchMenu().first;

      expect(menu.map((i) => i.id).toList(), ['b', 'a', 'c']);
      expect(menu[0].name, 'burger');
      expect(menu[0].category, 'BURGERS');
      expect(menu[1].name, 'Apple Pie');
      expect(menu[2].name, 'Zebra Cake');
    });

    test('sorts by category, then name, then ID deterministically', () async {
      final service = FakeMenuService(
        watchStream: Stream.value([
          doc(
            id: 'b',
            name: 'Beta',
            priceCents: 100,
            category: 'A',
          ),
          doc(
            id: 'a',
            name: 'Alpha',
            priceCents: 100,
            category: 'A',
          ),
          doc(
            id: 'x',
            name: 'Alpha',
            priceCents: 100,
            category: 'A',
          ),
          doc(
            id: 'c',
            name: 'Gamma',
            priceCents: 100,
            category: 'B',
          ),
        ]),
      );
      final repository = FirestoreMenuRepository(service, mapper);

      final menu = await repository.watchMenu().first;

      // Same category (A): name (Alpha, Alpha, Beta) then ID (a, x) as the
      // final tie-breaker, then category B.
      expect(menu.map((i) => i.id).toList(), ['a', 'x', 'b', 'c']);
    });

    test('a malformed document becomes a typed repository error', () async {
      final service = FakeMenuService(
        watchStream: Stream.value([
          const FirestoreMenuDocument(
            id: 'bad',
            data: {
              'name': 'Broken',
              // priceCents missing
              'category': 'Burgers',
              'isAvailable': true,
            },
          ),
        ]),
      );
      final repository = FirestoreMenuRepository(service, mapper);

      expect(
        () => repository.watchMenu().first,
        throwsA(isA<MenuRepositoryException>()),
      );
    });

    test(
      'an asynchronous service stream error becomes a typed error',
      () async {
        final service = FakeMenuService(
          watchStream: Stream<List<FirestoreMenuDocument>>.error(
            StateError('stream exploded'),
          ),
        );
        final repository = FirestoreMenuRepository(service, mapper);

        expect(
          () => repository.watchMenu().first,
          throwsA(
            isA<MenuRepositoryException>().having(
              (e) => e.cause,
              'cause',
              isA<StateError>(),
            ),
          ),
        );
      },
    );
  });

  group('FirestoreMenuRepository writes', () {
    MenuItemInput input() => const MenuItemInput(
      name: 'Lemonade',
      priceCents: 299,
      category: 'Drinks',
      isAvailable: true,
    );

    test('create forwards the normalized input', () async {
      final service = FakeMenuService();
      final repo = FirestoreMenuRepository(service, mapper);
      await repo.createMenuItem(input());

      expect(service.creates.length, 1);
      expect(service.creates.single.name, 'Lemonade');
      expect(service.creates.single.priceCents, 299);
    });

    test('update forwards the ID and input', () async {
      final service = FakeMenuService();
      final repo = FirestoreMenuRepository(service, mapper);
      await repo.updateMenuItem(id: 'item-9', input: input());

      expect(service.updates.length, 1);
      expect(service.updates.single.id, 'item-9');
      expect(service.updates.single.input.name, 'Lemonade');
    });

    test('delete forwards the ID', () async {
      final service = FakeMenuService();
      final repo = FirestoreMenuRepository(service, mapper);
      await repo.deleteMenuItem('item-9');

      expect(service.deletes, ['item-9']);
    });

    test('availability forwards the ID and value', () async {
      final service = FakeMenuService();
      final repo = FirestoreMenuRepository(service, mapper);
      await repo.setAvailability(id: 'item-9', isAvailable: false);

      expect(service.availability.single.id, 'item-9');
      expect(service.availability.single.isAvailable, isFalse);
    });

    test('a write failure becomes MenuRepositoryException', () async {
      final service = FakeMenuService()
        ..createError = FirebaseException(plugin: 'cloud_firestore');
      final repo = FirestoreMenuRepository(service, mapper);

      expect(
        () => repo.createMenuItem(input()),
        throwsA(isA<MenuRepositoryException>()),
      );
    });

    test('permission-denied becomes a presentation-safe reason', () async {
      final service = FakeMenuService()
        ..createError = FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        );
      final repo = FirestoreMenuRepository(service, mapper);

      await expectLater(
        repo.createMenuItem(input()),
        throwsA(
          isA<MenuRepositoryException>()
              .having(
                (error) => error.reason,
                'reason',
                MenuFailureReason.permissionDenied,
              )
              .having(
                (error) => error.message,
                'message',
                'You do not have permission to manage menu items.',
              ),
        ),
      );
    });
  });
}
