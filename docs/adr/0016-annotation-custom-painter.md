# ADR-0016 — Annotation des photos avec un `CustomPainter` maison

- Statut : acceptée
- Date : 03/12/2026

## Contexte

L'éditeur doit permettre de dessiner sur une photo avant publication. Ce code sera probablement montré et modifié en soutenance.

## Décision

Écran dédié : `AnnotationNotifier` (liste de traits : points, couleur du thème, épaisseur), `CustomPainter` qui dessine image + traits, annuler / refaire / effacer. Export par `RepaintBoundary.toImage()` puis compression JPEG (`flutter_image_compress`).

Détail : [`architecture/media.md`](../architecture/media.md).

## Alternatives écartées

- Packages de dessin : boîte noire en soutenance.

## Conséquences

- ✅ Environ 150 lignes, entièrement explicables, aucune dépendance.
- ❌ Fonctionnalités limitées (pas de formes, pas de texte).
