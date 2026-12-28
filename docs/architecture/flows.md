# Flux principaux

## Démarrage et session

1. `main` : `WidgetsFlutterBinding.ensureInitialized()`, `Firebase.initializeApp`, branchement sur les émulateurs si `USE_FIREBASE_EMULATOR=true`, ouverture de la base locale, lecture des préférences (langue, thème).
2. `ProviderScope` avec override de `sharedPreferencesProvider` et `localDatabaseProvider` (instances déjà initialisées).
3. `authStateProvider` (`StreamProvider<AuthUser?>` sur `authStateChanges()`, `null` = non connecté) pilote la redirection. Session persistée par Firebase Auth (jeton rafraîchi automatiquement).
4. Premier login : `EnsureUserProfile` (use case) crée `users/{uid}` dans une transaction **s'il n'existe pas** (nom = `displayName` Google ou partie locale de l'email, ramené à 2–40 caractères ; `Spotter` à défaut). Les règles imposent le contenu initial.

## Feed

- `FeedNotifier` (`AsyncNotifier<FeedState>`) charge des pages de 10 spots (`orderBy createdAt desc`, `startAfterDocument`), filtre de catégorie optionnel.
- `PageView.builder(scrollDirection: Axis.vertical)` ; à l'approche de la fin (index ≥ longueur − 3) → `loadMore()`.
- Images servies en taille écran via une URL Cloudinary transformée (`w_<largeur>,c_limit,q_auto,f_auto`) ; précache de l'image suivante.
- Chaque page chargée est écrite dans `cached_spots` → feed disponible hors-ligne.

## Publication d'un spot (en ligne ou non)

```mermaid
sequenceDiagram
  actor U as Utilisateur
  participant E as SpotEditorNotifier
  participant R as SpotRepository
  participant Q as sync_queue (sqflite)
  participant S as SyncService
  participant W as Worker
  participant C as Cloudinary
  participant FS as Firestore

  U->>E: Valide le formulaire
  E->>R: createSpot(draft)
  R->>Q: insère CreateSpotOperation (+ chemins des images locales)
  R-->>E: succès local (spot « en attente »)
  Note over S: immédiatement si en ligne,<br/>sinon au retour du réseau
  S->>Q: lit l'opération la plus ancienne
  loop chaque image non envoyée
    S->>W: POST /v1/media/sign {spotId, imageId} + ID token
    W-->>S: signature, timestamp, api_key, dossier imposé
    S->>C: upload multipart signé
    C-->>S: secure_url
  end
  S->>FS: set(spots/{id}) — compteurs à 0, createdAt = serverTimestamp
  S->>Q: supprime l'opération
```

## Noter / mettre en favori (compteurs sans serveur)

```mermaid
sequenceDiagram
  participant S as SyncService
  participant FS as Firestore (règles)

  S->>FS: transaction : lit ratings/{uid}
  Note over S: delta = nouvelle note − ancienne (0 si absente)
  S->>FS: set ratings/{uid} {value}<br/>+ update spot {ratingSum: increment(delta), ratingCount: increment(0 ou 1)}
  FS->>FS: règles : get() avant / getAfter() après<br/>→ sommes et compteurs cohérents, sinon refus
```

Même mécanique pour les favoris (`favoriteCount ± 1` lié à l'existence de `users/{uid}/favorites/{spotId}`). Les `increment` sont appliqués côté serveur : deux utilisateurs qui notent en même temps ne s'écrasent pas.

## Décisions liées

- [ADR-0009](../adr/0009-file-de-synchro-sqflite.md) — File de synchronisation `sqflite` pour toutes les écritures
- [ADR-0010](../adr/0010-identifiants-generes-cote-client.md) — Identifiants générés côté client
- [ADR-0011](../adr/0011-compteurs-valides-par-les-regles.md) — Compteurs mis à jour par le client, validés par les règles
