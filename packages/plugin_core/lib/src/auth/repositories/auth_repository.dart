import 'package:plugin_core/src/auth/models/auth_user.dart';

/// Minimum domain contract for the Manager authentication phase: a stream of
/// the current session, email/password sign-in, and sign-out. No registration,
/// password reset, social login, roles, tokens, or Firebase types.
abstract interface class AuthRepository {
  /// Emits the current authenticated user, or `null` when signed out.
  Stream<AuthUser?> watchAuthState();

  Future<AuthUser?> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<void> signOut();
}
