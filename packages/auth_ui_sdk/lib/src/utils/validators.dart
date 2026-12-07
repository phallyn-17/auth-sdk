import '../core/auth_config.dart';
import '../core/auth_strings.dart';

/// Form validators bound to the current [AuthStrings] / [AuthConfig].
/// Each returns `null` when valid, matching [FormField.validator].
class AuthValidators {
  const AuthValidators(this.strings, [this.config = const AuthConfig()]);

  final AuthStrings strings;
  final AuthConfig config;

  static final RegExp _email = RegExp(r"^[\w.!#$%&'*+/=?^`{|}~-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$");

  String? required(String? v) => (v == null || v.trim().isEmpty) ? strings.errorRequired : null;

  String? email(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return strings.errorRequired;
    return _email.hasMatch(value) ? null : strings.errorInvalidEmail;
  }

  /// Light check used on sign in: we never reveal password rules there.
  String? loginPassword(String? v) => (v == null || v.isEmpty) ? strings.errorRequired : null;

  String? newPassword(String? v) {
    final value = v ?? '';
    if (value.isEmpty) return strings.errorRequired;
    if (value.length < config.minPasswordLength) return strings.passwordTooShort(config.minPasswordLength);
    if (config.requireStrongPassword &&
        !(RegExp('[A-Za-z]').hasMatch(value) && RegExp(r'\d').hasMatch(value))) {
      return strings.errorPasswordWeak;
    }
    return null;
  }

  String? Function(String?) confirmPassword(String Function() original) =>
      (v) => (v ?? '').isEmpty
          ? strings.errorRequired
          : (v != original() ? strings.errorPasswordMismatch : null);
}
