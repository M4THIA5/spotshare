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

  test('le message suit la langue', () {
    expect(const NetworkFailure().message(fr), 'Hors connexion');
    expect(const NetworkFailure().message(en), "You're offline");
  });
}
