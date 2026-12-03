import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/shared/spot/data/spot_dto.dart';

void main() {
  group('SpotDto.fromFirestore', () {
    test('lit un document complet (Timestamp, GeoPoint)', () {
      final created = DateTime.utc(2026, 12, 1, 10);
      final updated = DateTime.utc(2026, 12, 2, 10);

      final dto = SpotDto.fromFirestore('s1', {
        'authorId': 'u1',
        'title': 'Café des Arts',
        'description': 'Terrasse au calme.',
        'category': 'cafe',
        'tags': ['specialty', 'terrasse'],
        'geo': {
          'geohash': 'u09tvw0f6',
          'geopoint': const GeoPoint(48.8566, 2.3522),
        },
        'address': '12 rue de Rivoli, Paris',
        'imageUrls': ['https://res.cloudinary.com/x/a.jpg'],
        'ratingSum': 54,
        'ratingCount': 12,
        'favoriteCount': 30,
        'createdAt': Timestamp.fromDate(created),
        'updatedAt': Timestamp.fromDate(updated),
      });

      expect(dto.id, 's1');
      expect(dto.authorId, 'u1');
      expect(dto.category, 'cafe');
      expect(dto.tags, ['specialty', 'terrasse']);
      expect(dto.latitude, 48.8566);
      expect(dto.longitude, 2.3522);
      expect(dto.geohash, 'u09tvw0f6');
      expect(dto.imageUrls, ['https://res.cloudinary.com/x/a.jpg']);
      expect(dto.ratingSum, 54);
      expect(dto.ratingCount, 12);
      expect(dto.favoriteCount, 30);
      expect(dto.createdAt.isAtSameMomentAs(created), isTrue);
      expect(dto.updatedAt.isAtSameMomentAs(updated), isTrue);
    });

    test('champs absents : valeurs par défaut', () {
      final dto = SpotDto.fromFirestore('s1', {'category': 'park'});

      expect(dto.title, '');
      expect(dto.tags, isEmpty);
      expect(dto.imageUrls, isEmpty);
      expect(dto.ratingSum, 0);
      expect(dto.ratingCount, 0);
      expect(dto.favoriteCount, 0);
      expect(dto.geohash, '');
    });

    test('serverTimestamp en attente (null) : heure locale', () {
      final before = DateTime.now();

      final dto = SpotDto.fromFirestore('s1', {'createdAt': null});

      expect(dto.createdAt.isBefore(before), isFalse);
    });
  });

  group('SpotDto JSON (cache local)', () {
    test('toJson puis fromJson rend le même DTO', () {
      final dto = SpotDto(
        id: 's1',
        authorId: 'u1',
        title: 'Café des Arts',
        description: '',
        category: 'streetArt',
        tags: const ['mur'],
        latitude: 48.8566,
        longitude: 2.3522,
        geohash: 'u09tvw0f6',
        address: 'Paris',
        imageUrls: const ['https://res.cloudinary.com/x/a.jpg'],
        ratingSum: 9,
        ratingCount: 2,
        favoriteCount: 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(1764583200000),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(1764669600000),
      );

      final json = dto.toJson();

      expect(json['createdAt'], 1764583200000);
      expect(SpotDto.fromJson(json).toJson(), json);
    });
  });
}
