import 'package:flutter/services.dart' show TextInput;
import 'package:material_ui/material_ui.dart';

import '../../domain/auth_user.dart';
import '../../utils/validators.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_form_mixin.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    this.onSignUpTap,
    this.onForgotPasswordTap,
    this.onSignedIn,
    this.initialEmail,
  });

  final VoidCallback? onSignUpTap;
  final ValueChanged<String>? onForgotPasswordTap;
  final ValueChanged<AuthUser>? onSignedIn;
  final String? initialEmail;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> with AuthFormMixin {
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    AuthUser? user;
    final ok = await submit(() async {
      user = await sdk.controller.signIn(email: _email.text, password: _password.text);
    });
    if (ok && user != null) {
      TextInput.finishAutofillContext();
      widget.onSignedIn?.call(user!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = sdk.strings;
    final config = sdk.config;
    final v = AuthValidators(s, config);

    return AuthScaffold(
      title: s.signInTitle,
      subtitle: s.signInSubtitle,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (errorMessage != null) ...[
              AuthMessageBanner(message: errorMessage!),
              const SizedBox(height: 16),
            ],
            AuthTextField(
              key: const Key('auth.signIn.email'),
              controller: _email,
              label: s.emailLabel,
              enabled: !busy,
              validator: v.email,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email, AutofillHints.username],
            ),
            const SizedBox(height: 16),
            AuthPasswordField(
              key: const Key('auth.signIn.password'),
              controller: _password,
              label: s.passwordLabel,
              enabled: !busy,
              validator: v.loginPassword,
              onSubmitted: (_) => _submit(),
            ),
            if (config.enableForgotPassword)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const Key('auth.signIn.forgot'),
                  onPressed: busy ? null : () => widget.onForgotPasswordTap?.call(_email.text.trim()),
                  child: Text(s.forgotPasswordLink),
                ),
              )
            else
              const SizedBox(height: 16),
            const SizedBox(height: 8),
            AuthPrimaryButton(
              key: const Key('auth.signIn.submit'),
              label: s.signInButton,
              isLoading: busy,
              onPressed: _submit,
            ),
            if (config.enableSignUp) ...[
              const SizedBox(height: 24),
              AuthSwitchPrompt(
                prompt: s.noAccountPrompt,
                action: s.signUpLink,
                onTap: busy ? null : widget.onSignUpTap,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
