# ADR-0013 — Nombre de commentaires par `count()`

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Le feed affiche le nombre de commentaires de chaque spot. Un compteur stocké devrait être maintenu et validé comme les notes ([ADR-0011](0011-compteurs-valides-par-les-regles.md)), en plus de la suppression de commentaires.

## Décision

Requête d'agrégation Firestore `count()` (`commentCountProvider(spotId)`), dernière valeur mise en cache dans `cached_spots.comment_count`.

## Conséquences

- ✅ Aucun compteur à maintenir ni à protéger par les règles.
- ❌ Indisponible hors-ligne : la dernière valeur en cache est affichée.
