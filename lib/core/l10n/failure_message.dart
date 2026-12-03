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
    AuthFailure() => l10n.errorAuth,
    ValidationFailure() => l10n.errorValidation,
    UnknownFailure() => l10n.errorUnknown,
  };
}
