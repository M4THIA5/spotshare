# Plan d'implémentation — SpotShare

Découpage du travail en **tâches de la taille d'une PR**. Chaque tâche = une branche `feat/<id>-<slug>` (ex. `feat/S3-theme`) = une PR revue par un autre membre.

- Renvois : `arch/x` = `docs/architecture/x.md`, `team` = `docs/team.md`, `ADR-NNNN` = `docs/adr/NNNN-*.md`, `BE §n` = section de `docs/backend.md`.
- Répartition (`docs/team.md`) : Mathias = feed + spot_detail, Lucas = spot_editor + offline, PE = auth + social.
- Une fois la tâche terminée, cocher sa case (`[ ] ID` → `[x] ID`) sur la ligne de cases en bas de la section de sa feature, via un commit dédié `docs(plan): check <ID>`. Une tâche n'est terminée que si : `flutter analyze` propre, tests de la tâche écrits et verts, chaînes en ARB FR/EN, thème clair + sombre vérifié.

## Graphe des dépendances

```mermaid
flowchart LR
  S[Lot 0 — Socle] --> AU[auth]
  S --> SP[shared/spot]
  S --> OF1[offline : base + file]
  AU --> SO[social]
  SP --> FE[feed]
  SP --> SD[spot_detail]
  SP --> ED[spot_editor]
  OF1 --> ED
  OF1 --> SO
  OF1 --> OF2[offline : SyncService]
  W[Worker] --> ED
  FE --> MAP[carte]
  SD --> SO
```

Point de blocage principal : la **file de synchro** (O1/O2) est utilisée par l'éditeur et le social. La `sealed class SyncOperation` (arch/domain) est donc définie dès le socle, pour que chacun puisse enfiler ses opérations avant que le `SyncService` soit fini.

---

## Lot 0 — Socle commun (03 → 07/12)

Réparti entre les 3 membres pour équilibrer l'historique git.

| ID | Tâche | Qui | Réf. |
|---|---|---|---|
| S1 | Comptes gratuits (Firebase Spark, Cloudflare, Cloudinary, Geoapify), `flutterfire configure`, `.env.example`, `core/config/env.dart`, ajout des packages au `pubspec.yaml` | Mathias | arch/stack, arch/environments ; BE §9 |
| S2 | `core/error/failure.dart` (sealed `Failure`), `core/widgets/` (`LoadingView`, `ErrorView`), helper de test `pumpApp` | Mathias | arch/domain, arch/testing |
| S3 | `core/theme/` (M3 clair/sombre, `Spacing`, `Breakpoints`), `ThemeModeNotifier` persisté | Lucas | arch/ui |
| S4 | `core/l10n/` + `lib/l10n/app_fr.arb` / `app_en.arb`, `LocaleNotifier` persisté | Lucas | arch/ui |
| S5 | `core/database/local_database.dart` (schéma v1 complet), `localDatabaseProvider`, `sharedPreferencesProvider`, `main.dart` / `app.dart` | Lucas | arch/flows, arch/offline |
| S6 | `core/routing/app_router.dart` : routes + `StatefulShellRoute` (pages vides), `NavigationBar` / `NavigationRail` responsive | PE | arch/navigation, arch/ui |
| S7 | `core/firebase/firebase_providers.dart`, branchement émulateurs, `firebase.json`, `firestore.rules` v1 (refus par défaut) + projet `backend/rules-tests` | PE | BE §2, §5, §10 |
| S8 | `core/api/api_client.dart` (ID token, erreurs → `Failure`) + Worker minimal : routeur, `auth.ts`, `http.ts`, tests Vitest | Lucas | BE §7.1–7.3, §7.5 |
| S9 | `shared/spot` : entités `Spot`, `SpotCategory`, `SpotDraft`, DTO, mappers, interface `SpotRepository` + tests des mappers | Mathias | arch/domain ; BE §4.5 |
| S10 | `shared/user` : `UserProfile`, `UserPreferences`, DTO, mappers, `UserRepository` + tests | PE | arch/domain ; BE §4.3 |
| S11 | `SyncOperation` (sealed, domaine) + interface `SyncQueue` | Lucas | arch/domain, arch/offline |

- [x] S1 · [x] S2 · [x] S3 · [ ] S4 · [ ] S5 · [ ] S6 · [ ] S7 · [ ] S8 · [x] S9 · [ ] S10 · [ ] S11

---

## Feature `auth` — PE

