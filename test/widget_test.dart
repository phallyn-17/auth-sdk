import 'package:app_sdk/main.dart';
import 'package:auth_ui_sdk/auth_ui_sdk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('host app signs in through the SDK and reaches HomePage', (tester) async {
    final sdk = AuthSdk(
      repository: InMemoryAuthRepository(latency: Duration.zero, seedUsers: {'demo@example.com': 'password1'}),
    );
    await sdk.initialize();
    await tester.pumpWidget(AuthSdkScope(sdk: sdk, child: const MyApp()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('auth.signIn.email')), 'demo@example.com');
    await tester.enterText(find.byKey(const Key('auth.signIn.password')), 'password1');
    await tester.tap(find.byKey(const Key('auth.signIn.submit')));
    await tester.pumpAndSettle();

    expect(find.text('Hello, demo@example.com'), findsOneWidget);
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth.signIn.submit')), findsOneWidget);
  });
}
