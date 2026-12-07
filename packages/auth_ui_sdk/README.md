# auth_ui_sdk

Drop-in, backend-agnostic authentication UI for Flutter apps: **sign in**, **sign up**
and **forgot password**, with validation, loading/error states, autofill, accessibility,
dark mode and responsive layout built in.

The SDK owns the **UI and session state**. Your app owns the **backend**: you inject an
`AuthRepository` and the SDK never talks to a network itself.

```
┌──────────────── Host app ────────────────┐
│  AuthRepository impl (REST/Firebase/…)   │──┐ injected
│  AuthConfig · AuthStrings · AuthTheme    │──┤
│  onEvent (analytics)                     │──┘
└──────────────────────────────────────────┘
                    │
┌──────────────── auth_ui_sdk ─────────────┐
│ AuthSdk ─► AuthController (ChangeNotifier)│
│ AuthSdkScope (InheritedWidget injection)  │
│ AuthGate ─► AuthFlow ─► SignIn/SignUp/    │
│                          ForgotPassword   │
└──────────────────────────────────────────┘
```

No third-party state-management library is required — the SDK uses `ChangeNotifier`, so it
works alongside Provider, Riverpod, Bloc, GetX, etc.

## 1. Add the dependency

Pick one, depending on how you distribute the SDK:

```yaml
dependencies:
  # Monorepo / local development
  auth_ui_sdk:
    path: ../app_sdk/packages/auth_ui_sdk

  # Private git repository (recommended for internal SDKs) — pin a tag
  auth_ui_sdk:
    git:
      url: git@github.com:your-org/app_sdk.git
      path: packages/auth_ui_sdk
      ref: auth_ui_sdk-v0.1.0

  # Private pub server (e.g. cloudsmith, onepub, JFrog)
  auth_ui_sdk:
    hosted: https://your-pub-server.example.com
    version: ^0.1.0
```

The SDK depends on `material_ui` (Flutter ≥ 3.47).

## 2. Implement your backend

```dart
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api, this._storage);
  final MyApiClient _api;
  final MyTokenStorage _storage;

  @override
  Future<AuthUser?> currentUser() async {
    final token = await _storage.read();
    if (token == null) return null;
    final me = await _api.me(token);
    return AuthUser(id: me.id, email: me.email, displayName: me.name, accessToken: token);
  }

  @override
  Future<AuthUser> signInWithEmail({required String email, required String password}) async {
    try {
      final res = await _api.login(email, password);
      await _storage.write(res.token);
      return AuthUser(id: res.user.id, email: res.user.email, accessToken: res.token);
    } on ApiError catch (e) {
      // Map backend errors to SDK codes so the UI shows the right message.
      throw AuthException(switch (e.status) {
        401 => AuthErrorCode.invalidCredentials,
        429 => AuthErrorCode.tooManyRequests,
        _ => AuthErrorCode.unknown,
      }, message: e.message, cause: e);
    } on SocketException catch (e) {
      throw AuthException(AuthErrorCode.network, cause: e);
    }
  }

  // signUpWithEmail, sendPasswordResetEmail, signOut ...
}
```

Any non-`AuthException` error is wrapped as `AuthErrorCode.unknown`, so the UI never crashes.
For demos and tests use the bundled `InMemoryAuthRepository`.

## 3. Initialise and inject

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authSdk = AuthSdk(
    repository: ApiAuthRepository(api, storage),
    config: const AuthConfig(appName: 'Acme', requireDisplayName: true),
    onEvent: (event) => switch (event) {
      SignedIn(:final user, :final isNewUser) => analytics.login(user.id, isNewUser),
      AuthFailed(:final action, :final error) => analytics.error(action, error.code.name),
      _ => null,
    },
  );
  await authSdk.initialize(); // restores the saved session

  runApp(AuthSdkScope(sdk: authSdk, child: const MyApp()));
}
```

## 4. Use it

**Gate the whole app** (shows the auth flow when signed out, your app when signed in):

```dart
MaterialApp(
  home: AuthGate(authenticatedBuilder: (context, user) => HomePage(user: user)),
);
```

**Or push it on demand** (e.g. "log in to continue" from a guest screen):

```dart
final user = await AuthFlow.push(context);            // null if dismissed
final user = await AuthFlow.push(context, initialPage: AuthPage.signUp);
```

**Or embed individual screens** in your own router (go_router, auto_route…):
`SignInScreen`, `SignUpScreen`, `ForgotPasswordScreen` expose navigation callbacks.

**Access session state anywhere:**

```dart
final auth = AuthSdk.of(context).controller;
auth.state.isAuthenticated;
auth.currentUser?.accessToken;
await auth.signOut();
// Rebuild on changes: ListenableBuilder(listenable: auth, builder: ...)
```

## Customisation

| What | How |
|---|---|
| Feature flags | `AuthConfig(enableSignUp:, enableForgotPassword:, requireDisplayName:, minPasswordLength:, requireStrongPassword:)` |
| Branding | `AuthConfig(logo: Image.asset(...), appName: ...)` |
| Terms / privacy | `AuthConfig(termsUrl:, privacyUrl:, onOpenUrl: (url) => launchUrlString(url))` |
| Colours, radii, layout | `AuthTheme(...)` passed to `AuthSdk(theme:)` **or** `ThemeData(extensions: [AuthTheme(...)])`. Unset colours fall back to your `ColorScheme`. |
| Copy / localisation | `AuthSdk(strings: AuthStrings(signInTitle: 'Bienvenue', ...))` — every string is overridable; `errorPasswordTooShort` supports `{min}`. |

## Testing in host apps

All interactive widgets have stable keys (`auth.signIn.email`, `auth.signIn.password`,
`auth.signIn.submit`, `auth.signUp.*`, `auth.forgot.*`) for widget and integration tests.
Use `InMemoryAuthRepository(latency: Duration.zero, seedUsers: {...})` to avoid real I/O.

## Development

```bash
cd packages/auth_ui_sdk
flutter pub get
flutter analyze
flutter test
```

Versioning follows semver; record changes in `CHANGELOG.md` and tag releases
`auth_ui_sdk-vX.Y.Z` so consumers can pin them.
