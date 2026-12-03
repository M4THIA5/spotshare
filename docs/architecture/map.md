# Carte, géolocalisation, géocodage

- **Carte** : `flutter_map` + tuiles OpenStreetMap (`userAgentPackageName` renseigné, attribution affichée — politique d'usage OSM, usage modéré). Aucune clé côté client.
- **Clustering** : `flutter_map_marker_cluster` ; tap sur un marqueur → aperçu → fiche lieu (`Hero`).
- **Proximité** : `geoflutterfire_plus` sur le champ `geo` des spots (geohash + GeoPoint) ; rayon réglable (1 / 5 / 20 km) ; filtre de catégorie appliqué côté client sur le résultat.
- **Position** : `geolocator` (permission explicite ; en cas de refus → carte centrée sur la dernière position connue ou une ville par défaut).
- **Géocodage** (adresse ↔ coordonnées) : Worker `POST /v1/geocode` et `/v1/reverse-geocode`, qui appellent Geoapify avec une **clé stockée en secret Cloudflare**. Recherche d'adresse : debounce 400 ms, 3 caractères minimum.

## Décisions liées

- [ADR-0007](../adr/0007-flutter-map-et-osm.md) — `flutter_map` + tuiles OpenStreetMap
- [ADR-0008](../adr/0008-geocodage-geoapify-via-le-worker.md) — Géocodage Geoapify via le Worker