| ID | Tâche | Dépend de | Réf. |
|---|---|---|---|
| AU1 | Connexion / inscription email + mot de passe (use cases, `authStateProvider`, pages, validation des champs) | S6, S7 | arch/flows ; BE §3 |
| AU2 | Connexion Google | AU1 | BE §3 |
| AU3 | `EnsureUserProfile` au premier login (transaction) + règles `users/{uid}` + tests de règles | AU1, S10 | arch/flows ; BE §4.3, §5 |
| AU4 | Redirections `go_router` (`/login?from=`) | AU1, S6 | arch/navigation |
| AU5 | Édition du profil (avatar via upload média, bio, préférences) | AU3, ED4 (upload) | BE §4.3 |
| AU6 | Dashboard : mes spots + mes favoris (retrait des favoris orphelins) | AU3, SO1 | arch/overview ; BE §4.8 |
| AU7 | Paramètres : langue, thème, déconnexion, suppression du compte | AU3, S3, S4 | BE §3.1 |

Tests : use cases, `AuthNotifier`, widget formulaire de connexion.

- [ ] AU1 · [ ] AU2 · [ ] AU3 · [ ] AU4 · [ ] AU5 · [ ] AU6 · [ ] AU7

---

## Feature `feed` — Mathias

| ID | Tâche | Dépend de | Réf. |
|---|---|---|---|
| FE1a | `SpotRepository` impl. — partie distante : `SpotRemoteDataSource` (Firestore), interface `SpotLocalDataSource`, `SpotRepositoryImpl` (lectures, repli hors-ligne, erreurs → `Failure`) + tests (sources mockées) | S9 | arch/offline ; BE §4.8 |
| FE1b | `SpotRepository` impl. — cache local : `SpotLocalDataSource` sqflite (`cached_spots`, `feed_order`) + tests, `spotRepositoryProvider` | FE1a, S5, S7 | arch/offline, arch/state-management |
| FE2 | `FeedNotifier` : pagination 10 par 10, filtre catégorie + tests | FE1b | arch/state-management, arch/flows |
| FE3 | Feed vertical plein écran (`PageView.builder`), URLs Cloudinary transformées, précache image suivante | FE2 | arch/flows, arch/media |
| FE4 | Carte du feed : auteur, note, nb commentaires, emplacements pour les boutons social (providers `family` isolés) | FE3 | arch/state-management |
| FE5 | Index Firestore + requêtes geohash (`geoflutterfire_plus`) | FE1a | arch/map ; BE §4.9 |
| FE6 | Vue carte : `flutter_map` + OSM, `geolocator`, rayon 1/5/20 km, clustering, aperçu → fiche (`Hero`) | FE5 | arch/map |

Tests : `FeedNotifier`, repository (sources mockées), widget carte.

- [x] FE1a · [ ] FE1b · [ ] FE2 · [ ] FE3 · [ ] FE4 · [x] FE5 · [ ] FE6

---

## Feature `spot_detail` — Mathias

| ID | Tâche | Dépend de | Réf. |
|---|---|---|---|
| SD1 | `GetSpotDetail` + `spotDetailProvider(id)` (moyenne calculée par le domaine) | FE1b | arch/state-management, ADR-0011 |
| SD2 | Page fiche lieu : infos, catégorie, adresse, tags, auteur ; mise en page 2 colonnes sur tablette | SD1 | arch/ui |
| SD3 | Carrousel d'images (swipe) + plein écran `InteractiveViewer`, `Hero` depuis feed / carte | SD2 | arch/media |
| SD4 | Liste des avis (notes + commentaires) | SD2, SO2 | BE §4.6, §4.7 |
| SD5 | Suppression d'un spot par l'auteur (Firestore + `DELETE /v1/media/spots/{id}`) | SD2, ED4 | arch/media ; BE §7.4 |

Tests : use case, widget fiche lieu (états loading / data / error).

- [ ] SD1 · [ ] SD2 · [ ] SD3 · [ ] SD4 · [ ] SD5

---

## Feature `spot_editor` — Lucas

| ID | Tâche | Dépend de | Réf. |
|---|---|---|---|
| ED1 | `SpotEditorNotifier` + formulaire avec validation temps réel (création et modification) | S9 | arch/state-management, arch/navigation |
| ED2 | Photo caméra / galerie (`image_picker`), prévisualisation du brouillon | ED1 | arch/media |
| ED3 | Annotation par dessin : `AnnotationNotifier`, `CustomPainter`, annuler / refaire, export JPEG | ED2 | arch/media |
| ED4 | Worker : `POST /v1/media/sign` + routes `DELETE` + tests ; data source d'upload Cloudinary signé (`shared/media`) | S8 | BE §7.4 ; arch/media |
| ED5 | Worker : `/v1/geocode`, `/v1/reverse-geocode` (Geoapify) + tests | S8 | BE §7.4 |
| ED6 | Localisation : GPS (`geolocator`) ou recherche d'adresse (debounce 400 ms, 3 car. min) | ED1, ED5 | arch/map |
| ED7 | Publication : `createSpot` / `updateSpot` → `CreateSpotOperation` dans la file ; règles `spots/{id}` + tests | ED1, O1 | arch/flows ; BE §4.5, §5 |

