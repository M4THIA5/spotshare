import 'package:cloud_firestore/cloud_firestore.dart';

/// Document `spots/{spotId}` (voir `docs/backend.md` §4.5), sous deux formes :
/// - [SpotDto.fromFirestore] : lecture depuis Firestore (`Timestamp`, `GeoPoint`) ;
/// - [toJson] / [SpotDto.fromJson] : JSON simple stocké dans la table locale
///   `cached_spots` (dates en millisecondes epoch).
///
/// Un champ absent d'un ancien document reçoit une valeur par défaut au lieu
/// de faire échouer la lecture.
final class SpotDto {
  const SpotDto({
    required this.id,
    required this.authorId,
    required this.title,
    required this.description,
    required this.category,
    required this.tags,
    required this.latitude,
    required this.longitude,
    required this.geohash,
    required this.address,
    required this.imageUrls,
    required this.ratingSum,
    required this.ratingCount,
    required this.favoriteCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SpotDto.fromFirestore(String id, Map<String, dynamic> data) {
    final geo = data['geo'] as Map<String, dynamic>? ?? const {};
    final geopoint = geo['geopoint'] as GeoPoint? ?? const GeoPoint(0, 0);
    return SpotDto(
      id: id,
      authorId: data['authorId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? '',
      tags: _stringList(data['tags']),
      latitude: geopoint.latitude,
      longitude: geopoint.longitude,
      geohash: geo['geohash'] as String? ?? '',
      address: data['address'] as String? ?? '',
      imageUrls: _stringList(data['imageUrls']),
      ratingSum: data['ratingSum'] as int? ?? 0,
      ratingCount: data['ratingCount'] as int? ?? 0,
      favoriteCount: data['favoriteCount'] as int? ?? 0,
      createdAt: _dateFromTimestamp(data['createdAt']),
      updatedAt: _dateFromTimestamp(data['updatedAt']),
    );
  }

  factory SpotDto.fromJson(Map<String, dynamic> json) {
    return SpotDto(
      id: json['id'] as String,
      authorId: json['authorId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      tags: _stringList(json['tags']),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      geohash: json['geohash'] as String,
      address: json['address'] as String,
      imageUrls: _stringList(json['imageUrls']),
      ratingSum: json['ratingSum'] as int,
      ratingCount: json['ratingCount'] as int,
      favoriteCount: json['favoriteCount'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updatedAt'] as int),
    );
  }

  final String id;
  final String authorId;
  final String title;
  final String description;

  /// Nom d'une valeur de `SpotCategory` (`"streetArt"`…).
  final String category;
  final List<String> tags;
  final double latitude;
  final double longitude;

  /// Geohash à 9 caractères (requêtes de proximité, `geoflutterfire_plus`).
  final String geohash;
  final String address;
  final List<String> imageUrls;
  final int ratingSum;
  final int ratingCount;
  final int favoriteCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorId': authorId,
      'title': title,
      'description': description,
      'category': category,
      'tags': tags,
      'latitude': latitude,
      'longitude': longitude,
      'geohash': geohash,
      'address': address,
      'imageUrls': imageUrls,
      'ratingSum': ratingSum,
      'ratingCount': ratingCount,
      'favoriteCount': favoriteCount,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }
}

List<String> _stringList(Object? value) {
  return value is List ? value.cast<String>().toList() : const [];
}

/// Un `serverTimestamp()` pas encore confirmé par le serveur est lu `null` :
/// on prend alors l'heure locale, remplacée dès la confirmation.
DateTime _dateFromTimestamp(Object? value) {
  return value is Timestamp ? value.toDate() : DateTime.now();
}
