/// Image d'un brouillon de spot.
///
/// Scellée : l'éditeur et le service de synchro font un `switch` exhaustif
/// pour savoir s'il faut encore envoyer le fichier.
sealed class DraftImage {
  const DraftImage();
}

/// Photo prise ou choisie sur l'appareil, pas encore envoyée.
///
/// [id] est généré côté client et devient le `public_id` Cloudinary : un
/// rejeu de l'envoi écrase la même image au lieu d'en créer une seconde.
final class LocalDraftImage extends DraftImage {
  const LocalDraftImage({required this.id, required this.path});

  final String id;

  /// Chemin du fichier JPEG dans le répertoire documents de l'app.
  final String path;

  @override
  bool operator ==(Object other) =>
      other is LocalDraftImage && other.id == id && other.path == path;

  @override
  int get hashCode => Object.hash(id, path);
}

/// Image déjà en ligne (modification d'un spot existant).
final class RemoteDraftImage extends DraftImage {
  const RemoteDraftImage(this.url);

  final String url;

  @override
  bool operator ==(Object other) =>
      other is RemoteDraftImage && other.url == url;

  @override
  int get hashCode => url.hashCode;
}
