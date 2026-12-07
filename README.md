# app_sdk

Example host app for the **auth_ui_sdk** package in [`packages/auth_ui_sdk`](packages/auth_ui_sdk/README.md).

`lib/main.dart` shows the full integration: inject a repository, config, theme and an event
callback, then mount `AuthGate`.

```bash
flutter pub get
flutter run            # demo login: demo@example.com / password1
flutter test           # host integration test
(cd packages/auth_ui_sdk && flutter test)   # SDK tests
```
