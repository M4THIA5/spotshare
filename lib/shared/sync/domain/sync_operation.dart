import '../../spot/domain/spot_draft.dart';

/// Écriture mise en file d'attente, rejouée par le `SyncService` une fois en
/// ligne (FIFO).
///
/// Scellée : le service de synchro fait un `switch` exhaustif dessus, donc
/// ajouter une opération oblige à la traiter partout.
///
/// Tous les identifiants (opération, spot, commentaire, image) sont générés
/// côté client avant la mise en file : un rejeu réécrit le même document au
/// lieu d'en créer un second.
sealed class SyncOperation {
  const SyncOperation({
    required this.id,
    required this.userId,
    required this.createdAt,
    this.attempts = 0,
  });

  /// Identifiant de l'opération (clé de `sync_queue`).
  final String id;

  /// Auteur de l'action. L'opération n'est rejouée que sous ce compte : sinon,
  /// après un changement de compte, elle serait écrite au nom d'un autre.
  final String userId;

  /// Date de mise en file : fixe l'ordre de rejeu.
  final DateTime createdAt;

  /// Nombre d'échecs déjà subis (à 5, l'opération passe en `failed`).
  final int attempts;
}

/// Publication d'un nouveau spot (images locales comprises).
final class CreateSpotOperation extends SyncOperation {
  const CreateSpotOperation({
    required super.id,
    required super.userId,
    required super.createdAt,
    super.attempts,
    required this.draft,
  });

  final SpotDraft draft;

  @override
  bool operator ==(Object other) =>
      other is CreateSpotOperation &&
      _sameBase(this, other) &&
      other.draft == draft;

  @override
  int get hashCode => Object.hash(id, userId, createdAt, attempts, draft);
}

/// Modification d'un spot existant par son auteur.
///
/// Distincte de [CreateSpotOperation] : une mise à jour ne doit toucher ni
/// aux compteurs ni à `createdAt`.
final class UpdateSpotOperation extends SyncOperation {
  const UpdateSpotOperation({
    required super.id,
    required super.userId,
    required super.createdAt,
    super.attempts,
    required this.draft,
  });

  final SpotDraft draft;

  @override
  bool operator ==(Object other) =>
      other is UpdateSpotOperation &&
      _sameBase(this, other) &&
      other.draft == draft;

  @override
  int get hashCode => Object.hash(id, userId, createdAt, attempts, draft);
}

/// Ajout d'un commentaire.
final class AddCommentOperation extends SyncOperation {
  const AddCommentOperation({
    required super.id,
    required super.userId,
    required super.createdAt,
    super.attempts,
    required this.spotId,
    required this.commentId,
    required this.text,
  });

  final String spotId;
  final String commentId;
  final String text;

  @override
  bool operator ==(Object other) =>
      other is AddCommentOperation &&
      _sameBase(this, other) &&
      other.spotId == spotId &&
      other.commentId == commentId &&
      other.text == text;

  @override
  int get hashCode =>
      Object.hash(id, userId, createdAt, attempts, spotId, commentId, text);
}

/// Suppression d'un commentaire.
final class DeleteCommentOperation extends SyncOperation {
  const DeleteCommentOperation({
    required super.id,
    required super.userId,
    required super.createdAt,
    super.attempts,
    required this.spotId,
    required this.commentId,
  });

  final String spotId;
  final String commentId;

  @override
  bool operator ==(Object other) =>
      other is DeleteCommentOperation &&
      _sameBase(this, other) &&
      other.spotId == spotId &&
      other.commentId == commentId;

  @override
  int get hashCode =>
      Object.hash(id, userId, createdAt, attempts, spotId, commentId);
}

/// Note de l'utilisateur courant sur un spot (crée ou remplace sa note).
final class SetRatingOperation extends SyncOperation {
  const SetRatingOperation({
    required super.id,
    required super.userId,
    required super.createdAt,
    super.attempts,
    required this.spotId,
    required this.value,
  }) : assert(value >= 1 && value <= 5, 'une note va de 1 à 5');

  final String spotId;

  /// Note de 1 à 5.
  final int value;

  @override
  bool operator ==(Object other) =>
      other is SetRatingOperation &&
      _sameBase(this, other) &&
      other.spotId == spotId &&
      other.value == value;

  @override
  int get hashCode =>
      Object.hash(id, userId, createdAt, attempts, spotId, value);
}

/// Ajout ([isFavorite] `true`) ou retrait d'un favori.
///
/// On enregistre l'état voulu et non un « basculer » : rejouer l'opération
/// donne toujours le même résultat.
final class SetFavoriteOperation extends SyncOperation {
  const SetFavoriteOperation({
    required super.id,
    required super.userId,
    required super.createdAt,
    super.attempts,
    required this.spotId,
    required this.isFavorite,
  });

  final String spotId;
  final bool isFavorite;

  @override
  bool operator ==(Object other) =>
      other is SetFavoriteOperation &&
      _sameBase(this, other) &&
      other.spotId == spotId &&
      other.isFavorite == isFavorite;

  @override
  int get hashCode =>
      Object.hash(id, userId, createdAt, attempts, spotId, isFavorite);
}

bool _sameBase(SyncOperation a, SyncOperation b) =>
    a.id == b.id &&
    a.userId == b.userId &&
    a.createdAt == b.createdAt &&
    a.attempts == b.attempts;
