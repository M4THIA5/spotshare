import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/shared/spot/domain/spot.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';

Spot _spot({int ratingSum = 0, int ratingCount = 0, List<String>? imageUrls}) {
  return Spot(
    id: 's1',
    authorId: 'u1',
    title: 'Café des Arts',
    description: 'Terrasse au calme.',
    category: SpotCategory.cafe,
    tags: const ['terrasse'],
    position: (latitude: 48.8566, longitude: 2.3522),
    address: '12 rue de Rivoli, Paris',
    imageUrls: imageUrls ?? const ['https://res.cloudinary.com/x/a.jpg'],
    ratingSum: ratingSum,
    ratingCount: ratingCount,
    favoriteCount: 3,
    createdAt: DateTime.utc(2026, 12, 1),
    updatedAt: DateTime.utc(2026, 12, 2),
  );
}

void main() {
  group('Spot', () {
    test('averageRating : 0 sans note', () {
      expect(_spot().averageRating(), 0);
    });

    test('averageRating : somme / nombre', () {
      expect(_spot(ratingSum: 54, ratingCount: 12).averageRating(), 4.5);
    });

    test('coverUrl : première image, null si aucune', () {
      expect(_spot().coverUrl, 'https://res.cloudinary.com/x/a.jpg');
      expect(_spot(imageUrls: const []).coverUrl, isNull);
    });

    test('égalité par valeur, listes comprises', () {
      expect(_spot(), _spot());
      expect(_spot().hashCode, _spot().hashCode);
      expect(_spot(), isNot(_spot(ratingCount: 1)));
      expect(_spot(), isNot(_spot(imageUrls: const ['autre'])));
    });

    test('copyWith remplace les seuls champs fournis', () {
      final updated = _spot().copyWith(title: 'Nouveau', favoriteCount: 4);

      expect(updated.title, 'Nouveau');
      expect(updated.favoriteCount, 4);
      expect(
        updated.copyWith(title: 'Café des Arts', favoriteCount: 3),
        _spot(),
      );
    });
  });
}
