import 'package:material_ui/material_ui.dart';

import '../domain/auth_repository.dart';
import '../state/auth_controller.dart';
import '../theme/auth_theme.dart';
import 'auth_config.dart';
import 'auth_event.dart';
import 'auth_strings.dart';

/// Entry point of the SDK. Create one per app (typically in `main`), then
/// expose it to the widget tree with [AuthSdkScope].
///
/// ```dart
/// final sdk = AuthSdk(repository: MyApiAuthRepository());
/// await sdk.initialize();
/// runApp(AuthSdkScope(sdk: sdk, child: const MyApp()));
/// ```
class AuthSdk {
  AuthSdk({
    required AuthRepository repository,
    this.config = const AuthConfig(),
    this.strings = const AuthStrings(),
    this.theme,
    void Function(AuthEvent event)? onEvent,
  }) : controller = AuthController(repository: repository, onEvent: onEvent);

  final AuthConfig config;
  final AuthStrings strings;

  /// Optional visual overrides. When null the SDK derives everything from the
  /// host's [ThemeData] (and an [AuthTheme] theme extension if present).
  final AuthTheme? theme;

  /// Observable auth state. Hosts can listen to it directly.
  final AuthController controller;

  /// Restores any persisted session. Safe to call more than once.
  Future<void> initialize() => controller.restoreSession();

  void dispose() => controller.dispose();

  /// Looks up the nearest [AuthSdk]. Throws a descriptive error when the
  /// widget is not below an [AuthSdkScope].
  static AuthSdk of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_AuthSdkInherited>();
    assert(scope != null, 'AuthSdk.of() called without an AuthSdkScope ancestor.');
    if (scope == null) {
      throw FlutterError('AuthSdk.of() called without an AuthSdkScope ancestor.');
    }
    return scope.sdk;
  }

  static AuthSdk? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AuthSdkInherited>()?.sdk;
}

/// Injects an [AuthSdk] into the widget tree.
class AuthSdkScope extends StatelessWidget {
  const AuthSdkScope({super.key, required this.sdk, required this.child});

  final AuthSdk sdk;
  final Widget child;

  @override
  Widget build(BuildContext context) => _AuthSdkInherited(sdk: sdk, child: child);
}

class _AuthSdkInherited extends InheritedWidget {
  const _AuthSdkInherited({required this.sdk, required super.child});

  final AuthSdk sdk;

  @override
  bool updateShouldNotify(_AuthSdkInherited oldWidget) => sdk != oldWidget.sdk;
}
