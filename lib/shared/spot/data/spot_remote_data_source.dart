import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';

import 'spot_dto.dart';

/// Lecture des spots dans Firestore (requêtes de `docs/backend.md` §4.8).
///
/// Lève les exceptions Firebase telles quelles : leur conversion en `Failure`
/// est le travail du repository.
///
/// Classe ouverte (pas `final`) pour être simulée avec `mocktail` en test.
class SpotRemoteDataSource {
  const SpotRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  /// `whereIn` accepte au plus 30 valeurs par requête.
  static const _whereInLimit = 30;

  CollectionReference<Map<String, dynamic>> get _spots =>
      _firestore.collection('spots');

  /// Page du feed. [afterCreatedAt] est la date du dernier spot de la page
  /// précédente (`null` pour la première).
  Future<List<SpotDto>> fetchFeedPage({
    String? category,
    DateTime? afterCreatedAt,
    required int limit,
  }) async {
    Query<Map<String, dynamic>> query = _spots;
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    query = query.orderBy('createdAt', descending: true);
    if (afterCreatedAt != null) {
      query = query.startAfter([Timestamp.fromDate(afterCreatedAt)]);
    }
    final snapshot = await query.limit(limit).get();
    return _toDtos(snapshot.docs);
  }

  /// Spot [id], `null` si le document n'existe pas.
  Future<SpotDto?> fetchSpot(String id) async {
    final doc = await _spots.doc(id).get();
    final data = doc.data();
    return data == null ? null : SpotDto.fromFirestore(doc.id, data);
  }

  Future<List<SpotDto>> fetchByAuthor(String authorId) async {
    final snapshot = await _spots
        .where('authorId', isEqualTo: authorId)
        .orderBy('createdAt', descending: true)
        .get();
    return _toDtos(snapshot.docs);
  }

  /// Spots dont l'id est dans [ids], par lots de 30 ; l'ordre n'est pas
  /// garanti et les ids supprimés sont absents.
  Future<List<SpotDto>> fetchByIds(List<String> ids) async {
    final dtos = <SpotDto>[];
    for (var start = 0; start < ids.length; start += _whereInLimit) {
      final end = (start + _whereInLimit).clamp(0, ids.length);
      final snapshot = await _spots
          .where(FieldPath.documentId, whereIn: ids.sublist(start, end))
          .get();
      dtos.addAll(_toDtos(snapshot.docs));
    }
    return dtos;
  }

  /// Spots à moins de [radiusKm] du point ([latitude], [longitude]), du plus
  /// proche au plus loin, mis à jour en temps réel.
  ///
  /// `geoflutterfire_plus` interroge la cellule geohash du centre et ses 8
  /// voisines (plages `orderBy('geo.geohash')`, index automatique), puis
  /// `strictMode` écarte côté client les spots hors du cercle.
  Stream<List<SpotDto>> watchNearby({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) {
    final snapshots = GeoCollectionReference(_spots).subscribeWithin(
      center: GeoFirePoint(GeoPoint(latitude, longitude)),
      radiusInKm: radiusKm,
      field: 'geo',
      geopointFrom: _geopointOf,
      strictMode: true,
    );
    return snapshots.map(
      (docs) => [
        for (final doc in docs)
          if (doc.data() case final data?) SpotDto.fromFirestore(doc.id, data),
      ],
    );
  }

  static GeoPoint _geopointOf(Map<String, dynamic> data) {
    final geo = data['geo'] as Map<String, dynamic>;
    return geo['geopoint'] as GeoPoint;
  }

  List<SpotDto> _toDtos(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    return [for (final doc in docs) SpotDto.fromFirestore(doc.id, doc.data())];
  }
}
