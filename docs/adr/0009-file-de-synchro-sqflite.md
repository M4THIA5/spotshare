# ADR-0009 — File de synchronisation `sqflite` pour toutes les écritures

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Le sujet exige la consultation hors-ligne et la capture de photos hors-ligne avec synchronisation automatique. Le cache natif de Firestore ne couvre ni les uploads d'images ni les transactions (qui nécessitent le réseau), et son comportement est difficile à tester.

## Décision

- Base locale **`sqflite`** : cache (`cached_spots`, `cached_users`) + file d'opérations (`sync_queue`, `pending_media`).
- **Toutes** les écritures (création de spot, commentaire, note, favori) deviennent une `SyncOperation` mise en file, rejouée par un `SyncService` (FIFO, une seule exécution à la fois).
- UI optimiste : l'état local « en attente » est affiché immédiatement.
- Le cache Firestore natif reste activé, mais le comportement exigé repose sur `sqflite`.

Détail : [`architecture/offline.md`](../architecture/offline.md).

## Alternatives écartées

- `drift` : génération de code ([ADR-0005](0005-pas-de-freezed-ni-json-serializable.md)).
- `isar` : maintenance incertaine.
- `hive` : pas de requêtes.
- Cache Firestore seul : pas d'upload d'images hors-ligne, pas testable.

## Conséquences

- ✅ Comportement identique en ligne et hors-ligne, entièrement testable.
- ✅ SQL simple, transactions, migrations explicites.
- ❌ Synchro à écrire et tester (idempotence → [ADR-0010](0010-identifiants-generes-cote-client.md)).
