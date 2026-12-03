# ADR-0007 — `flutter_map` + tuiles OpenStreetMap

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Le feed propose une vue carte secondaire avec filtre de proximité et clustering. Aucune clé d'API ne doit se trouver dans le client ([ADR-0001](0001-backend-100-gratuit.md), exigence de masquage des clés).

## Décision

`flutter_map` + `latlong2` avec tuiles OSM (aucune clé), `flutter_map_marker_cluster` pour le clustering, `geoflutterfire_plus` (geohash) pour les requêtes par rayon.

Détail : [`architecture/map.md`](../architecture/map.md).

## Alternatives écartées

- `google_maps_flutter` : clé dans l'app et compte de facturation GCP.
- Filtrer tous les spots côté client : ne passe pas à l'échelle.

## Conséquences

- ✅ Rien à masquer côté client, gratuit.
- ❌ Politique d'usage OSM : usage modéré, `userAgentPackageName` et attribution obligatoires. En production il faudrait un fournisseur de tuiles dédié.
- ❌ Rendu moins riche que Google Maps.
