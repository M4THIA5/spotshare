# ADR-0002 — Cloudflare Worker au lieu de Cloud Functions

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Le sujet demande des fonctions serverless pour la logique critique et le masquage des clés d'API. Firebase Cloud Functions exigent le plan Blaze, exclu par [ADR-0001](0001-backend-100-gratuit.md).

## Décision

Un **Cloudflare Worker** `spotshare-api` (TypeScript, offre gratuite : 100 000 requêtes/jour) remplace les Cloud Functions. Chaque requête porte l'ID token Firebase de l'utilisateur, vérifié par le Worker (RS256, clés publiques Google).

| Rôle attendu des Cloud Functions | Solution retenue |
|---|---|
| Masquer la clé d'API cartographique | Worker `POST /v1/geocode`, `/v1/reverse-geocode` ; clé Geoapify en secret Cloudflare |
| Logique serveur critique | Worker : vérification d'identité, signature des uploads (dossier imposé par l'uid), suppression d'images |
| Agrégats (note moyenne, nombre de favoris) | Transactions client **validées par les règles Firestore** ([ADR-0011](0011-compteurs-valides-par-les-regles.md)) |
| Création du profil | Document créé par le client au premier login, contenu imposé par les règles |
| Stockage des photos | Cloudinary, upload signé par le Worker ([ADR-0014](0014-images-cloudinary.md)) |

Même modèle d'exécution (fonctions serverless déployées, secrets hors du code), autre fournisseur.

## Alternatives écartées

- Cloud Functions : plan Blaze.
- Vercel / Netlify Functions : moins adaptés aux secrets + vérification de JWT.

## Conséquences

- ✅ Secrets chiffrés (`wrangler secret put`), déploiement en une commande, tests avec Vitest.
- ❌ Écart assumé vis-à-vis du sujet, à justifier en soutenance.
- ❌ Pas de triggers Firestore : toute logique « réactive » doit être faite par le client et validée par les règles.
