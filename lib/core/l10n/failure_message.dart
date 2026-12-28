import '../error/failure.dart';
import 'l10n.dart';

/// Message traduit à afficher pour une [Failure].
///
/// `switch` exhaustif : ajouter un sous-type de [Failure] sans le traiter ici
/// est une erreur de compilation.
extension FailureMessageX on Failure {
  String message(AppLocalizations l10n) => switch (this) {
    NetworkFailure() => l10n.errorNetwork,
    NotFoundFailure() => l10n.errorNotFound,
    PermissionFailure() => l10n.errorPermission,
    AuthFailure(:final code) => _authMessage(code, l10n),
    ValidationFailure() => l10n.errorValidation,
    UnknownFailure() => l10n.errorUnknown,
  };
}

/// Codes : `docs/backend.md` §3. Un code inconnu a le message générique.
String _authMessage(String code, AppLocalizations l10n) => switch (code) {
  'invalid-email' => l10n.authInvalidEmail,
  // Même message pour les trois : dire que le compte n'existe pas révélerait
  // quelles adresses sont inscrites.
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => l10n.errorAuthCredential,
  'email-already-in-use' => l10n.errorAuthEmailInUse,
  'weak-password' => l10n.errorAuthWeakPassword,
  'user-disabled' => l10n.errorAuthUserDisabled,
  'too-many-requests' => l10n.errorAuthTooManyRequests,
  'requires-recent-login' => l10n.errorAuthRecentLogin,
  'network-request-failed' => l10n.errorNetwork,
  _ => l10n.errorAuth,
};
