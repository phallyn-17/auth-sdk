import '../domain/auth_exception.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

/// Fake backend for demos, previews and tests. Not for production.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({
    this.latency = const Duration(milliseconds: 600),
    Map<String, String>? seedUsers,
  }) {
    seedUsers?.forEach((email, password) {
      _accounts[email.toLowerCase()] = _Account(
        AuthUser(id: 'user-${_accounts.length + 1}', email: email.toLowerCase()),
        password,
      );
    });
  }

  final Duration latency;
  final Map<String, _Account> _accounts = {};
  AuthUser? _current;

  /// Emails for which a reset link was "sent" (inspectable in tests).
  final List<String> resetRequests = [];

  Future<void> _delay() => latency == Duration.zero ? Future.value() : Future.delayed(latency);

  @override
  Future<AuthUser?> currentUser() async {
    await _delay();
    return _current;
  }

  @override
  Future<AuthUser> signInWithEmail({required String email, required String password}) async {
    await _delay();
    final account = _accounts[email.toLowerCase()];
    if (account == null || account.password != password) {
      throw const AuthException(AuthErrorCode.invalidCredentials);
    }
    final user = account.user.copyWith(accessToken: 'fake-token-${DateTime.now().millisecondsSinceEpoch}');
    return _current = user;
  }

  @override
  Future<AuthUser> signUpWithEmail({required String email, required String password, String? displayName}) async {
    await _delay();
    final key = email.toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException(AuthErrorCode.emailAlreadyInUse);
    }
    final user = AuthUser(id: 'user-${_accounts.length + 1}', email: key, displayName: displayName);
    _accounts[key] = _Account(user, password);
    return _current = user.copyWith(accessToken: 'fake-token-${DateTime.now().millisecondsSinceEpoch}');
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    await _delay();
    // Deliberately does not reveal whether the account exists.
    resetRequests.add(email.toLowerCase());
  }

  @override
  Future<void> signOut() async {
    await _delay();
    _current = null;
  }
}

class _Account {
  _Account(this.user, this.password);
  final AuthUser user;
  final String password;
}
