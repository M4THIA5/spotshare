# ADR-0010 — Identifiants générés côté client

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Une opération de la file de synchro ([ADR-0009](0009-file-de-synchro-sqflite.md)) peut être rejouée (coupure réseau en plein envoi, appli tuée). Un rejeu ne doit créer aucun doublon.

## Décision

Les identifiants des spots, commentaires et images sont générés **sur l'appareil**, avant la mise en file. Rejouer une opération réécrit le même document / le même `public_id` Cloudinary (upload en `overwrite`).

## Conséquences

- ✅ Rejeux idempotents, reprise partielle des uploads possible.
- ✅ Les images peuvent être envoyées avant la création du document Firestore.
- ❌ Les règles Firestore doivent vérifier la cohérence entre l'id du document et son chemin.
