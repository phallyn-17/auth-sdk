import 'package:material_ui/material_ui.dart';

import '../../utils/validators.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_form_mixin.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail, this.onBack});

  final String? initialEmail;
  final VoidCallback? onBack;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> with AuthFormMixin {
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = await submit(() => sdk.controller.sendPasswordReset(email: _email.text));
    if (ok && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final s = sdk.strings;
    final v = AuthValidators(s, sdk.config);

    return AuthScaffold(
      title: s.forgotPasswordTitle,
      subtitle: s.forgotPasswordSubtitle,
      onBack: widget.onBack,
      showHeader: false,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (errorMessage != null) ...[
              AuthMessageBanner(message: errorMessage!),
              const SizedBox(height: 16),
            ],
            if (_sent) ...[
              AuthMessageBanner(key: const Key('auth.forgot.sent'), message: s.resetLinkSent, isError: false),
              const SizedBox(height: 16),
            ],
            AuthTextField(
              key: const Key('auth.forgot.email'),
              controller: _email,
              label: s.emailLabel,
              enabled: !busy,
              validator: v.email,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.send,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              key: const Key('auth.forgot.submit'),
              label: s.sendResetLinkButton,
              isLoading: busy,
              onPressed: _submit,
            ),
            if (widget.onBack != null) ...[
              const SizedBox(height: 16),
              TextButton(onPressed: busy ? null : widget.onBack, child: Text(s.backToSignIn)),
            ],
          ],
        ),
      ),
    );
  }
}
