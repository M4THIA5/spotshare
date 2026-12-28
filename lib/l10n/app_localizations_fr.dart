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
}
