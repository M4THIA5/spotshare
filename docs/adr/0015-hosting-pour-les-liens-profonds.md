# ADR-0015 — Firebase Hosting pour les liens profonds

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Le partage d'un spot doit produire un lien qui ouvre l'app. Firebase Dynamic Links a été arrêté en 2025.

## Décision

Liens `https://<project-id>.web.app/spots/<id>`, même chemin que la route `go_router`. Android App Links et iOS Universal Links, fichiers de vérification (`assetlinks.json`, `apple-app-site-association`) et page de repli servis par **Firebase Hosting** (gratuit sur Spark).

Détail : [`architecture/navigation.md`](../architecture/navigation.md) ; [`backend.md`](../backend.md) §8.

## Conséquences

- ✅ Gratuit, aucun service tiers.
- ❌ Fichiers de vérification à maintenir (empreinte de signature Android, Team ID iOS).
