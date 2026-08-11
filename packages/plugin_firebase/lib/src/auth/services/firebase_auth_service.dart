import 'package:firebase_auth/firebase_auth.dart';
import 'package:plugin_core/plugin_core.dart';

/// Thin wrapper around the Firebase Auth SDK.
///
/// Owns the FirebaseAuth instance and translates `User` to the domain
/// [AuthUser]. Repository-level error translation lives in the
/// `FirebaseAuthRepository` class.
class FirebaseAuthService {
  FirebaseAuthService(this._auth);

  final FirebaseAuth _auth;

  /// Emits the current signed-in Firebase user, or `null` when signed out.
  Stream<AuthUser?> watchAuthState() {
    return _auth.authStateChanges().map(_mapUser);
  }

  /// Signs in with email/password; returns the resulting domain user.
  Future<AuthUser?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _mapUser(credential.user);
  }

  Future<void> signOut() => _auth.signOut();

  AuthUser? _mapUser(User? user) =>
      user == null ? null : AuthUser(id: user.uid);
}
