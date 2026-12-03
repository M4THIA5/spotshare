# Vue d'ensemble de l'architecture

Comment SpotShare est construit : application mobile Flutter **Android + iOS** (téléphones et tablettes) et ses services backend. Le détail des services backend (collections Firestore, règles, API serverless) est dans [`backend.md`](../backend.md) ; les justifications des choix dans [`adr/`](../adr/).

## Exigences structurantes

| Exigence | Réponse architecturale | Détail |
|---|---|---|
| **Coût nul** (contrainte d'équipe) | Uniquement des offres gratuites sans carte bancaire : Firebase **Spark**, Cloudflare Workers Free, Cloudinary Free, Geoapify Free, tuiles OSM | [ADR-0001](../adr/0001-backend-100-gratuit.md) |
| Clean Architecture (presentation / domain / data / repository) | Découpage par feature puis par couche, règles de dépendances vérifiées en revue | [`layers.md`](layers.md) |
| Riverpod ou BLoC | Riverpod 3, sans génération de code | [`state-management.md`](state-management.md) |
| Rebuilds isolés, états async explicites | Providers `family` par élément, `select`, `AsyncValue` | [`state-management.md`](state-management.md) |
| Feed vertical + carte avec proximité et clustering | `PageView.builder` vertical, `flutter_map` + clustering, requêtes geohash | [`flows.md`](flows.md), [`map.md`](map.md) |
| Création avec photo, annotation, localisation | `image_picker`, `CustomPainter` maison, `geolocator`, géocodage via l'API serverless | [`media.md`](media.md), [`map.md`](map.md) |
| Offline : cache, navigation, capture différée | Base locale `sqflite` (cache + file de synchro) + cache images | [`offline.md`](offline.md) |
| Firebase Auth, Firestore, règles strictes | Auth email + Google, règles versionnées et testées, compteurs validés par les règles | [`security.md`](security.md), [`backend.md`](../backend.md) |
| Fonctions serverless pour la logique critique et le masquage des clés | **Cloudflare Worker** `spotshare-api` | [ADR-0002](../adr/0002-cloudflare-worker-au-lieu-de-cloud-functions.md) |
| Thème clair/sombre, FR/EN persistés, responsive | `ThemeData` M3 + ARB + `shared_preferences`, breakpoints | [`ui.md`](ui.md) |
| Tests unitaires et widgets | `flutter_test` + `mocktail`, émulateurs Firebase pour les règles, Vitest pour le Worker | [`testing.md`](testing.md) |

## Schéma général

```mermaid
flowchart LR
  subgraph Mobile["App Flutter (Android / iOS)"]
    UI[Presentation<br/>widgets + Riverpod]
    DOM[Domain<br/>entités, use cases]
    DATA[Data<br/>repositories, DTO]
    LDB[(sqflite<br/>cache + file synchro)]
    IMG[(Cache images<br/>cached_network_image)]
    UI --> DOM
    DATA --> DOM
    DATA --> LDB
    UI --> IMG
  end

  subgraph Firebase["Firebase (plan Spark gratuit)"]
    AUTH[Authentication]
    FS[(Cloud Firestore<br/>+ règles)]
    HOST[Hosting<br/>liens profonds]
  end

  subgraph CF["Cloudflare (Workers Free)"]
    API[Worker spotshare-api<br/>secrets chiffrés]
  end

  CDN[(Cloudinary<br/>stockage + CDN images)]
  GEO[Geoapify<br/>géocodage]
  OSM[Tuiles OpenStreetMap]

  DATA --> AUTH
  DATA --> FS
  DATA -->|ID token Firebase| API
  DATA -->|upload signé| CDN
  UI -->|images transformées| CDN
  API -->|clé secrète| GEO
  API -->|secret API| CDN
  API -.->|vérifie le jeton<br/>clés publiques Google| AUTH
  UI -->|tuiles sans clé| OSM
  HOST -.->|App Links / Universal Links| Mobile
```

Principes :
- **L'app ne possède aucun secret.** Toute opération nécessitant une clé (géocodage, signature d'upload, suppression d'images) passe par le Worker.
- **Le Worker fait confiance uniquement à Firebase Auth** : chaque requête porte l'ID token Firebase de l'utilisateur, vérifié cryptographiquement.
- **Firestore est protégé par ses règles**, y compris pour les compteurs (note, favoris) que le client met à jour dans des transactions dont les règles vérifient la cohérence.
- **L'offline est géré explicitement** par la couche data (cache + file de synchro), pas délégué implicitement au SDK.

## Limites connues

- **Suppression d'un spot** : sans trigger serveur, les sous-collections (`ratings`, `comments`) et les favoris des autres utilisateurs ne sont pas supprimés. Ils deviennent inaccessibles (aucune requête ne les atteint) ; un favori pointant vers un spot disparu est retiré par son propriétaire au prochain affichage du dashboard.
- **Quotas gratuits** (détail dans [`backend.md`](../backend.md)) : suffisants pour le développement et la démo, pas pour une mise en production.
- **Tuiles OSM** : usage modéré uniquement ; en production il faudrait un fournisseur de tuiles dédié (via proxy pour ne pas exposer de clé).

## Décisions liées

- [ADR-0001](../adr/0001-backend-100-gratuit.md) — Backend 100 % gratuit
- [ADR-0002](../adr/0002-cloudflare-worker-au-lieu-de-cloud-functions.md) — Cloudflare Worker au lieu de Cloud Functions
