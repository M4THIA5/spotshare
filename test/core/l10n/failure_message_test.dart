import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/l10n/failure_message.dart';
import 'package:spotshare/l10n/app_localizations_en.dart';
import 'package:spotshare/l10n/app_localizations_fr.dart';

void main() {
  final fr = AppLocalizationsFr();
  final en = AppLocalizationsEn();

  test('chaque Failure a son message traduit (FR)', () {
    expect(const NetworkFailure().message(fr), fr.errorNetwork);
    expect(const NotFoundFailure().message(fr), fr.errorNotFound);
    expect(const PermissionFailure().message(fr), fr.errorPermission);
    expect(const AuthFailure('x').message(fr), fr.errorAuth);
    expect(const ValidationFailure('title').message(fr), fr.errorValidation);
    expect(const UnknownFailure().message(fr), fr.errorUnknown);
  });

  test('AuthFailure : message précis selon le code Firebase', () {
    final expected = {
      'invalid-email': fr.authInvalidEmail,
      'invalid-credential': fr.errorAuthCredential,
      'wrong-password': fr.errorAuthCredential,
      'user-not-found': fr.errorAuthCredential,
      'email-already-in-use': fr.errorAuthEmailInUse,
      'weak-password': fr.errorAuthWeakPassword,
      'user-disabled': fr.errorAuthUserDisabled,
      'too-many-requests': fr.errorAuthTooManyRequests,
      'requires-recent-login': fr.errorAuthRecentLogin,
      'network-request-failed': fr.errorNetwork,
    };

    for (final MapEntry(key: code, value: message) in expected.entries) {
      expect(AuthFailure(code).message(fr), message, reason: code);
    }
  });

  test('le message suit la langue', () {
    expect(const NetworkFailure().message(fr), 'Hors connexion');
    expect(const NetworkFailure().message(en), "You're offline");
  });
}
