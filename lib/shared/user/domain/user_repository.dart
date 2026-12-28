import 'user_profile.dart';

/// Accès aux profils des utilisateurs.
///
/// Toute erreur est une `Failure` (`core/error/failure.dart`), jamais une
/// exception Firebase.
abstract interface class UserRepository {
  /// Profil [uid], mis à jour en temps réel. Émet `null` si le profil
  /// n'existe pas (compte supprimé, ou pas encore créé au premier login).
  Stream<UserProfile?> watchProfile(String uid);

  /// Crée [profile] ; ne fait rien si un profil existe déjà pour cet id.
  Future<void> createProfileIfAbsent(UserProfile profile);
}
