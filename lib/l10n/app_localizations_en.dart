// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Retry';

  @override
  String get errorNetwork => 'You\'re offline';

  @override
  String get errorNotFound => 'This spot no longer exists';

  @override
  String get errorPermission => 'Action not allowed';

  @override
  String get errorAuth => 'Authentication failed';

  @override
  String get errorValidation => 'Invalid data';

  @override
  String get errorUnknown => 'Something went wrong';

  @override
  String get tabFeed => 'Feed';

  @override
  String get tabMap => 'Map';

  @override
  String get tabDashboard => 'My spots';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get backToHome => 'Back to home';
}
