import '../../../shared/spot/domain/geo_position.dart';
import '../../../shared/spot/domain/spot.dart';
import '../../../shared/spot/domain/spot_category.dart';
import '../../../shared/spot/domain/spot_repository.dart';
import 'search_radius.dart';

/// Spots autour de [center], en temps réel, pour la vue carte.
///
/// Le filtre de catégorie est appliqué ici, côté client : une requête
/// geohash Firestore ne peut pas filtrer en plus sur `category`.
final class WatchNearbySpots {
  const WatchNearbySpots(this._repository);

  final SpotRepository _repository;

  Stream<List<Spot>> call(
    GeoPosition center,
    SearchRadius radius, {
    SpotCategory? category,
  }) {
    final spots = _repository.watchNearbySpots(
      center,
      radius.kilometers.toDouble(),
    );
    if (category == null) return spots;
    return spots.map(
      (list) => [
        for (final spot in list)
          if (spot.category == category) spot,
      ],
    );
  }
}
