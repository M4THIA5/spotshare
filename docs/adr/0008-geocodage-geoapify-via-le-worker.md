# ADR-0008 — Géocodage Geoapify via le Worker

- Statut : acceptée
- Date : 03/12/2026

## Contexte

L'éditeur de spot permet de rechercher une adresse (autocomplétion) et de convertir une position GPS en adresse. Le sujet exige que la clé d'API cartographique soit masquée.

## Décision

Le client appelle `POST /v1/geocode` et `/v1/reverse-geocode` du Worker ([ADR-0002](0002-cloudflare-worker-au-lieu-de-cloud-functions.md)), qui interroge **Geoapify** avec une clé stockée en secret Cloudflare. Côté app : debounce 400 ms, 3 caractères minimum.

## Alternatives écartées

- Google Geocoding : facturation GCP.
- Nominatim : autocomplétion interdite par sa politique d'usage.

## Conséquences

- ✅ Clé jamais exposée ; offre gratuite (3 000 crédits/jour) sans carte.
- ❌ Recherche d'adresse indisponible hors-ligne : seul le GPS fonctionne.
