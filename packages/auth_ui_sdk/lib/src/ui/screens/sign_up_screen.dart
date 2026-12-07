import 'package:flutter/services.dart' show TextInput;
import 'package:material_ui/material_ui.dart';

import '../../core/auth_sdk.dart';
import '../../domain/auth_user.dart';
import '../../utils/validators.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_form_mixin.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.onSignInTap, this.onSignedUp, this.onBack});

  final VoidCallback? onSignInTap;
  final ValueChanged<AuthUser>? onSignedUp;
  final VoidCallback? onBack;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> with AuthFormMixin {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    AuthUser? user;
    final ok = await submit(() async {
      user = await sdk.controller.signUp(
        email: _email.text,
        password: _password.text,
        displayName: sdk.config.requireDisplayName ? _name.text : null,
      );
    });
    if (ok && user != null) {
      TextInput.finishAutofillContext();
      widget.onSignedUp?.call(user!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = sdk.strings;
    final config = sdk.config;
    final v = AuthValidators(s, config);

    return AuthScaffold(
      title: s.signUpTitle,
      subtitle: s.signUpSubtitle,
      onBack: widget.onBack,
      showHeader: widget.onBack == null,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (errorMessage != null) ...[
              AuthMessageBanner(message: errorMessage!),
              const SizedBox(height: 16),
            ],
            if (config.requireDisplayName) ...[
              AuthTextField(
                key: const Key('auth.signUp.name'),
                controller: _name,
                label: s.displayNameLabel,
                enabled: !busy,
                validator: v.required,
                prefixIcon: Icons.person_outline,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: 16),
            ],
            AuthTextField(
              key: const Key('auth.signUp.email'),
              controller: _email,
              label: s.emailLabel,
              enabled: !busy,
              validator: v.email,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: 16),
            AuthPasswordField(
              key: const Key('auth.signUp.password'),
              controller: _password,
              label: s.passwordLabel,
              enabled: !busy,
              validator: v.newPassword,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
            ),
            const SizedBox(height: 16),
            AuthPasswordField(
              key: const Key('auth.signUp.confirm'),
              controller: _confirm,
              label: s.confirmPasswordLabel,
              enabled: !busy,
              validator: v.confirmPassword(() => _password.text),
              autofillHints: const [AutofillHints.newPassword],
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              key: const Key('auth.signUp.submit'),
              label: s.signUpButton,
              isLoading: busy,
              onPressed: _submit,
            ),
            if (config.termsUrl != null && config.onOpenUrl != null) ...[
              const SizedBox(height: 16),
              _TermsNotice(),
            ],
            const SizedBox(height: 24),
            AuthSwitchPrompt(
              prompt: s.haveAccountPrompt,
              action: s.signInLink,
              onTap: busy ? null : widget.onSignInTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _TermsNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final sdk = AuthSdk.of(context);
    final s = sdk.strings;
    final c = sdk.config;
    final small = Theme.of(context).textTheme.bodySmall;
    Widget link(String label, String url) => InkWell(
          onTap: () => c.onOpenUrl!(url),
          child: Text(label, style: small?.copyWith(decoration: TextDecoration.underline)),
        );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      children: [
        Text(s.termsPrefix, style: small),
        link(s.termsLink, c.termsUrl!),
        if (c.privacyUrl != null) ...[
          Text(s.andWord, style: small),
          link(s.privacyLink, c.privacyUrl!),
        ],
      ],
    );
  }
}
