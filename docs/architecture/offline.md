# Mode offline et persistance locale

## Stratégie

| Besoin | Mécanisme |
|---|---|
| Consulter les spots déjà vus | Table `cached_spots` (JSON du DTO), écrite à chaque lecture réussie ; lecture en repli quand le réseau échoue |
| Consulter les images déjà vues | Cache disque de `cached_network_image` ; images de couverture du feed préchargées |
| Agir hors-ligne | Table `sync_queue` : chaque écriture devient une opération rejouable |
| Photo prise hors-ligne | Fichier copié dans le répertoire documents de l'app + table `pending_media` ; upload par le `SyncService` |
| Compteurs hors-ligne | Dernières valeurs connues stockées avec le spot en cache |
| Savoir ce qui est en attente | `pendingSyncCountProvider` (stream sur la table) → badge dans l'UI |

Le cache Firestore natif reste activé (bonus transparent), mais **le comportement offline exigé repose sur `sqflite`**, que l'on contrôle et que l'on peut tester. Les transactions Firestore nécessitant le réseau, toutes les écritures passent par la file et sont exécutées par le `SyncService` une fois en ligne ; l'UI est mise à jour de façon optimiste.

## Schéma local (`core/database/local_database.dart`, version 1)

```sql
CREATE TABLE cached_spots (
  id            TEXT PRIMARY KEY,
  json          TEXT    NOT NULL,          -- DTO sérialisé (compteurs inclus)
  comment_count INTEGER,                   -- dernière valeur de count()
  cached_at     INTEGER NOT NULL,          -- epoch ms
  feed_order    INTEGER                    -- position dans le dernier feed chargé
);

CREATE TABLE cached_users (
  id         TEXT PRIMARY KEY,             -- profils d'auteurs affichés
  json       TEXT    NOT NULL,
  cached_at  INTEGER NOT NULL
);

CREATE TABLE sync_queue (
  id          TEXT PRIMARY KEY,            -- uuid de l'opération
  user_id     TEXT    NOT NULL,            -- auteur de l'action
  type        TEXT    NOT NULL,            -- createSpot | updateSpot | addComment | deleteComment | setRating | setFavorite
  payload     TEXT    NOT NULL,            -- JSON
  created_at  INTEGER NOT NULL,
  attempts    INTEGER NOT NULL DEFAULT 0,
  last_error  TEXT,
  status      TEXT    NOT NULL DEFAULT 'pending'   -- pending | failed
);

CREATE TABLE pending_media (
  id           TEXT PRIMARY KEY,           -- imageId (devient le public_id Cloudinary)
  operation_id TEXT    NOT NULL REFERENCES sync_queue(id) ON DELETE CASCADE,
  local_path   TEXT    NOT NULL,
  remote_url   TEXT                        -- rempli après upload (reprise partielle)
);
```

Migrations : `onUpgrade` avec un `switch` sur la version ; chaque changement de schéma incrémente la version.

## Synchronisation

- Déclencheurs : passage hors-ligne → en ligne (`connectivity_plus`), retour de l'app au premier plan, après chaque nouvelle opération si en ligne.
- Ordre : FIFO strict (un commentaire sur un spot créé hors-ligne passe après la création du spot).
- **Idempotence** : identifiants (spot, commentaire, image) générés **côté client** avant mise en file. Rejouer = réécrire le même document / le même `public_id` (upload en `overwrite`) → aucun doublon. Notes et favoris sont des transactions qui relisent l'état courant : un rejeu ne compte jamais deux fois.
- **Changement de compte** : seules les opérations du compte connecté sont rejouées (`next(userId)`) ; les autres attendent sa reconnexion. Les règles Firestore ne suffisent pas : elles ne connaissent que l'uid courant et accepteraient la note d'Alice au nom de Bob. Le `SyncService` (O2) vérifie aussi que le compte n'a pas changé pendant le cycle.
- Reprise partielle : une image déjà envoyée a son `remote_url` renseigné et n'est pas renvoyée.
- Échec : `NetworkFailure` → arrêt du cycle, nouvel essai au prochain déclencheur. Autre `Failure` → `attempts + 1` ; à 5 essais → `status = failed`, visible dans l'UI (réessayer / abandonner).
- Un seul cycle de synchro à la fois (verrou en mémoire dans `SyncService`).

## Décisions liées

- [ADR-0009](../adr/0009-file-de-synchro-sqflite.md) — File de synchronisation `sqflite` pour toutes les écritures
- [ADR-0010](../adr/0010-identifiants-generes-cote-client.md) — Identifiants générés côté client
- [ADR-0013](../adr/0013-count-pour-les-commentaires.md) — Nombre de commentaires par `count()`
