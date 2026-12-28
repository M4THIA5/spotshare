import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/auth/domain/credentials.dart';

void main() {
  for (final email in ['camille@example.com', 'a.b+c@sub.example.fr']) {
    test('email accepté : $email', () => expect(isValidEmail(email), isTrue));
  }

  for (final email in [
    '',
    'camille',
    'camille@',
    '@example.com',
    'a@b',
    'a b@c.fr',
    'a@b@c.fr',
  ]) {
    test('email refusé : "$email"', () => expect(isValidEmail(email), isFalse));
  }

  test('nouveau mot de passe : 8 caractères au moins', () {
    expect(isValidNewPassword('1234567'), isFalse);
    expect(isValidNewPassword('12345678'), isTrue);
  });
}
