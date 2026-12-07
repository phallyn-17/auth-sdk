import '../domain/auth_exception.dart';
import '../domain/auth_user.dart';

/// Lifecycle events emitted to the host, e.g. for analytics or routing.
sealed class AuthEvent {
  const AuthEvent();
}

final class SignedIn extends AuthEvent {
  const SignedIn(this.user, {required this.isNewUser});
  final AuthUser user;
  final bool isNewUser;
}

final class SignedOut extends AuthEvent {
  const SignedOut();
}

final class PasswordResetRequested extends AuthEvent {
  const PasswordResetRequested(this.email);
  final String email;
}

final class AuthFailed extends AuthEvent {
  const AuthFailed(this.action, this.error);

  /// `signIn`, `signUp`, `resetPassword` or `signOut`.
  final String action;
  final AuthException error;
}
