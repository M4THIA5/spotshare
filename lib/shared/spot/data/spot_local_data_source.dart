import 'spot_dto.dart';

/// Cache local des spots déjà vus (table `cached_spots`, voir
/// `docs/architecture/offline.md`).
///
/// Interface seulement : l'implémentation `sqflite` arrive avec la base
/// locale (tâche FE1b). Le repository ne dépend que de ce contrat.
abstract interface class SpotLocalDataSource {
  /// Mémorise une page du feed dans l'ordre reçu. [firstPage] efface l'ordre
  /// du feed précédent : seul le dernier feed chargé est rejoué hors ligne.
  Future<void> saveFeedPage(List<SpotDto> spots, {required bool firstPage});

  /// Page du dernier feed mémorisé, à partir du spot qui suit [afterId]
  /// (`null` pour la première). Si [category] est fourni, seuls ses spots
  /// sont renvoyés.
  Future<List<SpotDto>> getFeedPage({
    String? category,
    String? afterId,
    required int limit,
  });

  /// Mémorise un spot ouvert seul (fiche lieu), sans toucher au feed.
  Future<void> saveSpot(SpotDto spot);

  /// Spot [id] en cache, `null` s'il n'a jamais été vu.
  Future<SpotDto?> getSpot(String id);
}
