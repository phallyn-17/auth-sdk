import 'package:flutter/foundation.dart';

import '../domain/auth_exception.dart';

/// All user-facing copy. Override any field (e.g. via [copyWith]) or provide
/// a fully translated instance for localisation.
@immutable
class AuthStrings {
  const AuthStrings({
    this.signInTitle = 'Welcome back',
    this.signInSubtitle = 'Sign in to continue',
    this.signUpTitle = 'Create account',
    this.signUpSubtitle = 'It only takes a minute',
    this.forgotPasswordTitle = 'Reset password',
    this.forgotPasswordSubtitle = "Enter your email and we'll send you a reset link",
    this.emailLabel = 'Email',
    this.passwordLabel = 'Password',
    this.confirmPasswordLabel = 'Confirm password',
    this.displayNameLabel = 'Full name',
    this.signInButton = 'Sign in',
    this.signUpButton = 'Create account',
    this.sendResetLinkButton = 'Send reset link',
    this.forgotPasswordLink = 'Forgot password?',
    this.noAccountPrompt = "Don't have an account?",
    this.haveAccountPrompt = 'Already have an account?',
    this.signUpLink = 'Sign up',
    this.signInLink = 'Sign in',
    this.backToSignIn = 'Back to sign in',
    this.resetLinkSent = 'If an account exists for that email, a reset link is on its way.',
    this.termsPrefix = 'By continuing you agree to our',
    this.termsLink = 'Terms',
    this.andWord = 'and',
    this.privacyLink = 'Privacy Policy',
    this.showPassword = 'Show password',
    this.hidePassword = 'Hide password',
    this.errorRequired = 'This field is required',
    this.errorInvalidEmail = 'Enter a valid email address',
    this.errorPasswordTooShort = 'Password must be at least {min} characters',
    this.errorPasswordWeak = 'Use at least one letter and one number',
    this.errorPasswordMismatch = 'Passwords do not match',
    this.errorInvalidCredentials = 'Incorrect email or password',
    this.errorEmailInUse = 'An account with this email already exists',
    this.errorUserNotFound = 'No account found for this email',
    this.errorWeakPassword = 'Please choose a stronger password',
    this.errorNetwork = 'Network error. Check your connection and try again',
    this.errorTooManyRequests = 'Too many attempts. Please try again later',
    this.errorUnknown = 'Something went wrong. Please try again',
  });

  final String signInTitle;
  final String signInSubtitle;
  final String signUpTitle;
  final String signUpSubtitle;
  final String forgotPasswordTitle;
  final String forgotPasswordSubtitle;
  final String emailLabel;
  final String passwordLabel;
  final String confirmPasswordLabel;
  final String displayNameLabel;
  final String signInButton;
  final String signUpButton;
  final String sendResetLinkButton;
  final String forgotPasswordLink;
  final String noAccountPrompt;
  final String haveAccountPrompt;
  final String signUpLink;
  final String signInLink;
  final String backToSignIn;
  final String resetLinkSent;
  final String termsPrefix;
  final String termsLink;
  final String andWord;
  final String privacyLink;
  final String showPassword;
  final String hidePassword;
  final String errorRequired;
  final String errorInvalidEmail;

  /// `{min}` is replaced with [AuthConfig.minPasswordLength].
  final String errorPasswordTooShort;
  final String errorPasswordWeak;
  final String errorPasswordMismatch;
  final String errorInvalidCredentials;
  final String errorEmailInUse;
  final String errorUserNotFound;
  final String errorWeakPassword;
  final String errorNetwork;
  final String errorTooManyRequests;
  final String errorUnknown;

  String passwordTooShort(int min) => errorPasswordTooShort.replaceAll('{min}', '$min');

  /// Maps an [AuthException] to user-facing text. Returns `null` for
  /// [AuthErrorCode.cancelled], which should be silent.
  String? messageFor(AuthException e) => switch (e.code) {
        AuthErrorCode.invalidCredentials => errorInvalidCredentials,
        AuthErrorCode.emailAlreadyInUse => errorEmailInUse,
        AuthErrorCode.userNotFound => errorUserNotFound,
        AuthErrorCode.weakPassword => errorWeakPassword,
        AuthErrorCode.network => errorNetwork,
        AuthErrorCode.tooManyRequests => errorTooManyRequests,
        AuthErrorCode.cancelled => null,
        AuthErrorCode.unknown => e.message ?? errorUnknown,
      };

  AuthStrings copyWith({
    String? signInTitle,
    String? signInSubtitle,
    String? signUpTitle,
    String? signUpSubtitle,
    String? signInButton,
    String? signUpButton,
  }) {
    return AuthStrings(
      signInTitle: signInTitle ?? this.signInTitle,
      signInSubtitle: signInSubtitle ?? this.signInSubtitle,
      signUpTitle: signUpTitle ?? this.signUpTitle,
      signUpSubtitle: signUpSubtitle ?? this.signUpSubtitle,
      forgotPasswordTitle: forgotPasswordTitle,
      forgotPasswordSubtitle: forgotPasswordSubtitle,
      emailLabel: emailLabel,
      passwordLabel: passwordLabel,
      confirmPasswordLabel: confirmPasswordLabel,
      displayNameLabel: displayNameLabel,
      signInButton: signInButton ?? this.signInButton,
      signUpButton: signUpButton ?? this.signUpButton,
      sendResetLinkButton: sendResetLinkButton,
      forgotPasswordLink: forgotPasswordLink,
      noAccountPrompt: noAccountPrompt,
      haveAccountPrompt: haveAccountPrompt,
      signUpLink: signUpLink,
      signInLink: signInLink,
      backToSignIn: backToSignIn,
      resetLinkSent: resetLinkSent,
      termsPrefix: termsPrefix,
      termsLink: termsLink,
      andWord: andWord,
      privacyLink: privacyLink,
      showPassword: showPassword,
      hidePassword: hidePassword,
      errorRequired: errorRequired,
      errorInvalidEmail: errorInvalidEmail,
      errorPasswordTooShort: errorPasswordTooShort,
      errorPasswordWeak: errorPasswordWeak,
      errorPasswordMismatch: errorPasswordMismatch,
      errorInvalidCredentials: errorInvalidCredentials,
      errorEmailInUse: errorEmailInUse,
      errorUserNotFound: errorUserNotFound,
      errorWeakPassword: errorWeakPassword,
      errorNetwork: errorNetwork,
      errorTooManyRequests: errorTooManyRequests,
      errorUnknown: errorUnknown,
    );
  }
}
