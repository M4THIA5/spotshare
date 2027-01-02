# Choix techniques et packages

Le **pourquoi** détaillé des choix structurants est dans les ADR listées en bas de page.

Versions exactes : `pubspec.yaml` / `pubspec.lock`.

| Besoin | Choix | Pourquoi | Alternatives écartées |
|---|---|---|---|
| UI | `material_ui` | Package Material officiel ; `flutter/material.dart` déprécié depuis Flutter 3.47 | — |
| État / DI | `flutter_riverpod` 3 | Imposé (Riverpod ou BLoC) ; DI + état dans un seul outil ; overrides en test | BLoC (plus verbeux), `riverpod_generator` (codegen difficile à expliquer) |
| Navigation | `go_router` | Routes déclaratives, redirection selon l'auth, deep links natifs, `StatefulShellRoute` pour les onglets | Navigator 1.0 (pas de deep link propre) |
| Auth | `firebase_auth`, `google_sign_in` | Email/mdp + OAuth Google, gratuits sur Spark, session persistée | — |
| Base distante | `cloud_firestore` | Imposé ; temps réel ; requêtes d'agrégation `count()` | — |
| API serverless | `http` → Cloudflare Worker | Gratuit (100 000 requêtes/jour), secrets chiffrés, déploiement en une commande | Cloud Functions (Blaze), Vercel/Netlify (moins adaptés aux secrets + JWT) |
| Images | Cloudinary (upload HTTP signé) | Gratuit, CDN, redimensionnement par URL (miniatures du feed) | Firebase Storage (Blaze), base64 dans Firestore (limite 1 Mo, pas de cache par URL) |
| Base locale | `sqflite` + `path_provider` | SQL simple et explicable, pas de codegen, transactions | `drift` (codegen), `isar` (maintenance incertaine), `hive` (pas de requêtes) |
| Préférences | `shared_preferences` | Langue et thème disponibles avant connexion | — |
| Réseau | `connectivity_plus` | Déclenche la synchro au retour du réseau | — |
| Images distantes | `cached_network_image` | Imposé ; cache disque = consultation offline | — |
| Photos | `image_picker` | Caméra + galerie, redimensionnement à la capture | `camera` (UI à refaire entièrement) |
| Compression | `flutter_image_compress` | L'export de l'annotation est un PNG lourd → JPEG ~85 % | — |
| Annotation | `CustomPainter` maison | ~150 lignes, entièrement explicable, aucune dépendance | packages de dessin (boîte noire en soutenance) |
| Géolocalisation | `geolocator` | Position GPS + permissions | `location` |
| Carte | `flutter_map` + `latlong2` | Tuiles OSM **sans clé** → rien à masquer côté client, gratuit | `google_maps_flutter` (clé dans l'app, compte de facturation GCP) |
| Clustering | `flutter_map_marker_cluster` | Clustering natif pour `flutter_map` (impose `flutter_map < 8.4` : la 8.4 ajoute `Marker.useDimensionsInMeters`, que `MarkerNode` 8.2.2 n'implémente pas) | Clustering maison |
| Proximité | `geoflutterfire_plus` | Requêtes par rayon via geohash sur Firestore | Filtrage côté client de tous les spots |
| Géocodage | Geoapify (via le Worker) | Offre gratuite sans carte (3 000 crédits/jour), autocomplétion + inverse | Google Geocoding (facturation GCP), Nominatim (pas d'autocomplétion autorisée) |
| Partage | `share_plus` | Share sheet natif | — |
| l10n | `flutter_localizations`, `intl` (ARB, `gen-l10n`) | Standard Flutter | `easy_localization` |
| Tests | `flutter_test`, `mocktail` | Mocks sans génération de code | `mockito` (codegen) |
| Lints | `flutter_lints` | Imposé | — |

## Décisions liées

- [ADR-0001](../adr/0001-backend-100-gratuit.md) — Backend 100 % gratuit
- [ADR-0004](../adr/0004-riverpod-sans-generation-de-code.md) — Riverpod 3 sans génération de code
- [ADR-0005](../adr/0005-pas-de-freezed-ni-json-serializable.md) — Pas de `freezed` ni `json_serializable`
- [ADR-0006](../adr/0006-material-ui.md) — Package `material_ui`
- [ADR-0007](../adr/0007-flutter-map-et-osm.md) — `flutter_map` + tuiles OpenStreetMap
- [ADR-0008](../adr/0008-geocodage-geoapify-via-le-worker.md) — Géocodage Geoapify via le Worker
- [ADR-0009](../adr/0009-file-de-synchro-sqflite.md) — File de synchronisation `sqflite` pour toutes les écritures
- [ADR-0014](../adr/0014-images-cloudinary.md) — Images sur Cloudinary, dossier imposé par le Worker
- [ADR-0016](../adr/0016-annotation-custom-painter.md) — Annotation des photos avec un `CustomPainter` maison
