import 'package:plugin_core/plugin_core.dart';

/// Authentication state for the Manager app.
sealed class AuthState {
  const AuthState();
}

/// The session is still being resolved from the auth stream.
class AuthInitializing extends AuthState {
  const AuthInitializing();
}

/// No authenticated user.
class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

/// A sign-in is in flight.
class AuthSubmitting extends AuthState {
  const AuthSubmitting();
}

/// An authenticated session exists.
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final AuthUser user;
}

/// A sign-in attempt failed with a safe, user-facing message.
class AuthFailure extends AuthState {
  const AuthFailure(this.message);

  final String message;
}

/// Maps an [AuthFailureReason] to a friendly, presentation-safe message.
/// Firebase codes and SDK messages never appear here.
String authFailureMessage(AuthFailureReason reason) {
  return switch (reason) {
    AuthFailureReason.invalidCredentials => 'Email or password is incorrect.',
    AuthFailureReason.network =>
      'Unable to connect. Check your connection and try again.',
    AuthFailureReason.tooManyRequests =>
      'Too many attempts. Please try again later.',
    AuthFailureReason.unknown => 'Unable to sign in. Please try again.',
  };
}
