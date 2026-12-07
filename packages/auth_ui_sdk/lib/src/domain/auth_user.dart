import 'package:flutter/foundation.dart';

/// Minimal, backend-agnostic user model exposed to the host app.
@immutable
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    this.displayName,
    this.accessToken,
    this.metadata = const {},
  });

  final String id;
  final String email;
  final String? displayName;

  /// Optional token issued by the host backend; the SDK never inspects it.
  final String? accessToken;

  /// Free-form extra fields from the host backend.
  final Map<String, Object?> metadata;

  AuthUser copyWith({String? displayName, String? accessToken, Map<String, Object?>? metadata}) {
    return AuthUser(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
      accessToken: accessToken ?? this.accessToken,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AuthUser && other.id == id && other.email == email && other.displayName == displayName;

  @override
  int get hashCode => Object.hash(id, email, displayName);

  @override
  String toString() => 'AuthUser(id: $id, email: $email)';
}
