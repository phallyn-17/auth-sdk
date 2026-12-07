import 'package:material_ui/material_ui.dart';

import '../core/auth_sdk.dart';
import '../domain/auth_user.dart';
import '../state/auth_state.dart';
import 'auth_flow.dart';

/// Shows [AuthFlow] while signed out and [authenticatedBuilder] once signed
/// in, reacting automatically to sign in / sign out.
///
/// ```dart
/// home: AuthGate(authenticatedBuilder: (context, user) => HomePage(user: user)),
/// ```
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.authenticatedBuilder,
    this.loadingBuilder,
    this.unauthenticatedBuilder,
  });

  final Widget Function(BuildContext context, AuthUser user) authenticatedBuilder;

  /// Shown while the session is being restored. Defaults to a spinner.
  final WidgetBuilder? loadingBuilder;

  /// Replace the default [AuthFlow] (e.g. with a custom onboarding).
  final WidgetBuilder? unauthenticatedBuilder;

  @override
  Widget build(BuildContext context) {
    final controller = AuthSdk.of(context).controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final state = controller.state;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: switch (state.status) {
            AuthStatus.unknown => KeyedSubtree(
                key: const ValueKey(AuthStatus.unknown),
                child: loadingBuilder?.call(context) ??
                    const Scaffold(body: Center(child: CircularProgressIndicator())),
              ),
            AuthStatus.unauthenticated => KeyedSubtree(
                key: const ValueKey(AuthStatus.unauthenticated),
                child: unauthenticatedBuilder?.call(context) ?? const AuthFlow(),
              ),
            AuthStatus.authenticated => KeyedSubtree(
                key: ValueKey(state.user!.id),
                child: authenticatedBuilder(context, state.user!),
              ),
          },
        );
      },
    );
  }
}
