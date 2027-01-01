import 'sync_operation.dart';

/// File d'attente persistante des écritures (table `sync_queue` +
/// `pending_media`, cf. `docs/architecture/offline.md`).
///
/// Les repositories y enfilent leurs opérations ([enqueue]) ; seul le
/// `SyncService` la dépile. Les lectures ne portent que sur un compte : les
/// opérations d'un autre compte attendent sa reconnexion.
///
/// Toute méthode qui échoue lève une `Failure`.
abstract interface class SyncQueue {
  /// Ajoute [operation] en fin de file (statut `pending`).
  Future<void> enqueue(SyncOperation operation);

  /// Plus ancienne opération `pending` de [userId], ou `null` s'il n'y en a pas.
  Future<SyncOperation?> next(String userId);

  /// Retire l'opération [operationId] après un rejeu réussi (ou un abandon).
  Future<void> remove(String operationId);

  /// Note un échec de l'opération [operationId] (`attempts + 1`, [error]
  /// conservé) et renvoie le nouveau nombre d'essais.
  Future<int> recordFailure(String operationId, String error);

  /// Passe l'opération en `failed` : elle n'est plus rejouée
  /// automatiquement et apparaît dans [watchFailed].
  Future<void> markFailed(String operationId);

  /// Remet une opération `failed` en `pending`, essais remis à 0.
  Future<void> retry(String operationId);

  /// Nombre d'opérations `pending` de [userId] (badge « en attente »).
  Stream<int> watchPendingCount(String userId);

  /// Opérations `failed` de [userId], de la plus ancienne à la plus récente.
  Stream<List<SyncOperation>> watchFailed(String userId);

  /// Mémorise l'URL de l'image [imageId] une fois envoyée, pour ne pas la
  /// renvoyer si l'opération [operationId] est rejouée (reprise partielle).
  Future<void> saveUploadedImage({
    required String operationId,
    required String imageId,
    required String url,
  });

  /// Images déjà envoyées pour [operationId] : `imageId → url`.
  Future<Map<String, String>> uploadedImages(String operationId);
}
