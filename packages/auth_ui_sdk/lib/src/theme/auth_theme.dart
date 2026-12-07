import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../core/auth_sdk.dart';

/// Visual customisation for the auth screens.
///
/// Every colour is optional and falls back to the host's [ColorScheme], so
/// the SDK blends into any app by default. Provide it either via
/// `AuthSdk(theme: ...)` or as a theme extension:
/// `ThemeData(extensions: [AuthTheme(...)])`.
@immutable
class AuthTheme extends ThemeExtension<AuthTheme> {
  const AuthTheme({
    this.primaryColor,
    this.backgroundColor,
    this.surfaceColor,
    this.errorColor,
    this.cornerRadius = 16,
    this.fieldRadius = 12,
    this.buttonHeight = 52,
    this.maxContentWidth = 440,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
    this.showCard = false,
    this.titleStyle,
    this.subtitleStyle,
  });

  final Color? primaryColor;
  final Color? backgroundColor;

  /// Card colour when [showCard] is true.
  final Color? surfaceColor;
  final Color? errorColor;
  final double cornerRadius;
  final double fieldRadius;
  final double buttonHeight;

  /// Keeps forms readable on tablets / web.
  final double maxContentWidth;
  final EdgeInsets contentPadding;

  /// Wraps the form in an elevated card (nice on wide screens).
  final bool showCard;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;

  /// Resolves in priority: [AuthSdk.theme] → ThemeData extension → defaults.
  static AuthTheme of(BuildContext context) =>
      AuthSdk.maybeOf(context)?.theme ?? Theme.of(context).extension<AuthTheme>() ?? const AuthTheme();

  Color primary(BuildContext context) => primaryColor ?? Theme.of(context).colorScheme.primary;
  Color background(BuildContext context) => backgroundColor ?? Theme.of(context).colorScheme.surface;
  Color surface(BuildContext context) => surfaceColor ?? Theme.of(context).colorScheme.surfaceContainerLow;
  Color error(BuildContext context) => errorColor ?? Theme.of(context).colorScheme.error;

  @override
  AuthTheme copyWith({
    Color? primaryColor,
    Color? backgroundColor,
    Color? surfaceColor,
    Color? errorColor,
    double? cornerRadius,
    double? fieldRadius,
    double? buttonHeight,
    double? maxContentWidth,
    EdgeInsets? contentPadding,
    bool? showCard,
    TextStyle? titleStyle,
    TextStyle? subtitleStyle,
  }) {
    return AuthTheme(
      primaryColor: primaryColor ?? this.primaryColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      errorColor: errorColor ?? this.errorColor,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      fieldRadius: fieldRadius ?? this.fieldRadius,
      buttonHeight: buttonHeight ?? this.buttonHeight,
      maxContentWidth: maxContentWidth ?? this.maxContentWidth,
      contentPadding: contentPadding ?? this.contentPadding,
      showCard: showCard ?? this.showCard,
      titleStyle: titleStyle ?? this.titleStyle,
      subtitleStyle: subtitleStyle ?? this.subtitleStyle,
    );
  }

  @override
  AuthTheme lerp(AuthTheme? other, double t) {
    if (other == null) return this;
    return AuthTheme(
      primaryColor: Color.lerp(primaryColor, other.primaryColor, t),
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t),
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t),
      errorColor: Color.lerp(errorColor, other.errorColor, t),
      cornerRadius: lerpDouble(cornerRadius, other.cornerRadius, t)!,
      fieldRadius: lerpDouble(fieldRadius, other.fieldRadius, t)!,
      buttonHeight: lerpDouble(buttonHeight, other.buttonHeight, t)!,
      maxContentWidth: lerpDouble(maxContentWidth, other.maxContentWidth, t)!,
      contentPadding: EdgeInsets.lerp(contentPadding, other.contentPadding, t)!,
      showCard: t < 0.5 ? showCard : other.showCard,
      titleStyle: TextStyle.lerp(titleStyle, other.titleStyle, t),
      subtitleStyle: TextStyle.lerp(subtitleStyle, other.subtitleStyle, t),
    );
  }
}
