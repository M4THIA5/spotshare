import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/feed/domain/search_radius.dart';
import 'package:spotshare/features/feed/domain/watch_nearby_spots.dart';
import 'package:spotshare/shared/spot/domain/geo_position.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';
import 'package:spotshare/shared/spot/domain/spot_repository.dart';

import '../../../helpers/spot_fixture.dart';

class _MockSpotRepository extends Mock implements SpotRepository {}

void main() {
  const GeoPosition center = (latitude: 48.8566, longitude: 2.3522);
  final cafe = spotFixture(id: '1', category: SpotCategory.cafe);
  final park = spotFixture(id: '2', category: SpotCategory.park);

  late _MockSpotRepository repository;
  late WatchNearbySpots watchNearbySpots;

  setUp(() {
    repository = _MockSpotRepository();
    watchNearbySpots = WatchNearbySpots(repository);
    when(() => repository.watchNearbySpots(center, any()))
        .thenAnswer((_) => Stream.value([cafe, park]));
  });

  test('passes the radius in kilometres to the repository', () async {
    await watchNearbySpots(center, SearchRadius.km20).first;

    verify(() => repository.watchNearbySpots(center, 20)).called(1);
  });

  test('returns every nearby spot when no category is given', () async {
    final spots = await watchNearbySpots(center, SearchRadius.km5).first;

    expect(spots, [cafe, park]);
  });

  test('keeps only the spots of the given category', () async {
    final spots = await watchNearbySpots(
      center,
      SearchRadius.km5,
      category: SpotCategory.park,
    ).first;

    expect(spots, [park]);
  });
}
