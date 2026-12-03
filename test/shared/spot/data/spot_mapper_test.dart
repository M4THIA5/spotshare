import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/shared/spot/data/spot_dto.dart';
import 'package:spotshare/shared/spot/data/spot_mapper.dart';
import 'package:spotshare/shared/spot/domain/spot.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';

SpotDto _dto({String category = 'streetArt'}) {
  return SpotDto(
    id: 's1',
    authorId: 'u1',
    title: 'Fresque du quai',
    description: 'Grande fresque colorée.',
    category: category,
    tags: const ['fresque'],
    latitude: 48.8566,
    longitude: 2.3522,
    geohash: 'u09tvw0f6',
    address: 'Quai de Valmy, Paris',
    imageUrls: const ['https://res.cloudinary.com/x/a.jpg'],
    ratingSum: 9,
    ratingCount: 2,
    favoriteCount: 5,
    createdAt: DateTime.utc(2026, 12, 1),
    updatedAt: DateTime.utc(2026, 12, 2),
  );
}

void main() {
  group('SpotDto.toEntity', () {
    test('convertit tous les champs', () {
      expect(
        _dto().toEntity(),
        Spot(
          id: 's1',
          authorId: 'u1',
          title: 'Fresque du quai',
          description: 'Grande fresque colorée.',
          category: SpotCategory.streetArt,
          tags: const ['fresque'],
          position: (latitude: 48.8566, longitude: 2.3522),
          address: 'Quai de Valmy, Paris',
          imageUrls: const ['https://res.cloudinary.com/x/a.jpg'],
          ratingSum: 9,
          ratingCount: 2,
          favoriteCount: 5,
          createdAt: DateTime.utc(2026, 12, 1),
          updatedAt: DateTime.utc(2026, 12, 2),
        ),
      );
    });

    test('catégorie inconnue : FormatException', () {
      expect(() => _dto(category: 'museum').toEntity(), throwsFormatException);
    });
  });

  group('Spot.toDto', () {
    test('aller-retour sans perte', () {
      final spot = _dto().toEntity();

      expect(spot.toDto().toEntity(), spot);
    });

    test('calcule le geohash (9 caractères) depuis la position', () {
      final dto = _dto().toEntity().toDto();

      expect(dto.geohash, 'u09tvw0f6');
      expect(dto.toJson(), _dto().toJson());
    });
  });
}
