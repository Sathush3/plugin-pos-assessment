/// Domain-facing exceptions for repository operations.
///
/// Keeps Firebase exception types and error codes outside application state and
/// presentation code.
library;

/// Thrown for menu data failures at the repository boundary.
class MenuRepositoryException implements Exception {
  const MenuRepositoryException(
    this.message, {
    this.reason = MenuFailureReason.unknown,
    this.cause,
  });

  /// Short, domain-level description of the failure.
  final String message;

  /// Presentation-relevant failure category.
  final MenuFailureReason reason;

  /// Original technical error, retained for debug logging only.
  final Object? cause;

  @override
  String toString() => 'MenuRepositoryException: $message';
}

/// Categories that affect how a menu failure is presented.
enum MenuFailureReason {
  /// The signed-in account is not allowed to modify the menu.
  permissionDenied,

  /// Any failure without a more specific presentation behavior.
  unknown,
}

/// Thrown for authentication failures at the repository boundary.
class AuthRepositoryException implements Exception {
  const AuthRepositoryException(this.reason, {this.message, this.cause});

  /// Presentation-relevant failure category.
  final AuthFailureReason reason;

  /// Short, domain-level description of the failure.
  final String? message;

  /// Original technical error, retained for debug logging only.
  final Object? cause;

  @override
  String toString() =>
      'AuthRepositoryException: ${reason.name}'
      '${message == null ? '' : ' ($message)'}';
}

/// Presentation-relevant categories for authentication failures.
///
/// Deliberately limited to what a login screen needs to distinguish; the
/// underlying Firebase error is never exposed.
enum AuthFailureReason {
  /// Wrong password, invalid credential, or unknown user.
  invalidCredentials,

  /// The request could not reach the authentication service.
  network,

  /// Too many repeated attempts; the user should try again later.
  tooManyRequests,

  /// Any failure that does not map to a presentation-relevant category.
  unknown,
}
