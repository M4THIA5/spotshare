import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/error/failure.dart';
import '../../../core/firebase/firestore_failure.dart';
import '../domain/geo_position.dart';
import '../domain/spot.dart';
import '../domain/spot_category.dart';
import '../domain/spot_draft.dart';
import '../domain/spot_repository.dart';
import 'spot_dto.dart';
import 'spot_local_data_source.dart';
import 'spot_mapper.dart';
import 'spot_remote_data_source.dart';

/// Lit les spots dans Firestore et les recopie dans le cache local ; sans
/// réseau, répond depuis ce cache.
///
/// Seule une [NetworkFailure] déclenche le repli : un refus des règles ou un
/// spot supprimé ne doit pas être masqué par une vieille copie locale.
final class SpotRepositoryImpl implements SpotRepository {
  /// Paramètres privés nommés (Dart 3.10+) : appelés `remote:` et `local:`.
  const SpotRepositoryImpl({required this._remote, required this._local});

  final SpotRemoteDataSource _remote;
  final SpotLocalDataSource _local;

  @override
  Future<List<Spot>> getFeedPage({
    SpotCategory? category,
    Spot? after,
    int limit = 10,
  }) {
    return _guard(() async {
      try {
        final dtos = await _remote.fetchFeedPage(
          category: category?.name,
          afterCreatedAt: after?.createdAt,
          limit: limit,
        );
        await _local.saveFeedPage(dtos, firstPage: after == null);
        return _toEntities(dtos);
      } on FirebaseException catch (e) {
        if (e.toFailure() is! NetworkFailure) rethrow;
        final cached = await _local.getFeedPage(
          category: category?.name,
          afterId: after?.id,
          limit: limit,
        );
        // Rien en cache pour la première page : l'UI affiche l'erreur réseau
        // plutôt qu'un feed vide trompeur.
        if (cached.isEmpty && after == null) rethrow;
        return _toEntities(cached);
      }
    });
  }

  @override
  Future<Spot> getSpot(String id) {
    return _guard(() async {
      try {
        final dto = await _remote.fetchSpot(id);
        if (dto == null) throw const NotFoundFailure();
        await _local.saveSpot(dto);
        return dto.toEntity();
      } on FirebaseException catch (e) {
        if (e.toFailure() is! NetworkFailure) rethrow;
        final cached = await _local.getSpot(id);
        if (cached == null) rethrow;
        return cached.toEntity();
      }
    });
  }

  @override
  Future<List<Spot>> getSpotsByAuthor(String authorId) {
    return _guard(() async {
      return _toEntities(await _remote.fetchByAuthor(authorId));
    });
  }

  @override
  Future<List<Spot>> getSpotsByIds(List<String> ids) {
    return _guard(() async {
      final dtos = await _remote.fetchByIds(ids);
      // Firestore ne garde pas l'ordre de `whereIn` : on remet celui de [ids].
      final byId = {for (final dto in dtos) dto.id: dto};
      return [
        for (final id in ids)
          if (byId[id] case final dto?) dto.toEntity(),
      ];
    });
  }

  /// Pas de repli sur `cached_spots` : hors ligne, le cache intégré de
  /// Firestore rejoue déjà les dernières réponses de ces requêtes.
  @override
  Stream<List<Spot>> watchNearbySpots(
    GeoPosition center,
    double radiusKm,
  ) async* {
    try {
      final updates = _remote.watchNearby(
        latitude: center.latitude,
        longitude: center.longitude,
        radiusKm: radiusKm,
      );
      await for (final dtos in updates) {
        yield _toEntities(dtos);
      }
    } on FirebaseException catch (e) {
      throw e.toFailure();
    } on Exception {
      throw const UnknownFailure();
    }
  }

  // Les méthodes suivantes relèvent d'autres tâches d'IMPLEMENTATION.md.

  @override
  Future<void> createSpot(SpotDraft draft) {
    throw UnimplementedError('ED7 : publication via la file de synchro');
  }

  @override
  Future<void> updateSpot(SpotDraft draft) {
    throw UnimplementedError('ED7 : publication via la file de synchro');
  }

  @override
  Future<void> deleteSpot(String id) {
    throw UnimplementedError('SD5 : suppression par l’auteur');
  }

  List<Spot> _toEntities(List<SpotDto> dtos) {
    return [for (final dto in dtos) dto.toEntity()];
  }

  /// Exécute [action] en convertissant toute exception technique en
  /// [Failure] : au-dessus du repository, seules des `Failure` circulent.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw e.toFailure();
    } on Exception {
      // FormatException (catégorie inconnue), erreur SQLite… Une `Failure`
      // n'est pas une `Exception` : elle traverse telle quelle.
      throw const UnknownFailure();
    }
  }
}
