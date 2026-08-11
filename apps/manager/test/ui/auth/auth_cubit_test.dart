import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:manager/ui/auth/auth_cubit.dart';
import 'package:manager/ui/auth/auth_state.dart';
import 'package:plugin_core/plugin_core.dart';

import '../../fakes.dart';

void main() {
  group('AuthCubit', () {
    test('resolves the initial auth state from the stream', () async {
      final repository = FakeAuthRepository();
      final cubit = AuthCubit(repository);
      expect(repository.subscriptionCount, 1);
      expect(cubit.state, isA<AuthInitializing>());

      repository.emitUser(null);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<AuthSignedOut>());
      await cubit.close();
    });

    test('maps authenticated and signed-out stream events', () async {
      final repository = FakeAuthRepository();
      final cubit = AuthCubit(repository);

      repository.emitUser(const AuthUser(id: 'uid-1'));
      await Future<void>.delayed(Duration.zero);
      final authenticated = cubit.state;
      expect(authenticated, isA<AuthAuthenticated>());
      expect((authenticated as AuthAuthenticated).user.id, 'uid-1');

      repository.emitUser(null);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<AuthSignedOut>());
      await cubit.close();
    });

    test('signs in successfully with the trimmed email', () async {
      final repository = FakeAuthRepository();
      final cubit = AuthCubit(repository);

      await cubit.signIn(email: '  m@example.com  ', password: 'secret');
      expect(repository.signIns.single.email, 'm@example.com');
      expect(repository.signIns.single.password, 'secret');
      await cubit.close();
    });

    test('invalid credentials produce a friendly message', () async {
      final repository = FakeAuthRepository()
        ..signInError = const AuthRepositoryException(
          AuthFailureReason.invalidCredentials,
        );
      final cubit = AuthCubit(repository);

      await cubit.signIn(email: 'm@example.com', password: 'wrong');
      final state = cubit.state;
      expect(state, isA<AuthFailure>());
      expect((state as AuthFailure).message, 'Email or password is incorrect.');
      await cubit.close();
    });

    test('network and throttling failures produce friendly messages', () async {
      for (final entry in {
        AuthFailureReason.network:
            'Unable to connect. Check your connection and try again.',
        AuthFailureReason.tooManyRequests:
            'Too many attempts. Please try again later.',
        AuthFailureReason.unknown: 'Unable to sign in. Please try again.',
      }.entries) {
        final repository = FakeAuthRepository()
          ..signInError = AuthRepositoryException(entry.key);
        final cubit = AuthCubit(repository);

        await cubit.signIn(email: 'm@example.com', password: 'secret');
        expect((cubit.state as AuthFailure).message, entry.value);
        await cubit.close();
      }
    });

    test('prevents repeated sign-in submissions while in flight', () async {
      final repository = FakeAuthRepository();
      final gate = Completer<void>();
      repository.signInGate = gate;
      final cubit = AuthCubit(repository);

      final first = cubit.signIn(email: 'm@example.com', password: 'secret');
      final second = cubit.signIn(email: 'm@example.com', password: 'secret');
      gate.complete();
      await Future.wait([first, second]);

      expect(repository.signIns.length, 1);
      await cubit.close();
    });

    test('signs out', () async {
      final repository = FakeAuthRepository();
      final cubit = AuthCubit(repository);

      await cubit.signOut();
      expect(repository.signOutCount, 1);
      await cubit.close();
    });

    test('close cancels the auth stream subscription', () async {
      final repository = FakeAuthRepository();
      final cubit = AuthCubit(repository);
      expect(repository.subscriptionCount, 1);

      await cubit.close();
      expect(repository.authCancellationCount, 1);
    });
  });
}
