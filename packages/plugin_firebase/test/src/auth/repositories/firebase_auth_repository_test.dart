import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_core/plugin_core.dart';
import 'package:plugin_firebase/plugin_firebase.dart';

class MockAuthService extends Mock implements FirebaseAuthService {}

void main() {
  late MockAuthService service;
  late FirebaseAuthRepository repository;

  setUp(() {
    service = MockAuthService();
    repository = FirebaseAuthRepository(service);
  });

  group('watchAuthState', () {
    test('maps a signed-in user to AuthUser', () async {
      when(
        () => service.watchAuthState(),
      ).thenAnswer((_) => Stream.value(const AuthUser(id: 'uid-1')));

      final user = await repository.watchAuthState().first;
      expect(user, const AuthUser(id: 'uid-1'));
    });

    test('maps a signed-out state to null', () async {
      when(
        () => service.watchAuthState(),
      ).thenAnswer((_) => Stream<AuthUser?>.value(null));

      final user = await repository.watchAuthState().first;
      expect(user, isNull);
    });

    test('a stream error becomes AuthRepositoryException', () async {
      when(() => service.watchAuthState()).thenAnswer(
        (_) => Stream<AuthUser?>.error(Exception('stream error')),
      );

      expect(
        () => repository.watchAuthState().first,
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.unknown,
          ),
        ),
      );
    });
  });

  group('signInWithEmailAndPassword', () {
    test('forwards credentials and returns the user on success', () async {
      when(
        () => service.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const AuthUser(id: 'uid-1'));

      final user = await repository.signInWithEmailAndPassword(
        email: 'm@example.com',
        password: 'secret',
      );

      expect(user, const AuthUser(id: 'uid-1'));
      verify(
        () => service.signInWithEmailAndPassword(
          email: 'm@example.com',
          password: 'secret',
        ),
      ).called(1);
    });

    test('maps invalid credentials', () async {
      when(
        () => service.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(
        FirebaseAuthException(code: 'invalid-credential'),
      );

      expect(
        () => repository.signInWithEmailAndPassword(
          email: 'm@example.com',
          password: 'wrong',
        ),
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.invalidCredentials,
          ),
        ),
      );
    });

    test('maps wrong-password and user-not-found codes', () async {
      for (final code in ['wrong-password', 'user-not-found']) {
        when(
          () => service.signInWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(FirebaseAuthException(code: code));

        expect(
          () => repository.signInWithEmailAndPassword(
            email: 'm@example.com',
            password: 'wrong',
          ),
          throwsA(
            isA<AuthRepositoryException>().having(
              (e) => e.reason,
              'reason',
              AuthFailureReason.invalidCredentials,
            ),
          ),
        );
      }
    });

    test('maps network failures', () async {
      when(
        () => service.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(
        FirebaseAuthException(code: 'network-request-failed'),
      );

      expect(
        () => repository.signInWithEmailAndPassword(
          email: 'm@example.com',
          password: 'secret',
        ),
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.network,
          ),
        ),
      );
    });

    test('maps too-many-requests', () async {
      when(
        () => service.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'too-many-requests'));

      expect(
        () => repository.signInWithEmailAndPassword(
          email: 'm@example.com',
          password: 'secret',
        ),
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.tooManyRequests,
          ),
        ),
      );
    });

    test('maps unknown failures', () async {
      when(
        () => service.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'unexpected-code'));

      expect(
        () => repository.signInWithEmailAndPassword(
          email: 'm@example.com',
          password: 'secret',
        ),
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.unknown,
          ),
        ),
      );
    });
  });

  group('signOut', () {
    test('signs out successfully', () async {
      when(() => service.signOut()).thenAnswer((_) async {});

      await repository.signOut();
      verify(() => service.signOut()).called(1);
    });

    test('translates sign-out errors', () async {
      when(
        () => service.signOut(),
      ).thenThrow(FirebaseAuthException(code: 'network-request-failed'));

      expect(
        () => repository.signOut(),
        throwsA(
          isA<AuthRepositoryException>().having(
            (e) => e.reason,
            'reason',
            AuthFailureReason.network,
          ),
        ),
      );
    });
  });
}
