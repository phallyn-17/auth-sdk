import 'package:material_ui/material_ui.dart';

import '../domain/auth_user.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/sign_up_screen.dart';

enum AuthPage { signIn, signUp, forgotPassword }

/// Self-contained sign in / sign up / forgot password flow.
///
/// Handles its own internal navigation (including the Android back button)
/// so it can be dropped anywhere: as `home`, pushed as a route, or shown in a
/// modal. Requires an [AuthSdkScope] ancestor.
class AuthFlow extends StatefulWidget {
  const AuthFlow({super.key, this.initialPage = AuthPage.signIn, this.onAuthenticated});

  final AuthPage initialPage;

  /// Called after a successful sign in or sign up. Use it to pop a pushed
  /// [AuthFlow]; not needed when using [AuthGate].
  final ValueChanged<AuthUser>? onAuthenticated;

  /// Pushes the flow as a full-screen route and completes with the signed-in
  /// user, or `null` if the user backs out.
  static Future<AuthUser?> push(BuildContext context, {AuthPage initialPage = AuthPage.signIn}) {
    return Navigator.of(context).push<AuthUser>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (routeContext) => AuthFlow(
          initialPage: initialPage,
          onAuthenticated: (user) => Navigator.of(routeContext).pop(user),
        ),
      ),
    );
  }

  @override
  State<AuthFlow> createState() => _AuthFlowState();
}

class _AuthFlowState extends State<AuthFlow> {
  late AuthPage _page = widget.initialPage;
  String? _prefillEmail;

  void _go(AuthPage page, {String? email}) => setState(() {
        _page = page;
        if (email != null && email.isNotEmpty) _prefillEmail = email;
      });

  void _backToSignIn() => _go(AuthPage.signIn);

  @override
  Widget build(BuildContext context) {
    final Widget child = switch (_page) {
      AuthPage.signIn => SignInScreen(
          key: const ValueKey(AuthPage.signIn),
          initialEmail: _prefillEmail,
          onSignUpTap: () => _go(AuthPage.signUp),
          onForgotPasswordTap: (email) => _go(AuthPage.forgotPassword, email: email),
          onSignedIn: widget.onAuthenticated,
        ),
      AuthPage.signUp => SignUpScreen(
          key: const ValueKey(AuthPage.signUp),
          onBack: _backToSignIn,
          onSignInTap: _backToSignIn,
          onSignedUp: widget.onAuthenticated,
        ),
      AuthPage.forgotPassword => ForgotPasswordScreen(
          key: const ValueKey(AuthPage.forgotPassword),
          initialEmail: _prefillEmail,
          onBack: _backToSignIn,
        ),
    };

    return PopScope(
      // Only let the system pop the whole flow from the sign-in page.
      canPop: _page == AuthPage.signIn,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToSignIn();
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(animation),
            child: child,
          ),
        ),
        child: child,
      ),
    );
  }
}
