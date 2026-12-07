import 'package:material_ui/material_ui.dart';

import '../../core/auth_sdk.dart';
import '../../domain/auth_exception.dart';

/// Shared busy/error handling for form screens.
mixin AuthFormMixin<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();
  bool busy = false;
  String? errorMessage;

  AuthSdk get sdk => AuthSdk.of(context);

  /// Validates the form, runs [action] and maps failures to a message.
  /// Returns true on success.
  Future<bool> submit(Future<void> Function() action) async {
    if (busy) return false;
    FocusScope.of(context).unfocus();
    setState(() => errorMessage = null);
    if (!(formKey.currentState?.validate() ?? false)) return false;

    setState(() => busy = true);
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      if (mounted) setState(() => errorMessage = sdk.strings.messageFor(e));
      return false;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
