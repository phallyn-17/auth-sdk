import 'package:flutter/foundation.dart';

import '../core/auth_event.dart';
import '../domain/auth_exception.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import 'auth_state.dart';

/// Holds the session state and wraps every repository call so that errors are
/// normalised to [AuthException] and events are emitted to the host.
///
/// Uses [ChangeNotifier] on purpose so the SDK does not force a state
/// management library (Provider, Riverpod, Bloc, ...) on the host app.
class AuthController extends ChangeNotifier {
  AuthController({required this._repository, this._onEvent});

  final AuthRepository _repository;
  final void Function(AuthEvent event)? _onEvent;

  AuthState _state = const AuthState.unknown();
  AuthState get state => _state;
  AuthUser? get currentUser => _state.user;

  bool _disposed = false;

  void _emit(AuthState next) {
    if (_disposed || next == _state) return;
    _state = next;
    notifyListeners();
  }

  Future<void> restoreSession() async {
    try {
      final user = await _repository.currentUser();
      _emit(user == null ? const AuthState.unauthenticated() : AuthState.authenticated(user));
    } catch (_) {
      // A failed restore must never block the user from signing in again.
      _emit(const AuthState.unauthenticated());
    }
  }

  Future<AuthUser> signIn({required String email, required String password}) {
    return _run('signIn', () async {
      final user = await _repository.signInWithEmail(email: email.trim(), password: password);
      _emit(AuthState.authenticated(user));
      _onEvent?.call(SignedIn(user, isNewUser: false));
      return user;
    });
  }

  Future<AuthUser> signUp({required String email, required String password, String? displayName}) {
    return _run('signUp', () async {
      final name = displayName?.trim();
      final user = await _repository.signUpWithEmail(
        email: email.trim(),
        password: password,
        displayName: (name == null || name.isEmpty) ? null : name,
      );
      _emit(AuthState.authenticated(user));
      _onEvent?.call(SignedIn(user, isNewUser: true));
      return user;
    });
  }

  Future<void> sendPasswordReset({required String email}) {
    return _run('resetPassword', () async {
      await _repository.sendPasswordResetEmail(email: email.trim());
      _onEvent?.call(PasswordResetRequested(email.trim()));
    });
  }

  Future<void> signOut() {
    return _run('signOut', () async {
      try {
        await _repository.signOut();
      } finally {
        // Always clear local state, even if the server call fails.
        _emit(const AuthState.unauthenticated());
        _onEvent?.call(const SignedOut());
      }
    });
  }

  Future<T> _run<T>(String action, Future<T> Function() body) async {
    try {
      return await body();
    } on AuthException catch (e) {
      _onEvent?.call(AuthFailed(action, e));
      rethrow;
    } catch (e) {
      final wrapped = AuthException(AuthErrorCode.unknown, cause: e);
      _onEvent?.call(AuthFailed(action, wrapped));
      throw wrapped;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
