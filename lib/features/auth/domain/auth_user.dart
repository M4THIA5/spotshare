/// Compte connecté (session Firebase Auth).
///
/// Distinct du profil public `UserProfile`, qui vit dans Firestore et existe
/// aussi pour les autres utilisateurs.
final class AuthUser {
  const AuthUser({required this.id, this.email, this.displayName});

  /// `uid` Firebase Auth, aussi id du document `users/{uid}`.
  final String id;
  final String? email;

  /// Nom fourni par Google, `null` pour un compte email / mot de passe.
  final String? displayName;

  @override
  bool operator ==(Object other) =>
      other is AuthUser &&
      other.id == id &&
      other.email == email &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(id, email, displayName);
}
