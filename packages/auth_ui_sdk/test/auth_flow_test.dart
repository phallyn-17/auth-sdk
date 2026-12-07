import 'package:auth_ui_sdk/auth_ui_sdk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late InMemoryAuthRepository repo;
  late AuthSdk sdk;

  Future<void> pumpApp(WidgetTester tester, {AuthConfig config = const AuthConfig()}) async {
    repo = InMemoryAuthRepository(latency: Duration.zero, seedUsers: {'demo@example.com': 'password1'});
    sdk = AuthSdk(repository: repo, config: config);
    await sdk.initialize();
    await tester.pumpWidget(
      AuthSdkScope(
        sdk: sdk,
        child: MaterialApp(
          home: AuthGate(
            authenticatedBuilder: (context, user) => Scaffold(
              body: Column(children: [
                Text('Hello ${user.email}'),
                TextButton(onPressed: sdk.controller.signOut, child: const Text('Logout')),
              ]),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('validation errors are shown and nothing is submitted', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('auth.signIn.submit')));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsNWidgets(2));
    expect(sdk.controller.state.isAuthenticated, isFalse);
  });

  testWidgets('wrong password shows banner; correct password enters app; logout returns', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('auth.signIn.email')), 'demo@example.com');
    await tester.enterText(find.byKey(const Key('auth.signIn.password')), 'nope');
    await tester.tap(find.byKey(const Key('auth.signIn.submit')));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect email or password'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('auth.signIn.password')), 'password1');
    await tester.tap(find.byKey(const Key('auth.signIn.submit')));
    await tester.pumpAndSettle();
    expect(find.text('Hello demo@example.com'), findsOneWidget);

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth.signIn.submit')), findsOneWidget);
  });

  testWidgets('sign up flow creates account and signs in', (tester) async {
    await pumpApp(tester, config: const AuthConfig(requireDisplayName: true));
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('auth.signUp.name')), 'Jane');
    await tester.enterText(find.byKey(const Key('auth.signUp.email')), 'jane@example.com');
    await tester.enterText(find.byKey(const Key('auth.signUp.password')), 'abcdefg1');
    await tester.enterText(find.byKey(const Key('auth.signUp.confirm')), 'mismatch1');
    await tester.ensureVisible(find.byKey(const Key('auth.signUp.submit')));
    await tester.tap(find.byKey(const Key('auth.signUp.submit')));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('auth.signUp.confirm')), 'abcdefg1');
    await tester.ensureVisible(find.byKey(const Key('auth.signUp.submit')));
    await tester.tap(find.byKey(const Key('auth.signUp.submit')));
    await tester.pumpAndSettle();
    expect(find.text('Hello jane@example.com'), findsOneWidget);
  });

  testWidgets('forgot password prefills email and confirms', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('auth.signIn.email')), 'demo@example.com');
    await tester.tap(find.byKey(const Key('auth.signIn.forgot')));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, 'demo@example.com'), findsOneWidget);
    await tester.tap(find.byKey(const Key('auth.forgot.submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth.forgot.sent')), findsOneWidget);
    expect(repo.resetRequests, ['demo@example.com']);

    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth.signIn.submit')), findsOneWidget);
  });

  testWidgets('feature flags hide sign up and forgot password', (tester) async {
    await pumpApp(tester, config: const AuthConfig(enableSignUp: false, enableForgotPassword: false));
    expect(find.text('Sign up'), findsNothing);
    expect(find.byKey(const Key('auth.signIn.forgot')), findsNothing);
  });
}
