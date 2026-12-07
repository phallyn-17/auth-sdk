import 'package:flutter/foundation.dart';

import '../domain/auth_user.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

@immutable
class AuthState {
  const AuthState({this.status = AuthStatus.unknown, this.user});

  const AuthState.unknown() : this();
  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);
  const AuthState.authenticated(AuthUser user) : this(status: AuthStatus.authenticated, user: user);

  final AuthStatus status;
  final AuthUser? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  @override
  bool operator ==(Object other) => other is AuthState && other.status == status && other.user == user;

  @override
  int get hashCode => Object.hash(status, user);

  @override
  String toString() => 'AuthState($status, $user)';
}
