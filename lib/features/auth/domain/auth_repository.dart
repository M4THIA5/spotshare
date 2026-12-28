import 'auth_user.dart';

/// Session de l'utilisateur.
///
/// Toute méthode qui échoue lève une `Failure` (`core/error/failure.dart`),
/// jamais une exception Firebase.
abstract interface class AuthRepository {
  /// Utilisateur connecté, `null` si personne. Émet dès l'abonnement, puis à
  /// chaque connexion ou déconnexion.
  Stream<AuthUser?> watchUser();

  Future<void> signIn({required String email, required String password});

  /// Crée le compte et connecte l'utilisateur.
  Future<void> signUp({required String email, required String password});
}
