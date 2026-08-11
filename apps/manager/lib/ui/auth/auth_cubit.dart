import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manager/ui/auth/auth_state.dart';
import 'package:plugin_core/plugin_core.dart';

/// Owns the Manager authentication session: subscribes to the auth stream,
/// signs in with trimmed email + password, and signs out. Never exposes
/// Firebase codes or messages.
///
/// Extends [ChangeNotifier] so go_router can refresh redirects whenever the
/// session changes, without a second Firebase auth subscription.
class AuthCubit extends Cubit<AuthState> with ChangeNotifier {
  AuthCubit(AuthRepository repository)
    : _repository = repository,
      super(const AuthInitializing()) {
    _subscribe();
  }

  final AuthRepository _repository;
  StreamSubscription<AuthUser?>? _subscription;
  bool _disposed = false;
  bool _signingIn = false;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _subscribe() {
    if (_disposed) {
      return;
    }
    // The subscription is owned by this cubit and cancelled in
    // _cancelSubscription (close).
    // ignore: cancel_subscriptions
    final subscription = _repository.watchAuthState().listen(
      (user) {
        if (_disposed) {
          return;
        }
        _signingIn = false;
        if (user == null) {
          emit(const AuthSignedOut());
        } else {
          emit(AuthAuthenticated(user));
        }
        _notify();
      },
      onError: (Object error) {
        if (_disposed) {
          return;
        }
        _signingIn = false;
        emit(const AuthSignedOut());
        _notify();
      },
    );
    _subscription = subscription;
  }

  /// Signs in with the trimmed email. Repeated submissions while a sign-in is
  /// in flight are ignored.
  Future<void> signIn({required String email, required String password}) async {
    if (_signingIn || _disposed) {
      return;
    }
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      emit(const AuthFailure('Email and password are required.'));
      return;
    }
    _signingIn = true;
    emit(const AuthSubmitting());
    try {
      final user = await _repository.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      if (_disposed) {
        return;
      }
      _signingIn = false;
      // The auth stream will emit AuthAuthenticated; if it already did, keep
      // the authenticated state consistent.
      if (user != null && state is! AuthAuthenticated) {
        emit(AuthAuthenticated(user));
        _notify();
      }
    } on AuthRepositoryException catch (error) {
      if (_disposed) {
        return;
      }
      _signingIn = false;
      emit(AuthFailure(authFailureMessage(error.reason)));
    }
  }

  Future<void> signOut() async {
    if (_disposed) {
      return;
    }
    try {
      await _repository.signOut();
    } on AuthRepositoryException {
      // The auth stream reflects the real session; a failed sign-out leaves
      // the current state intact.
    }
  }

  Future<void> _cancelSubscription() async {
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) {
      await subscription.cancel();
    }
  }

  @override
  Future<void> close() async {
    _disposed = true;
    await _cancelSubscription();
    dispose();
    await super.close();
  }
}
