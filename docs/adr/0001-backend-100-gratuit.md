# ADR-0001 — Backend 100 % gratuit

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Projet étudiant sans budget. Aucun membre ne veut renseigner de carte bancaire ni risquer une facture. Le sujet cite des services Firebase (Cloud Functions, Storage) qui exigent le plan **Blaze** (facturation à l'usage).

## Décision

N'utiliser que des offres gratuites **sans carte bancaire** : Firebase **Spark** (Auth, Firestore, Hosting), Cloudflare Workers Free, Cloudinary Free, Geoapify Free, tuiles OpenStreetMap.

## Conséquences

- ✅ Aucune facture possible : les quotas sont plafonnés par les fournisseurs.
- ❌ Pas de Cloud Functions, Cloud Storage ni Secret Manager Firebase → voir [ADR-0002](0002-cloudflare-worker-au-lieu-de-cloud-functions.md), [ADR-0011](0011-compteurs-valides-par-les-regles.md), [ADR-0014](0014-images-cloudinary.md).
- ❌ Quotas suffisants pour le développement et la démo, pas pour une mise en production (détail : [`backend.md`](../backend.md) §1.1).
