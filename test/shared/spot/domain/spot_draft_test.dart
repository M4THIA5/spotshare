import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/shared/spot/domain/draft_image.dart';
import 'package:spotshare/shared/spot/domain/spot.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';
import 'package:spotshare/shared/spot/domain/spot_draft.dart';

void main() {
  group('SpotDraft', () {
    test('brouillon vide par défaut', () {
      const draft = SpotDraft(id: 's1');

      expect(draft.title, isEmpty);
      expect(draft.category, isNull);
      expect(draft.position, isNull);
      expect(draft.images, isEmpty);
    });

    test('fromSpot : reprend les champs et les images en ligne', () {
      final spot = Spot(
        id: 's1',
        authorId: 'u1',
        title: 'Belvédère',
        description: '',
        category: SpotCategory.viewpoint,
        tags: const ['vue'],
        position: (latitude: 45.0, longitude: 5.0),
        address: 'Col du Coq',
        imageUrls: const ['https://res.cloudinary.com/x/a.jpg'],
        ratingSum: 0,
        ratingCount: 0,
        favoriteCount: 0,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      );

      expect(
        SpotDraft.fromSpot(spot),
        const SpotDraft(
          id: 's1',
          title: 'Belvédère',
          category: SpotCategory.viewpoint,
          tags: ['vue'],
          position: (latitude: 45.0, longitude: 5.0),
          address: 'Col du Coq',
          images: [RemoteDraftImage('https://res.cloudinary.com/x/a.jpg')],
        ),
      );
    });

    test('copyWith garde l\'id et remplace les champs fournis', () {
      const draft = SpotDraft(id: 's1', title: 'A');
      final updated = draft.copyWith(
        category: SpotCategory.park,
        images: const [LocalDraftImage(id: 'i1', path: '/docs/i1.jpg')],
      );

      expect(updated.id, 's1');
      expect(updated.title, 'A');
      expect(updated.category, SpotCategory.park);
      expect(updated.images, const [
        LocalDraftImage(id: 'i1', path: '/docs/i1.jpg'),
      ]);
    });
  });
}
