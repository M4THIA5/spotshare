import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/shared/spot/data/spot_dto.dart';
import 'package:spotshare/shared/spot/data/spot_local_data_source.dart';
import 'package:spotshare/shared/spot/data/spot_mapper.dart';
import 'package:spotshare/shared/spot/data/spot_remote_data_source.dart';
import 'package:spotshare/shared/spot/data/spot_repository_impl.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';

class _MockRemote extends Mock implements SpotRemoteDataSource {}

class _MockLocal extends Mock implements SpotLocalDataSource {}

SpotDto _dto(String id, {String category = 'cafe', int day = 1}) {
  return SpotDto(
    id: id,
    authorId: 'u1',
    title: 'Spot $id',
    description: '',
    category: category,
    tags: const [],
    latitude: 48.8566,
    longitude: 2.3522,
    geohash: 'u09tvw0f6',
    address: 'Paris',
    imageUrls: const [],
    ratingSum: 0,
    ratingCount: 0,
    favoriteCount: 0,
    createdAt: DateTime.utc(2026, 12, day),
    updatedAt: DateTime.utc(2026, 12, day),
  );
}

FirebaseException _firebaseError(String code) {
  return FirebaseException(plugin: 'cloud_firestore', code: code);
}

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late SpotRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    repository = SpotRepositoryImpl(remote: remote, local: local);
    when(() => local.saveFeedPage(any(), firstPage: any(named: 'firstPage')))
        .thenAnswer((_) async {});
    when(() => local.saveSpot(any())).thenAnswer((_) async {});
  });

  setUpAll(() {
    registerFallbackValue(<SpotDto>[]);
    registerFallbackValue(_dto('fallback'));
  });

  group('getFeedPage', () {
    void stubRemoteFeed(Future<List<SpotDto>> Function() answer) {
      when(
        () => remote.fetchFeedPage(
          category: any(named: 'category'),
          afterCreatedAt: any(named: 'afterCreatedAt'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) => answer());
    }

    void stubLocalFeed(List<SpotDto> cached) {
      when(
        () => local.getFeedPage(
          category: any(named: 'category'),
          afterId: any(named: 'afterId'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => cached);
    }

    test('en ligne : renvoie la page et la met en cache', () async {
      final dtos = [_dto('s1'), _dto('s2')];
      stubRemoteFeed(() async => dtos);

      final spots = await repository.getFeedPage();

      expect(spots.map((s) => s.id), ['s1', 's2']);
      verify(() => local.saveFeedPage(dtos, firstPage: true)).called(1);
    });

    test('page suivante : curseur = date du dernier spot', () async {
      final after = _dto('s1', day: 3).toEntity();
      stubRemoteFeed(() async => [_dto('s2')]);

      await repository.getFeedPage(
        category: SpotCategory.park,
        after: after,
        limit: 5,
      );

      verify(
        () => remote.fetchFeedPage(
          category: 'park',
          afterCreatedAt: after.createdAt,
          limit: 5,
        ),
      ).called(1);
      verify(() => local.saveFeedPage(any(), firstPage: false)).called(1);
    });

    test('hors ligne : renvoie le cache', () async {
      stubRemoteFeed(() async => throw _firebaseError('unavailable'));
      stubLocalFeed([_dto('s9')]);

      final spots = await repository.getFeedPage(category: SpotCategory.cafe);

      expect(spots.map((s) => s.id), ['s9']);
      verify(
        () => local.getFeedPage(category: 'cafe', afterId: null, limit: 10),
      ).called(1);
    });

    test('hors ligne, cache vide : NetworkFailure', () async {
      stubRemoteFeed(() async => throw _firebaseError('unavailable'));
      stubLocalFeed([]);

      expect(repository.getFeedPage(), throwsA(const NetworkFailure()));
    });

    test(
      'hors ligne, fin du cache sur une page suivante : liste vide',
      () async {
        stubRemoteFeed(() async => throw _firebaseError('unavailable'));
        stubLocalFeed([]);

        final spots = await repository.getFeedPage(
          after: _dto('s1').toEntity(),
        );

        expect(spots, isEmpty);
      },
    );

    test('refus des règles : PermissionFailure, sans repli', () async {
      stubRemoteFeed(() async => throw _firebaseError('permission-denied'));

      await expectLater(
        repository.getFeedPage(),
        throwsA(const PermissionFailure()),
      );
      verifyNever(
        () => local.getFeedPage(
          category: any(named: 'category'),
          afterId: any(named: 'afterId'),
          limit: any(named: 'limit'),
        ),
      );
    });

    test('catégorie inconnue : UnknownFailure', () async {
      stubRemoteFeed(() async => [_dto('s1', category: 'museum')]);

      expect(repository.getFeedPage(), throwsA(const UnknownFailure()));
    });
  });

  group('getSpot', () {
    test('en ligne : renvoie le spot et le met en cache', () async {
      when(() => remote.fetchSpot('s1')).thenAnswer((_) async => _dto('s1'));

      final spot = await repository.getSpot('s1');

      expect(spot, _dto('s1').toEntity());
      final saved = verify(() => local.saveSpot(captureAny())).captured;
      expect((saved.single as SpotDto).id, 's1');
    });

    test('document absent : NotFoundFailure', () async {
      when(() => remote.fetchSpot('s1')).thenAnswer((_) async => null);

      expect(repository.getSpot('s1'), throwsA(const NotFoundFailure()));
    });

    test('hors ligne : renvoie le cache', () async {
      when(() => remote.fetchSpot('s1'))
          .thenThrow(_firebaseError('unavailable'));
      when(() => local.getSpot('s1')).thenAnswer((_) async => _dto('s1'));

      expect(await repository.getSpot('s1'), _dto('s1').toEntity());
    });

    test('hors ligne, jamais vu : NetworkFailure', () async {
      when(() => remote.fetchSpot('s1'))
          .thenThrow(_firebaseError('deadline-exceeded'));
      when(() => local.getSpot('s1')).thenAnswer((_) async => null);

      expect(repository.getSpot('s1'), throwsA(const NetworkFailure()));
    });
  });

  group('getSpotsByAuthor', () {
    test('renvoie les spots de l’auteur', () async {
      when(() => remote.fetchByAuthor('u1'))
          .thenAnswer((_) async => [_dto('s1'), _dto('s2')]);

      final spots = await repository.getSpotsByAuthor('u1');

      expect(spots.map((s) => s.id), ['s1', 's2']);
    });

    test('erreur Firestore convertie en Failure', () async {
      when(() => remote.fetchByAuthor('u1'))
          .thenThrow(_firebaseError('unavailable'));

      expect(
        repository.getSpotsByAuthor('u1'),
        throwsA(const NetworkFailure()),
      );
    });
  });

  group('getSpotsByIds', () {
    test('garde l’ordre des ids et ignore les spots supprimés', () async {
      when(() => remote.fetchByIds(['s3', 's1', 's2']))
          .thenAnswer((_) async => [_dto('s1'), _dto('s3')]);

      final spots = await repository.getSpotsByIds(['s3', 's1', 's2']);

      expect(spots.map((s) => s.id), ['s3', 's1']);
    });
  });

  group('watchNearbySpots', () {
    const paris = (latitude: 48.8566, longitude: 2.3522);

    void stubNearby(Stream<List<SpotDto>> updates) {
      when(
        () => remote.watchNearby(
          latitude: paris.latitude,
          longitude: paris.longitude,
          radiusKm: 5,
        ),
      ).thenAnswer((_) => updates);
    }

    test('émet chaque mise à jour convertie en entités', () {
      stubNearby(
        Stream.fromIterable([
          [_dto('s1')],
          [_dto('s1'), _dto('s2')],
        ]),
      );

      expect(
        repository
            .watchNearbySpots(paris, 5)
            .map((spots) => [for (final s in spots) s.id]),
        emitsInOrder([
          ['s1'],
          ['s1', 's2'],
          emitsDone,
        ]),
      );
    });

    test('erreur Firestore convertie en Failure', () {
      stubNearby(Stream.error(_firebaseError('permission-denied')));

      expect(
        repository.watchNearbySpots(paris, 5),
        emitsError(const PermissionFailure()),
      );
    });

    test('catégorie inconnue : UnknownFailure', () {
      stubNearby(Stream.value([_dto('s1', category: 'museum')]));

      expect(
        repository.watchNearbySpots(paris, 5),
        emitsError(const UnknownFailure()),
      );
    });
  });
}
