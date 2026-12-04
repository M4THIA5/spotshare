import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/feed/domain/search_radius.dart';
import 'package:spotshare/features/feed/domain/watch_nearby_spots.dart';
import 'package:spotshare/shared/spot/domain/geo_position.dart';
import 'package:spotshare/shared/spot/domain/spot.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';
import 'package:spotshare/shared/spot/domain/spot_repository.dart';

class _MockSpotRepository extends Mock implements SpotRepository {}

Spot _spot(String id, SpotCategory category) {
  return Spot(
    id: id,
    authorId: 'u1',
    title: 'Spot $id',
    description: '',
    category: category,
    tags: const [],
    position: (latitude: 48.8566, longitude: 2.3522),
    address: 'Paris',
    imageUrls: const [],
    ratingSum: 0,
    ratingCount: 0,
    favoriteCount: 0,
    createdAt: DateTime.utc(2026, 12, 1),
    updatedAt: DateTime.utc(2026, 12, 1),
  );
}

void main() {
  const GeoPosition center = (latitude: 48.8566, longitude: 2.3522);
  final cafe = _spot('1', SpotCategory.cafe);
  final park = _spot('2', SpotCategory.park);

  late _MockSpotRepository repository;
  late WatchNearbySpots watchNearbySpots;

  setUp(() {
    repository = _MockSpotRepository();
    watchNearbySpots = WatchNearbySpots(repository);
    when(
      () => repository.watchNearbySpots(center, any()),
    ).thenAnswer((_) => Stream.value([cafe, park]));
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
