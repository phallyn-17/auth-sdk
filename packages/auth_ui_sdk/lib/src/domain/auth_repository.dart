import 'auth_user.dart';

/// The contract the host app implements to connect the SDK to its backend
/// (REST, Firebase, Supabase, Cognito, ...).
///
/// Implementations should throw [AuthException] for expected failures.
abstract interface class AuthRepository {
  /// Restores a persisted session on start-up, or returns `null`.
  Future<AuthUser?> currentUser();

  Future<AuthUser> signInWithEmail({required String email, required String password});

  Future<AuthUser> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  });

  Future<void> sendPasswordResetEmail({required String email});

  Future<void> signOut();
}
