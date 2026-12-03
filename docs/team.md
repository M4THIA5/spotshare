# Organisation de l'équipe

## Répartition

| Membre | Features (axes du sujet) | Part backend |
|---|---|---|
| Mathias | **feed** (feed vertical, carte, clustering, proximité) + **spot_detail** | index Firestore, requêtes geohash, `count()` |
| Lucas | **spot_editor** (formulaire, photo, annotation, localisation) + **offline** (base locale, file, synchro) | Worker : routes média (Cloudinary) et géocodage (Geoapify) + tests Vitest |
| PE | **auth** (connexion, profil, dashboard) + **social** (favoris, commentaires, notes, partage, deep links) | `firestore.rules` + tests de règles, Hosting, script admin |

Socle commun (`core/`, `shared/`, thème, l10n, routing) : réalisé ensemble en début de projet, commits répartis.

> Reporter ce tableau dans le README.

## Jalons

| Période | Objectif |
|---|---|
| 03 → 07/12 | Socle : comptes gratuits (Firebase Spark, Cloudflare, Cloudinary, Geoapify), `core/`, `shared/`, thème, l10n, routing, auth, règles v1, Worker minimal |
| 08 → 14/12 | Features en version fonctionnelle de bout en bout (en ligne) |
| 15 → 21/12 | Offline complet, carte + clustering, annotation, compteurs, deep links |
| 22 → 28/12 | Tests (chaque use case, repository, notifier ; règles ; Worker), responsive tablette, animations, README + captures |
| 29/12 → 01/01 | Gel des fonctionnalités, corrections, build release sur appareils physiques, répétition de soutenance |

Le dépôt doit être complet **au moins 2 semaines avant la soutenance** : avancer le gel si la date de soutenance l'impose.

