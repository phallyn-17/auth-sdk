import 'package:auth_ui_sdk/auth_ui_sdk.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const s = AuthStrings();
  const v = AuthValidators(s, AuthConfig(minPasswordLength: 8));

  test('email', () {
    expect(v.email(''), s.errorRequired);
    expect(v.email('nope'), s.errorInvalidEmail);
    expect(v.email('a@b'), s.errorInvalidEmail);
    expect(v.email(' jane.doe+x@mail.example.com '), isNull);
  });

  test('new password enforces length and strength', () {
    expect(v.newPassword(''), s.errorRequired);
    expect(v.newPassword('abc1'), 'Password must be at least 8 characters');
    expect(v.newPassword('abcdefgh'), s.errorPasswordWeak);
    expect(v.newPassword('abcdefg1'), isNull);
    const relaxed = AuthValidators(s, AuthConfig(requireStrongPassword: false));
    expect(relaxed.newPassword('abcdefgh'), isNull);
  });

  test('confirm password', () {
    final check = v.confirmPassword(() => 'secret12');
    expect(check('other'), s.errorPasswordMismatch);
    expect(check('secret12'), isNull);
  });
}
