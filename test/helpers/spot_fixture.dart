import 'package:spotshare/shared/spot/domain/geo_position.dart';
import 'package:spotshare/shared/spot/domain/spot.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';

/// [Spot] valide pour les tests ; seuls les champs utiles sont à préciser.
Spot spotFixture({
  String id = '1',
  String title = 'Café des Arts',
  SpotCategory category = SpotCategory.cafe,
  GeoPosition position = (latitude: 48.8566, longitude: 2.3522),
  List<String> imageUrls = const [],
  int ratingSum = 0,
  int ratingCount = 0,
}) {
  return Spot(
    id: id,
    authorId: 'u1',
    title: title,
    description: '',
    category: category,
    tags: const [],
    position: position,
    address: '1 rue de Rivoli, Paris',
    imageUrls: imageUrls,
    ratingSum: ratingSum,
    ratingCount: ratingCount,
    favoriteCount: 0,
    createdAt: DateTime.utc(2026, 12, 1),
    updatedAt: DateTime.utc(2026, 12, 1),
  );
}
