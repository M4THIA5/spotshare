/// Configuration publique de l'app, injectée à la compilation par
/// `flutter run --dart-define-from-file=.env` (modèle : `.env.example`).
///
/// Aucun secret ici : ces valeurs finissent dans le binaire.
abstract final class Env {
  /// `true` en développement : Auth et Firestore pointent vers les émulateurs.
  static const bool useFirebaseEmulator = bool.fromEnvironment(
    'USE_FIREBASE_EMULATOR',
  );

  /// Hôte des émulateurs (`10.0.2.2` = machine hôte vue depuis l'émulateur Android).
  static const String emulatorHost = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: '10.0.2.2',
  );

  /// URL du Cloudflare Worker (signature d'upload, géocodage).
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Nom du cloud Cloudinary, utilisé pour construire les URLs d'images.
  static const String cloudinaryCloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
  );

  /// Hôte des liens de partage `https://<host>/spots/<id>`.
  static const String deepLinkHost = String.fromEnvironment('DEEP_LINK_HOST');
}
