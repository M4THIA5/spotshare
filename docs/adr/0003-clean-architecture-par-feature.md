# ADR-0003 — Clean Architecture découpée par feature

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Le sujet impose une Clean Architecture (presentation / domain / data / repository). Trois développeurs travaillent en parallèle sur six features ; certains modèles (spot, profil, upload média) servent à plusieurs features.

## Décision

- Découpage **par feature, puis par couche** (`features/<feature>/{presentation,domain,data}`).
- `domain` en Dart pur ; `presentation` ne voit jamais `data/` ; un fichier `<feature>_providers.dart` est le seul point de câblage.
- Ce qui sert à **au moins deux features** (`Spot`, `UserProfile`, upload média) vit dans `shared/<entité>/`. Use cases et présentation restent dans la feature qui les utilise.

Détail : [`architecture/layers.md`](../architecture/layers.md).

## Conséquences

- ✅ Chaque membre travaille dans ses dossiers → peu de conflits git.
- ✅ Domaine testable sans Flutter ni Firebase ; repositories surchargeables en test.
- ❌ Plus de fichiers (interface + impl. + DTO + mapper) que nécessaire pour une app de cette taille.
