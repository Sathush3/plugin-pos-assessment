import 'package:firebase_auth/firebase_auth.dart';
import 'package:plugin_core/plugin_core.dart';

import 'package:plugin_firebase/src/auth/services/firebase_auth_service.dart';

/// [AuthRepository] implementation backed by Firebase Auth.
///
/// Every FirebaseAuthException is translated into an [AuthRepositoryException]
/// with a presentation-relevant [AuthFailureReason]; Firebase codes and
/// messages never cross this boundary.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._service);

  final FirebaseAuthService _service;

  @override
  Stream<AuthUser?> watchAuthState() {
    return _service.watchAuthState().handleError((Object error) {
      throw AuthRepositoryException(
        AuthFailureReason.unknown,
        message: 'Unable to read the current session.',
        cause: error,
      );
    });
  }

  @override
  Future<AuthUser?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _service.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthRepositoryException(
        _mapFailureReason(error),
        cause: error,
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _service.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthRepositoryException(
        _mapFailureReason(error),
        cause: error,
      );
    }
  }

  AuthFailureReason _mapFailureReason(FirebaseAuthException error) {
    // With email enumeration protection enabled, wrong-password, invalid
    // credentials, and unknown users all surface as invalid-credential (or the
    // legacy user-not-found / wrong-password codes on older SDKs).
    switch (error.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'invalid-login-credentials':
      case 'user-not-found':
      case 'invalid-email':
        return AuthFailureReason.invalidCredentials;
      case 'network-request-failed':
        return AuthFailureReason.network;
      case 'too-many-requests':
        return AuthFailureReason.tooManyRequests;
      default:
        return AuthFailureReason.unknown;
    }
  }
}
