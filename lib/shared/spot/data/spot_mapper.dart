import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';

import '../domain/spot.dart';
import '../domain/spot_category.dart';
import 'spot_dto.dart';

extension SpotDtoMapper on SpotDto {
  /// Lève une [FormatException] si la catégorie est inconnue : le repository
  /// la convertit en `Failure`.
  Spot toEntity() {
    final spotCategory = SpotCategory.values.asNameMap()[category];
    if (spotCategory == null) {
      throw FormatException('Catégorie de spot inconnue', category);
    }
    return Spot(
      id: id,
      authorId: authorId,
      title: title,
      description: description,
      category: spotCategory,
      tags: tags,
      position: (latitude: latitude, longitude: longitude),
      address: address,
      imageUrls: imageUrls,
      ratingSum: ratingSum,
      ratingCount: ratingCount,
      favoriteCount: favoriteCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension SpotMapper on Spot {
  /// Le geohash n'existe pas dans le domaine : il est recalculé à partir de
  /// la position, avec l'encodage de `geoflutterfire_plus` (9 caractères).
  SpotDto toDto() {
    final geoPoint = GeoPoint(position.latitude, position.longitude);
    return SpotDto(
      id: id,
      authorId: authorId,
      title: title,
      description: description,
      category: category.name,
      tags: tags,
      latitude: position.latitude,
      longitude: position.longitude,
      geohash: GeoFirePoint(geoPoint).geohash,
      address: address,
      imageUrls: imageUrls,
      ratingSum: ratingSum,
      ratingCount: ratingCount,
      favoriteCount: favoriteCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