Tests : `SpotEditorNotifier`, validateurs, `AnnotationNotifier`, widget formulaire.

- [ ] ED1 · [ ] ED2 · [ ] ED3 · [ ] ED4 · [ ] ED5 · [ ] ED6 · [ ] ED7

---

## Feature `social` — PE

Toutes les écritures passent par la file de synchro (UI optimiste).

| ID | Tâche | Dépend de | Réf. |
|---|---|---|---|
| SO1 | Favoris : `FavoriteNotifier(spotId)`, bouton qui seul se reconstruit, transaction `favoriteCount ± 1` + règles `getAfter` + tests de règles | O1, FE4 | arch/flows ; BE §4.4, §6.2 |
| SO2 | Commentaires : stream, ajout, suppression, `count()` ; règles + tests | O1, SD2 | BE §4.7 ; ADR-0013 |
| SO3 | Notation 1–5 : transaction delta `ratingSum` / `ratingCount` + règles + tests | O1, FE4 | arch/flows ; BE §6.1 |
| SO4 | Partage : `share_plus` + lien `https://<host>/spots/<id>` | SD2 | arch/navigation |
| SO5 | Deep links : Hosting (`assetlinks.json`, `apple-app-site-association`, `spot.html`), App Links Android, Universal Links iOS | SO4 | BE §8 ; arch/navigation |
| SO6 | Script `set-admin.ts` + règles du rôle admin | S7 | BE §2, §5 |

Tests : notifiers favori / note, widget bouton favori, règles Firestore.

- [ ] SO1 · [ ] SO2 · [ ] SO3 · [ ] SO4 · [ ] SO5 · [ ] SO6

---

## Feature `offline` — Lucas

| ID | Tâche | Dépend de | Réf. |
|---|---|---|---|
| O1 | `SyncQueue` impl. sqflite (`sync_queue`, `pending_media`), `pendingSyncCountProvider` | S5, S11 | arch/offline |
| O2 | `SyncService` : FIFO, verrou, idempotence, reprise partielle des images, 5 essais → `failed` | O1, ED4 | arch/offline |
| O3 | Déclencheurs : `connectivity_plus`, retour au premier plan, après chaque enfilage | O2 | arch/offline |
| O4 | Capture photo hors-ligne (copie dans documents + `pending_media`) | O1, ED2 | arch/offline |
| O5 | UI : bandeau hors-ligne, badge « en attente », écran des opérations échouées (réessayer / abandonner) | O1 | arch/offline |
| O6 | Cache des profils auteurs (`cached_users`) et des images de couverture | FE1b, S10 | arch/offline |

Tests : `SyncService` (chaque type d'opération, échecs, rejeux), `SyncQueue`.

- [ ] O1 · [ ] O2 · [ ] O3 · [ ] O4 · [ ] O5 · [ ] O6

---

## Lot final — Finitions (22/12 → 01/01)

| ID | Tâche | Qui |
|---|---|---|
| F1 | Animations : `Hero` partout, `AnimatedSwitcher` entre états async | Mathias |
| F2 | Passe responsive tablette (portrait + paysage) sur tous les écrans | Mathias |
| F3 | Compléter la couverture de tests (chaque use case, repository, notifier) | tous |
| F4 | Passe l10n + thème sombre : aucune chaîne / couleur en dur | Lucas |
| F5 | README : présentation, captures clair/sombre, diagrammes archi + entités, répartition, installation, env, choix techniques | PE |
| F6 | Build release Android + iOS sur appareils physiques, script de démo | tous |

- [ ] F1 · [ ] F2 · [ ] F3 · [ ] F4 · [ ] F5 · [ ] F6

## Calendrier

Aligné sur les jalons de `docs/team.md`. Le dépôt doit être complet **≥ 2 semaines avant la soutenance** : avancer les dates si besoin.

| Période | Tâches visées |
|---|---|
| 03 → 07/12 | Lot 0 complet, AU1, AU3 |
| 08 → 14/12 | AU2, AU4, FE1a–FE4, SD1–SD3, ED1–ED2, ED4, ED7, O1, SO1–SO3 (en ligne de bout en bout) |
| 15 → 21/12 | O2–O6, FE5–FE6, ED3, ED5–ED6, SD4–SD5, SO4–SO6, AU5–AU7 |
| 22 → 28/12 | F1–F5 |
| 29/12 → 01/01 | F6, corrections, répétition de soutenance |
