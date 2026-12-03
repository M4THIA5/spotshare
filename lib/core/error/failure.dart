/// Erreur métier renvoyée par les repositories.
///
/// Les data sources lèvent des exceptions techniques (Firebase, HTTP, SQLite) ;
/// le repository les convertit en [Failure]. Au-dessus du repository, plus
/// aucune exception technique ne circule : l'UI fait un `switch` exhaustif
/// sur cette hiérarchie scellée.
///
/// Dart pur : importable depuis `domain`.
sealed class Failure {
  const Failure();

  /// Deux échecs sans champ sont égaux s'ils sont du même type.
  @override
  bool operator ==(Object other) => other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;
}

/// Pas de réseau, timeout, ou `429` du Worker.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// Document absent ou `404`.
final class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// `permission-denied` Firestore, `401` / `403` du Worker.
final class PermissionFailure extends Failure {
  const PermissionFailure();
}

/// Erreur Firebase Auth, identifiée par son [code]
/// (`invalid-credential`, `email-already-in-use`…).
final class AuthFailure extends Failure {
  const AuthFailure(this.code);

  final String code;

  @override
  bool operator ==(Object other) => other is AuthFailure && other.code == code;

  @override
  int get hashCode => Object.hash(AuthFailure, code);
}

/// Donnée invalide (contrôle du domaine ou `400` du Worker) sur [field].
final class ValidationFailure extends Failure {
  const ValidationFailure(this.field);

  final String field;

  @override
  bool operator ==(Object other) =>
      other is ValidationFailure && other.field == field;

  @override
  int get hashCode => Object.hash(ValidationFailure, field);
}

/// Toute autre erreur.
final class UnknownFailure extends Failure {
  const UnknownFailure();
}
