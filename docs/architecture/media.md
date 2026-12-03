# Médias

1. **Capture** : `image_picker` (caméra ou galerie) avec `maxWidth: 2048`, `imageQuality: 85`.
2. **Annotation** : écran dédié ; `AnnotationNotifier` garde la liste des traits (`List<Stroke>` : points + couleur du thème + épaisseur) ; `CustomPainter` dessine image + traits ; annuler / refaire / effacer.
3. **Export** : `RepaintBoundary.toImage()` → PNG → `flutter_image_compress` → JPEG enregistré dans le répertoire documents de l'app.
4. **Prévisualisation** : carrousel des images du brouillon (fichiers locaux).
5. **Envoi** : par le `SyncService` ; signature demandée au Worker (le dossier `spotshare/users/{uid}/spots/{spotId}` est **imposé par le Worker** à partir de l'uid vérifié), puis upload direct vers Cloudinary.
6. **Affichage** : `CachedNetworkImage` avec URL transformée à la taille d'affichage (miniature carte, plein écran) ; carrousel `PageView.builder` + plein écran avec `InteractiveViewer` ; `Hero` depuis le feed et la carte.
7. **Suppression** : à la suppression d'un spot, appel `DELETE /v1/media/spots/{spotId}` (le Worker supprime le dossier correspondant de l'utilisateur).

## Décisions liées

- [ADR-0014](../adr/0014-images-cloudinary.md) — Images sur Cloudinary, dossier imposé par le Worker
- [ADR-0016](../adr/0016-annotation-custom-painter.md) — Annotation des photos avec un `CustomPainter` maison
