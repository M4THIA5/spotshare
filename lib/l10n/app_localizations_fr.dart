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
  String get categoryAll => 'Toutes';

  @override
  String get categoryCafe => 'Café';

  @override
  String get categoryViewpoint => 'Point de vue';

  @override
  String get categoryStreetArt => 'Street art';

  @override
  String get categoryRestaurant => 'Restaurant';

  @override
  String get categoryPark => 'Parc';

  @override
  String mapRadiusKm(int km) {
    return '$km km';
  }

  @override
  String get mapRadiusLabel => 'Rayon de recherche';

  @override
  String get mapNoSpots => 'Aucun spot dans ce rayon';

  @override
  String get mapOpenSpot => 'Voir la fiche';

  @override
  String get mapClosePreview => 'Fermer l\'aperçu';

  @override
  String get mapAttribution => '© contributeurs OpenStreetMap';

  @override
  String ratingAverage(double rating) {
    final intl.NumberFormat ratingNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String ratingString = ratingNumberFormat.format(rating);

    return '$ratingString / 5';
  }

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
