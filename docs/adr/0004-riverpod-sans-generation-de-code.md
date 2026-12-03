# ADR-0004 — Riverpod 3 sans génération de code

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Le sujet impose Riverpod ou BLoC. Le code doit pouvoir être expliqué et modifié en direct pendant la soutenance.

## Décision

`flutter_riverpod` 3, providers écrits à la main (pas de `riverpod_generator`). Riverpod sert à la fois de gestion d'état et d'injection de dépendances. Aucun provider legacy (`StateProvider`, `StateNotifierProvider`).

Détail : [`architecture/state-management.md`](../architecture/state-management.md).

## Alternatives écartées

- BLoC : plus verbeux, DI à gérer à part.
- `riverpod_generator` : annotations + fichiers générés difficiles à expliquer en soutenance.

## Conséquences

- ✅ État + DI dans un seul outil ; `overrides` pour les tests.
- ✅ Tout le code est lisible dans le dépôt, pas de `build_runner`.
- ❌ Un peu plus de code écrit à la main.
