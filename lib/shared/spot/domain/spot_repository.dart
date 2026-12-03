import 'geo_position.dart';
import 'spot.dart';
import 'spot_category.dart';
import 'spot_draft.dart';

/// Accès aux spots, quelle que soit leur source (Firestore, cache local,
/// file de synchro).
///
/// Toute méthode qui échoue lève une `Failure` (`core/error/failure.dart`),
/// jamais une exception Firebase, HTTP ou SQLite.
abstract interface class SpotRepository {
  /// Page du feed, du plus récent au plus ancien.
  ///
  /// [after] est le dernier spot de la page précédente (`null` pour la
  /// première). Si [category] est fourni, seuls ses spots sont renvoyés. Hors
  /// ligne, renvoie les spots en cache.
  Future<List<Spot>> getFeedPage({
    SpotCategory? category,
    Spot? after,
    int limit = 10,
  });

  /// Spot [id]. Lève `NotFoundFailure` s'il n'existe plus.
  Future<Spot> getSpot(String id);

  /// Spots publiés par [authorId], du plus récent au plus ancien.
  Future<List<Spot>> getSpotsByAuthor(String authorId);

  /// Spots dont l'id est dans [ids] ; les ids supprimés sont ignorés.
  Future<List<Spot>> getSpotsByIds(List<String> ids);

  /// Spots à moins de [radiusKm] de [center], mis à jour en temps réel.
  Stream<List<Spot>> watchNearbySpots(GeoPosition center, double radiusKm);

  /// Publie [draft] : l'opération est mise en file de synchro et la méthode
  /// rend la main sans attendre le réseau.
  Future<void> createSpot(SpotDraft draft);

  /// Enregistre les modifications de [draft] (même mécanique que
  /// [createSpot]).
  Future<void> updateSpot(SpotDraft draft);

  /// Supprime le spot [id] et ses images. Réservé à son auteur.
  Future<void> deleteSpot(String id);
}
