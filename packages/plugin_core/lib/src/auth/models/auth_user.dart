import 'package:meta/meta.dart';

/// An authenticated user in the domain. Only the ID is needed by the Manager
/// authentication phase; roles, tokens, and Firebase types are out of scope.
@immutable
class AuthUser {
  const AuthUser({required this.id});

  final String id;

  @override
  bool operator ==(Object other) => other is AuthUser && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
