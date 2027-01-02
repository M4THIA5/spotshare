import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/feed/domain/search_radius.dart';
import 'package:spotshare/features/feed/presentation/map/map_providers.dart';
import 'package:spotshare/shared/location/domain/location_repository.dart';
import 'package:spotshare/shared/location/location_providers.dart';
import 'package:spotshare/shared/spot/domain/geo_position.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';
import 'package:spotshare/shared/spot/domain/spot_repository.dart';
import 'package:spotshare/shared/spot/spot_providers.dart';

import '../../../../helpers/spot_fixture.dart';

class _MockSpotRepository extends Mock implements SpotRepository {}

class _MockLocationRepository extends Mock implements LocationRepository {}

void main() {
  const GeoPosition here = (latitude: 45.76, longitude: 4.83);
  final cafe = spotFixture(id: '1', category: SpotCategory.cafe);
  final park = spotFixture(id: '2', category: SpotCategory.park);

  late _MockSpotRepository spots;
  late _MockLocationRepository location;
  late ProviderContainer container;

  setUp(() {
    spots = _MockSpotRepository();
    location = _MockLocationRepository();
    when(() => location.currentPosition()).thenAnswer((_) async => here);
    when(() => spots.watchNearbySpots(here, any()))
        .thenAnswer((_) => Stream.value([cafe, park]));
    container = ProviderContainer.test(
      overrides: [
        spotRepositoryProvider.overrideWithValue(spots),
        locationRepositoryProvider.overrideWithValue(location),
      ],
    );
  });

  group('mapFilterProvider', () {
    test('starts with a 5 km radius and every category', () {
      final filter = container.read(mapFilterProvider);

      expect(filter.radius, SearchRadius.km5);
      expect(filter.category, isNull);
    });

    test('changes the radius', () {
      container.read(mapFilterProvider.notifier).setRadius(SearchRadius.km20);

      expect(container.read(mapFilterProvider).radius, SearchRadius.km20);
    });

    test('changes then clears the category', () {
      final notifier = container.read(mapFilterProvider.notifier);

      notifier.setCategory(SpotCategory.park);
      expect(container.read(mapFilterProvider).category, SpotCategory.park);

      notifier.setCategory(null);
      expect(container.read(mapFilterProvider).category, isNull);
    });
  });

  group('nearbySpotsProvider', () {
    test('watches the spots around the user position', () async {
      container.listen(nearbySpotsProvider, (_, _) {});

      expect(await container.read(nearbySpotsProvider.future), [cafe, park]);
      verify(() => spots.watchNearbySpots(here, 5)).called(1);
    });

    test('queries again with the new radius', () async {
      container.listen(nearbySpotsProvider, (_, _) {});
      await container.read(nearbySpotsProvider.future);

      container.read(mapFilterProvider.notifier).setRadius(SearchRadius.km1);
      await container.read(nearbySpotsProvider.future);

      verify(() => spots.watchNearbySpots(here, 1)).called(1);
    });

    test('keeps only the selected category', () async {
      container.listen(nearbySpotsProvider, (_, _) {});
      container.read(mapFilterProvider.notifier).setCategory(SpotCategory.park);

      expect(await container.read(nearbySpotsProvider.future), [park]);
    });
  });

  group('selectedSpotProvider', () {
    test('selects then clears a spot', () {
      final notifier = container.read(selectedSpotProvider.notifier);

      notifier.select(cafe);
      expect(container.read(selectedSpotProvider), cafe);

      notifier.clear();
      expect(container.read(selectedSpotProvider), isNull);
    });
  });
}
