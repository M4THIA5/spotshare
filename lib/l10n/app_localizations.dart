import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Libellé d'accessibilité de l'indicateur de chargement.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get loading;

  /// Bouton pour relancer une action en erreur.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// NetworkFailure : pas de réseau, timeout, 429.
  ///
  /// In fr, this message translates to:
  /// **'Hors connexion'**
  String get errorNetwork;

  /// NotFoundFailure : document absent, 404.
  ///
  /// In fr, this message translates to:
  /// **'Ce spot n\'existe plus'**
  String get errorNotFound;

  /// PermissionFailure : permission-denied, 401, 403.
  ///
  /// In fr, this message translates to:
  /// **'Action non autorisée'**
  String get errorPermission;

  /// AuthFailure : message générique, affiné par code dans AU1.
  ///
  /// In fr, this message translates to:
  /// **'Échec de l\'authentification'**
  String get errorAuth;

  /// ValidationFailure : message générique (le détail s'affiche sous le champ).
  ///
  /// In fr, this message translates to:
  /// **'Données invalides'**
  String get errorValidation;

  /// UnknownFailure : toute autre erreur.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get errorUnknown;

  /// Filtre de catégorie : aucune restriction.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get categoryAll;

  /// SpotCategory.cafe
  ///
  /// In fr, this message translates to:
  /// **'Café'**
  String get categoryCafe;

  /// SpotCategory.viewpoint
  ///
  /// In fr, this message translates to:
  /// **'Point de vue'**
  String get categoryViewpoint;

  /// SpotCategory.streetArt
  ///
  /// In fr, this message translates to:
  /// **'Street art'**
  String get categoryStreetArt;

  /// SpotCategory.restaurant
  ///
  /// In fr, this message translates to:
  /// **'Restaurant'**
  String get categoryRestaurant;

  /// SpotCategory.park
  ///
  /// In fr, this message translates to:
  /// **'Parc'**
  String get categoryPark;

  /// Option de rayon de recherche sur la carte.
  ///
  /// In fr, this message translates to:
  /// **'{km} km'**
  String mapRadiusKm(int km);

  /// Libellé d'accessibilité du sélecteur de rayon.
  ///
  /// In fr, this message translates to:
  /// **'Rayon de recherche'**
  String get mapRadiusLabel;

  /// Carte : aucun résultat pour le rayon et la catégorie choisis.
  ///
  /// In fr, this message translates to:
  /// **'Aucun spot dans ce rayon'**
  String get mapNoSpots;

  /// Aperçu d'un marqueur : ouvre la fiche lieu.
  ///
  /// In fr, this message translates to:
  /// **'Voir la fiche'**
  String get mapOpenSpot;

  /// Aperçu d'un marqueur : bouton de fermeture.
  ///
  /// In fr, this message translates to:
  /// **'Fermer l\'aperçu'**
  String get mapClosePreview;

  /// Attribution obligatoire des tuiles OSM.
  ///
  /// In fr, this message translates to:
  /// **'© contributeurs OpenStreetMap'**
  String get mapAttribution;

  /// Note moyenne d'un spot.
  ///
  /// In fr, this message translates to:
  /// **'{rating} / 5'**
  String ratingAverage(double rating);

  /// Onglet 1 : feed vertical.
  ///
  /// In fr, this message translates to:
  /// **'Fil'**
  String get tabFeed;

  /// Onglet 2 : vue carte.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get tabMap;

  /// Onglet 3 : mes spots et mes favoris.
  ///
  /// In fr, this message translates to:
  /// **'Mes spots'**
  String get tabDashboard;

  /// Titre de la page affichée pour une route inconnue.
  ///
  /// In fr, this message translates to:
  /// **'Page introuvable'**
  String get pageNotFound;

  /// Bouton de la page introuvable, vers le feed.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'accueil'**
  String get backToHome;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
