// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get loading => 'Chargement…';

  @override
  String get retry => 'Réessayer';

  @override
  String get errorNetwork => 'Hors connexion';

  @override
  String get errorNotFound => 'Ce spot n\'existe plus';

  @override
  String get errorPermission => 'Action non autorisée';

  @override
  String get errorAuth => 'Échec de l\'authentification';

  @override
  String get errorValidation => 'Données invalides';

  @override
  String get errorUnknown => 'Une erreur est survenue';

  @override
  String get tabFeed => 'Fil';

  @override
  String get tabMap => 'Carte';

  @override
  String get tabDashboard => 'Mes spots';

  @override
  String get pageNotFound => 'Page introuvable';

  @override
  String get backToHome => 'Retour à l\'accueil';

  @override
  String get signInTitle => 'Connexion';

  @override
  String get signUpTitle => 'Créer un compte';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get goToSignUp => 'Pas encore de compte ? Créez-en un';

  @override
  String get goToSignIn => 'Déjà un compte ? Connectez-vous';

  @override
  String get authEmail => 'Adresse e-mail';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authShowPassword => 'Afficher le mot de passe';

  @override
  String get authHidePassword => 'Masquer le mot de passe';

  @override
  String get authInvalidEmail => 'Adresse e-mail invalide';

  @override
  String get authPasswordRequired => 'Mot de passe obligatoire';

  @override
  String authPasswordTooShort(int min) {
    return '$min caractères minimum';
  }

  @override
  String get errorAuthCredential => 'E-mail ou mot de passe incorrect';

  @override
  String get errorAuthEmailInUse => 'Un compte existe déjà avec cette adresse';

  @override
  String get errorAuthWeakPassword => 'Mot de passe trop faible';

  @override
  String get errorAuthUserDisabled => 'Ce compte est désactivé';

  @override
  String get errorAuthTooManyRequests =>
      'Trop de tentatives, réessayez plus tard';

  @override
  String get errorAuthRecentLogin => 'Reconnectez-vous pour continuer';
}
