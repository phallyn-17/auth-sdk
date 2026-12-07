import 'package:material_ui/material_ui.dart';

import '../../core/auth_sdk.dart';
import '../../theme/auth_theme.dart';

/// Shared responsive layout: centred, width-constrained, scrollable, with an
/// optional header (logo / app name), title and subtitle.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.onBack,
    this.showHeader = true,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final VoidCallback? onBack;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final theme = AuthTheme.of(context);
    final config = AuthSdk.maybeOf(context)?.config;
    final text = Theme.of(context).textTheme;

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHeader && (config?.logo != null || config?.appName != null)) ...[
          Center(
            child: config!.logo ??
                Text(
                  config.appName!,
                  style: text.titleLarge?.copyWith(color: theme.primary(context), fontWeight: FontWeight.w700),
                ),
          ),
          const SizedBox(height: 32),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            style: theme.titleStyle ?? text.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: theme.subtitleStyle ?? text.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 32),
        child,
      ],
    );

    if (theme.showCard) {
      content = Card(
        color: theme.surface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(theme.cornerRadius)),
        child: Padding(padding: const EdgeInsets.all(24), child: content),
      );
    }

    return Scaffold(
      backgroundColor: theme.background(context),
      appBar: onBack == null
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: BackButton(onPressed: onBack),
            ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: theme.contentPadding,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: theme.maxContentWidth),
              child: AutofillGroup(child: content),
            ),
          ),
        ),
      ),
    );
  }
}
