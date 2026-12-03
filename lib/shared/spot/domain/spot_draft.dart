import 'draft_image.dart';
import 'geo_position.dart';
import 'spot.dart';
import 'spot_category.dart';

/// État de l'éditeur de spot, en création comme en modification.
///
/// Les champs obligatoires du [Spot] publié peuvent être vides ou `null` ici :
/// leur validation est le travail de l'éditeur, pas du brouillon.
final class SpotDraft {
  const SpotDraft({
    required this.id,
    this.title = '',
    this.description = '',
    this.category,
    this.tags = const [],
    this.position,
    this.address = '',
    this.images = const [],
  });

  /// Brouillon pré-rempli pour modifier un spot existant.
  factory SpotDraft.fromSpot(Spot spot) {
    return SpotDraft(
      id: spot.id,
      title: spot.title,
      description: spot.description,
      category: spot.category,
      tags: spot.tags,
      position: spot.position,
      address: spot.address,
      images: [for (final url in spot.imageUrls) RemoteDraftImage(url)],
    );
  }

  /// Identifiant du futur spot, généré côté client (rejeux idempotents).
  final String id;
  final String title;
  final String description;
  final SpotCategory? category;
  final List<String> tags;
  final GeoPosition? position;
  final String address;
  final List<DraftImage> images;

  SpotDraft copyWith({
    String? title,
    String? description,
    SpotCategory? category,
    List<String>? tags,
    GeoPosition? position,
    String? address,
    List<DraftImage>? images,
  }) {
    return SpotDraft(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      position: position ?? this.position,
      address: address ?? this.address,
      images: images ?? this.images,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SpotDraft &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.category == category &&
      _listEquals(other.tags, tags) &&
      other.position == position &&
      other.address == address &&
      _listEquals(other.images, images);

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    category,
    Object.hashAll(tags),
    position,
    address,
    Object.hashAll(images),
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
