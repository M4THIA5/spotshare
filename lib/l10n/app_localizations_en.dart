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

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signUpTitle => 'Create an account';

  @override
  String get signIn => 'Log in';

  @override
  String get signUp => 'Sign up';

  @override
  String get goToSignUp => 'No account yet? Create one';

  @override
  String get goToSignIn => 'Already have an account? Log in';

  @override
  String get authEmail => 'Email address';

  @override
  String get authPassword => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authInvalidEmail => 'Invalid email address';

  @override
  String get authPasswordRequired => 'Password required';

  @override
  String authPasswordTooShort(int min) {
    return 'At least $min characters';
  }

  @override
  String get errorAuthCredential => 'Incorrect email or password';

  @override
  String get errorAuthEmailInUse => 'An account already uses this email';

  @override
  String get errorAuthWeakPassword => 'Password is too weak';

  @override
  String get errorAuthUserDisabled => 'This account is disabled';

  @override
  String get errorAuthTooManyRequests => 'Too many attempts, try again later';

  @override
  String get errorAuthRecentLogin => 'Please log in again to continue';
}
