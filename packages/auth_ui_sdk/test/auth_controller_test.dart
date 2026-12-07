import 'package:auth_ui_sdk/auth_ui_sdk.dart';
import 'package:flutter_test/flutter_test.dart';

class _ThrowingRepo extends InMemoryAuthRepository {
  _ThrowingRepo() : super(latency: Duration.zero);
  @override
  Future<AuthUser> signInWithEmail({required String email, required String password}) =>
      throw StateError('boom');
}

void main() {
  late InMemoryAuthRepository repo;
  late List<AuthEvent> events;
  late AuthController controller;

  setUp(() {
    repo = InMemoryAuthRepository(latency: Duration.zero, seedUsers: {'demo@example.com': 'password1'});
    events = [];
    controller = AuthController(repository: repo, onEvent: events.add);
  });

  test('restoreSession with no user → unauthenticated', () async {
    expect(controller.state.status, AuthStatus.unknown);
    await controller.restoreSession();
    expect(controller.state.status, AuthStatus.unauthenticated);
  });

  test('sign in success emits SignedIn and authenticates', () async {
    final user = await controller.signIn(email: ' Demo@Example.com ', password: 'password1');
    expect(user.email, 'demo@example.com');
    expect(controller.state.isAuthenticated, isTrue);
    expect(events.single, isA<SignedIn>().having((e) => e.isNewUser, 'isNewUser', false));
  });

  test('sign in failure throws AuthException and emits AuthFailed', () async {
    await expectLater(
      controller.signIn(email: 'demo@example.com', password: 'wrong'),
      throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.invalidCredentials)),
    );
    expect(controller.state.isAuthenticated, isFalse);
    expect(events.single, isA<AuthFailed>());
  });

  test('unexpected exceptions are wrapped as unknown', () async {
    final c = AuthController(repository: _ThrowingRepo());
    await expectLater(
      c.signIn(email: 'a@b.co', password: 'x'),
      throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.unknown)),
    );
  });

  test('sign up then duplicate sign up fails', () async {
    await controller.signUp(email: 'new@example.com', password: 'password1', displayName: 'New');
    expect(controller.currentUser?.displayName, 'New');
    expect((events.single as SignedIn).isNewUser, isTrue);
    await expectLater(
      controller.signUp(email: 'new@example.com', password: 'password1'),
      throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.emailAlreadyInUse)),
    );
  });

  test('sign out clears state', () async {
    await controller.signIn(email: 'demo@example.com', password: 'password1');
    await controller.signOut();
    expect(controller.state.status, AuthStatus.unauthenticated);
    expect(events.last, isA<SignedOut>());
  });
}
