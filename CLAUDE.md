# CLAUDE.md — SpotShare

App Flutter sociale de partage de « spots » (projet de fin de module, équipe de 3, Android + iOS). Riverpod 3, Clean Architecture par feature, backend 100 % gratuit (Firebase Spark + Cloudflare Worker + Cloudinary).

Tout code doit pouvoir être **expliqué et modifié en soutenance** : simple, lisible, idiomatique, sans magie.

## Documentation — lire seulement le fichier utile

| Fichier | Lire quand… |
|---|---|
| `IMPLEMENTATION.md` | Avant de démarrer une tâche : son ID, sa branche, ses dépendances, les fichiers de doc à lire. Une fois la tâche terminée, cocher sa case (`[ ] ID` → `[x] ID`) sur la ligne de cases en bas de la section de sa feature. |
| `docs/architecture/<thème>.md` | Avant d'écrire du code Flutter, le fichier du thème touché : `stack` (packages autorisés), `layers` (couches, dépendances permises, arborescence), `domain` (entités, `Failure`), `state-management` (Riverpod), `navigation` (routes, deep links), `flows` (démarrage, feed, publication, notes/favoris), `offline` (schéma SQLite, synchro), `media`, `map`, `security`, `ui`, `environments` (`.env`), `testing`, `overview` (vue d'ensemble, limites). |
| `docs/backend.md` | Toute lecture/écriture Firestore, règles de sécurité, transactions de compteurs, appel au Worker, Cloudinary, quotas, déploiement. **Source de vérité** du modèle : ne jamais inventer un champ ; toute évolution du modèle met ce fichier à jour dans la même PR (§11). |
| `docs/adr/` | Pour comprendre ou remettre en cause un choix technique (index dans `docs/adr/README.md`). Tout nouveau choix structurant = nouvelle ADR dans la même PR. |
| `docs/team.md` | Qui fait quoi, jalons. |
| `docs/consignes-spotshare.md` | Doute sur une exigence fonctionnelle (user stories §2), une exigence technique imposée (§3), un livrable (README, rendu) ou le barème (§5). |

## Règles non négociables

- Dart 3 moderne (sealed, records, pattern matching). Pas de génération de code (`freezed`, `riverpod_generator`, `json_serializable`) ; mocks avec `mocktail`.
- Importer `package:material_ui/material_ui.dart`, **jamais** `package:flutter/material.dart`.
- `domain` = Dart pur (ni Flutter ni Firebase) ; `presentation` ne touche jamais `data/`.
- `build()` ≤ 80 lignes, widgets extraits en classes, `const` partout, pas de `setState` pour l'état métier.
- Aucune chaîne UI ni couleur en dur (ARB FR/EN, thème clair/sombre).
- Aucun service payant / plan Blaze. Aucun secret dans le dépôt.
- `flutter analyze` propre, `flutter test` vert.
- Git : Conventional Commits, commits atomiques, feature branch + PR, jamais de commit direct sur `main`.
- Tâche terminée = case cochée dans `IMPLEMENTATION.md` (ex. `[ ] FE1b` → `[x] FE1b`), via un commit dédié `docs(plan): check <ID>`.
