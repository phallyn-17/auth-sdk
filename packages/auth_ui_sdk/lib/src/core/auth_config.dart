import 'package:material_ui/material_ui.dart';

/// Feature flags and branding for the auth UI.
@immutable
class AuthConfig {
  const AuthConfig({
    this.appName,
    this.logo,
    this.enableSignUp = true,
    this.enableForgotPassword = true,
    this.requireDisplayName = false,
    this.minPasswordLength = 8,
    this.requireStrongPassword = true,
    this.termsUrl,
    this.privacyUrl,
    this.onOpenUrl,
  });

  /// Shown in the header when [logo] is null.
  final String? appName;

  /// Custom header widget (e.g. the host app's logo).
  final Widget? logo;

  final bool enableSignUp;
  final bool enableForgotPassword;
  final bool requireDisplayName;
  final int minPasswordLength;

  /// Requires at least one letter and one digit when true.
  final bool requireStrongPassword;

  /// When set (together with [onOpenUrl]) the sign-up screen shows a
  /// terms/privacy notice. The SDK does not depend on url_launcher; the host
  /// decides how to open links.
  final String? termsUrl;
  final String? privacyUrl;
  final void Function(String url)? onOpenUrl;
}
