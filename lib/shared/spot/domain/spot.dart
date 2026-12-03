import 'geo_position.dart';
import 'spot_category.dart';

/// Lieu publié par un utilisateur.
///
/// Immuable : toute modification passe par [copyWith]. Le nom et l'avatar de
/// l'auteur ne sont pas copiés ici, l'UI les lit via son [authorId].
final class Spot {
  const Spot({
    required this.id,
    required this.authorId,
    required this.title,
    required this.description,
    required this.category,
    required this.tags,
    required this.position,
    required this.address,
    required this.imageUrls,
    required this.ratingSum,
    required this.ratingCount,
    required this.favoriteCount,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String authorId;
  final String title;
  final String description;
  final SpotCategory category;
  final List<String> tags;
  final GeoPosition position;
  final String address;

  /// URLs Cloudinary ; la première est l'image de couverture.
  final List<String> imageUrls;

  /// Somme des notes (1 à 5) reçues.
  final int ratingSum;

  /// Nombre de notes reçues.
  final int ratingCount;
  final int favoriteCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Image affichée dans le feed et sur la carte, `null` si aucune.
  String? get coverUrl => imageUrls.isEmpty ? null : imageUrls.first;

  /// Note moyenne sur 5, `0` si personne n'a noté. Calculée, jamais stockée.
  double averageRating() => ratingCount == 0 ? 0 : ratingSum / ratingCount;

  Spot copyWith({
    String? title,
    String? description,
    SpotCategory? category,
    List<String>? tags,
    GeoPosition? position,
    String? address,
    List<String>? imageUrls,
    int? ratingSum,
    int? ratingCount,
    int? favoriteCount,
    DateTime? updatedAt,
  }) {
    return Spot(
      id: id,
      authorId: authorId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      position: position ?? this.position,
      address: address ?? this.address,
      imageUrls: imageUrls ?? this.imageUrls,
      ratingSum: ratingSum ?? this.ratingSum,
      ratingCount: ratingCount ?? this.ratingCount,
      favoriteCount: favoriteCount ?? this.favoriteCount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Spot &&
      other.id == id &&
      other.authorId == authorId &&
      other.title == title &&
      other.description == description &&
      other.category == category &&
      _listEquals(other.tags, tags) &&
      other.position == position &&
      other.address == address &&
      _listEquals(other.imageUrls, imageUrls) &&
      other.ratingSum == ratingSum &&
      other.ratingCount == ratingCount &&
      other.favoriteCount == favoriteCount &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    authorId,
    title,
    description,
    category,
    Object.hashAll(tags),
    position,
    address,
    Object.hashAll(imageUrls),
    ratingSum,
    ratingCount,
    favoriteCount,
    createdAt,
    updatedAt,
  );
}

bool _listEquals(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
