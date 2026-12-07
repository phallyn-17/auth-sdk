/// Normalised error codes so the UI can show localised messages regardless
/// of which backend the host plugs in.
enum AuthErrorCode {
  invalidCredentials,
  emailAlreadyInUse,
  userNotFound,
  weakPassword,
  network,
  tooManyRequests,
  cancelled,
  unknown,
}

/// Throw this from your [AuthRepository] implementation. Any other exception
/// is mapped to [AuthErrorCode.unknown].
class AuthException implements Exception {
  const AuthException(this.code, {this.message, this.cause});

  final AuthErrorCode code;

  /// Optional backend message. Shown to users only when no localised string
  /// exists for [code] (i.e. [AuthErrorCode.unknown]).
  final String? message;
  final Object? cause;

  @override
  String toString() => 'AuthException($code${message == null ? '' : ': $message'})';
}
