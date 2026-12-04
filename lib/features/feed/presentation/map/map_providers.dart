import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/location/location_providers.dart';
import '../../../../shared/spot/domain/geo_position.dart';
import '../../../../shared/spot/domain/spot.dart';
import '../../../../shared/spot/domain/spot_category.dart';
import '../../domain/search_radius.dart';
import '../../feed_providers.dart';

/// Filtres de la vue carte : rayon et catégorie (`null` = toutes).
typedef MapFilter = ({SearchRadius radius, SpotCategory? category});

final class MapFilterNotifier extends Notifier<MapFilter> {
  @override
  MapFilter build() => (radius: SearchRadius.km5, category: null);

  void setRadius(SearchRadius radius) {
    state = (radius: radius, category: state.category);
  }

  void setCategory(SpotCategory? category) {
    state = (radius: state.radius, category: category);
  }
}

final mapFilterProvider =
    NotifierProvider.autoDispose<MapFilterNotifier, MapFilter>(
      MapFilterNotifier.new,
    );

/// Position autour de laquelle la carte est centrée et la recherche faite.
final userPositionProvider = FutureProvider.autoDispose<GeoPosition>(
  (ref) => ref.watch(locationRepositoryProvider).currentPosition(),
);

/// Spots autour de l'utilisateur, relancé à chaque changement de filtre.
final nearbySpotsProvider = StreamProvider.autoDispose<List<Spot>>((
  ref,
) async* {
  final filter = ref.watch(mapFilterProvider);
  final watchNearbySpots = ref.watch(watchNearbySpotsProvider);
  final position = await ref.watch(userPositionProvider.future);
  yield* watchNearbySpots(position, filter.radius, category: filter.category);
});

/// Spot dont l'aperçu est affiché après un tap sur son marqueur.
final class SelectedSpotNotifier extends Notifier<Spot?> {
  @override
  Spot? build() => null;

  void select(Spot spot) => state = spot;

  void clear() => state = null;
}

final selectedSpotProvider =
    NotifierProvider.autoDispose<SelectedSpotNotifier, Spot?>(
      SelectedSpotNotifier.new,
    );
