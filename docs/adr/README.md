# Architecture Decision Records

Une ADR explique **pourquoi** un choix a été fait : contexte, décision, alternatives écartées, conséquences. Le **comment** est dans [`../architecture/`](../architecture/).

## Index

| # | Décision | Statut |
|---|---|---|
| [0001](0001-backend-100-gratuit.md) | Backend 100 % gratuit (Firebase Spark, Cloudflare, Cloudinary, Geoapify, OSM) | acceptée |
| [0002](0002-cloudflare-worker-au-lieu-de-cloud-functions.md) | Cloudflare Worker au lieu de Cloud Functions | acceptée |
| [0003](0003-clean-architecture-par-feature.md) | Clean Architecture découpée par feature, `shared/` pour les modèles communs | acceptée |
| [0004](0004-riverpod-sans-generation-de-code.md) | Riverpod 3 sans génération de code | acceptée |
| [0005](0005-pas-de-freezed-ni-json-serializable.md) | Pas de `freezed` ni `json_serializable` | acceptée |
| [0006](0006-material-ui.md) | Package `material_ui` | acceptée |
| [0007](0007-flutter-map-et-osm.md) | `flutter_map` + tuiles OSM | acceptée |
| [0008](0008-geocodage-geoapify-via-le-worker.md) | Géocodage Geoapify via le Worker | acceptée |
| [0009](0009-file-de-synchro-sqflite.md) | File de synchronisation `sqflite` pour toutes les écritures | acceptée |
| [0010](0010-identifiants-generes-cote-client.md) | Identifiants générés côté client | acceptée |
| [0011](0011-compteurs-valides-par-les-regles.md) | Compteurs mis à jour par le client, validés par les règles | acceptée |
| [0012](0012-pas-de-denormalisation.md) | Aucune dénormalisation (auteur, favoris) | acceptée |
| [0013](0013-count-pour-les-commentaires.md) | Nombre de commentaires par `count()` | acceptée |
| [0014](0014-images-cloudinary.md) | Images sur Cloudinary, dossier imposé par le Worker | acceptée |
| [0015](0015-hosting-pour-les-liens-profonds.md) | Firebase Hosting pour les liens profonds | acceptée |
| [0016](0016-annotation-custom-painter.md) | Annotation des photos avec un `CustomPainter` maison | acceptée |

## Ajouter une décision

1. Copier le modèle ci-dessous dans `NNNN-titre-court.md` (numéro suivant).
2. L'ajouter à l'index, dans la même PR que le code concerné.
3. Une ADR acceptée ne se modifie pas : pour changer d'avis, écrire une nouvelle ADR et passer l'ancienne en « remplacée par ADR-NNNN ».

```markdown
# ADR-NNNN — Titre

- Statut : proposée | acceptée | remplacée par ADR-NNNN
- Date : JJ/MM/AAAA

## Contexte

Le problème, les contraintes.

## Décision

Ce qui est retenu.

## Alternatives écartées

- Option : raison.

## Conséquences

- ✅ Bénéfice.
- ❌ Coût, limite.
```
