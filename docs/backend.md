# Services backend — SpotShare

**Source de vérité du modèle de données et des API.** Toute modification de collection, champ, règle ou route met à jour ce document **dans la même PR**. Architecture générale : [`architecture/`](architecture/) ; justification des choix : [`adr/`](adr/) (notamment [ADR-0002](adr/0002-cloudflare-worker-au-lieu-de-cloud-functions.md) : pourquoi pas de Cloud Functions).

| | |
|---|---|
| Version | 1.1 — 03/12/2026 |
| Contrainte | **Coût nul** : uniquement des offres gratuites sans carte bancaire |
| Région Firestore | `eur3` (Europe multi-région) ou `europe-west1` — fixée à la création, non modifiable |

---

## 1. Services utilisés

| Service | Offre | Usage |
|---|---|---|
| Firebase Authentication | Spark (gratuit) | Comptes email/mot de passe et Google ; custom claim `admin` |
| Cloud Firestore | Spark (gratuit) | Profils, spots, notes, commentaires, favoris |
| Firebase Hosting | Spark (gratuit) | Fichiers de vérification des liens profonds + page de repli `/spots/<id>` |
| Cloudflare Workers | Free | API serverless `spotshare-api` : géocodage, signature et suppression des images |
| Cloudinary | Free | Stockage et CDN des photos et avatars, redimensionnement par URL |
| Geoapify | Free | Géocodage (autocomplétion d'adresse, géocodage inverse), appelé **uniquement** par le Worker |
| OpenStreetMap | gratuit | Tuiles de carte (sans clé) |

Services Firebase **non utilisés** car réservés au plan Blaze : Cloud Functions, Cloud Storage, Secret Manager.

### 1.1 Quotas gratuits

À revérifier lors de la création des comptes (les offres évoluent). Dépassement = requêtes refusées, **jamais de facturation** (aucun moyen de paiement enregistré).

| Service | Quota gratuit | Consommation attendue (dev + démo) |
|---|---|---|
| Firestore | 1 Gio stocké ; 50 000 lectures, 20 000 écritures, 20 000 suppressions / jour ; 10 Gio sortants / mois | quelques milliers de lectures / jour |
| Auth | Email et Google gratuits | < 20 comptes |
| Hosting | 10 Go stockés ; 360 Mo transférés / jour | quelques Ko |
| Workers | 100 000 requêtes / jour ; 10 ms CPU / requête | < 1 000 / jour |
| Cloudinary | 25 crédits / mois (1 crédit = 1 Go stocké, 1 Go de bande passante ou 1 000 transformations) | < 2 crédits |
| Geoapify | 3 000 crédits / jour | < 300 |

Règles d'économie : toujours paginer (`limit`), jamais d'écoute sur une collection entière, debounce de la recherche d'adresse, images servies à la taille d'affichage.

## 2. Organisation dans le dépôt

```
firebase.json              # Firestore, Hosting, émulateurs
.firebaserc                # alias de projet (l'id de projet n'est pas un secret)
firestore.rules
firestore.indexes.json
hosting/
  public/
    index.html
    spot.html              # page de repli « Ouvrir dans SpotShare »
    .well-known/assetlinks.json
    .well-known/apple-app-site-association
backend/
  worker/                  # Cloudflare Worker spotshare-api (TypeScript)
    wrangler.toml
    package.json  tsconfig.json
    .dev.vars.example      # modèle des secrets locaux (.dev.vars est ignoré)
    src/
      index.ts             # routeur
      auth.ts              # vérification de l'ID token Firebase
      geocoding.ts         # routes /v1/geocode, /v1/reverse-geocode
      media.ts             # routes /v1/media/*
      http.ts              # réponses JSON, erreurs, validation
      env.ts               # type des bindings (vars + secrets)
    test/                  # Vitest + @cloudflare/vitest-plugin
  rules-tests/             # tests des règles Firestore (@firebase/rules-unit-testing)
  scripts/
    set-admin.ts           # pose le custom claim admin (exécuté en local)
```

## 3. Firebase Authentication

| Élément | Détail |
|---|---|
| Fournisseurs | Email/mot de passe ; Google (`google_sign_in`). Sign in with Apple : optionnel (exigé seulement pour une publication App Store) |
| Mot de passe | ≥ 8 caractères (validé côté client + politique de mot de passe Firebase) |
| Session | Persistée par le SDK sur mobile ; ID token (JWT, 1 h) rafraîchi automatiquement |
| Création de profil | Par l'app au premier login (use case `EnsureUserProfile`, transaction « créer si absent ») ; contenu imposé par les règles (§5) |
| Rôles | `user` par défaut ; `admin` = custom claim `{ admin: true }` posé par `backend/scripts/set-admin.ts` (Admin SDK, gratuit). Effectif après rafraîchissement du jeton (`getIdToken(true)` ou reconnexion) |
| Usage par le Worker | Chaque requête envoie `Authorization: Bearer <ID token>` ; le Worker vérifie la signature (§7.2) |

Codes d'erreur à traduire côté client (`AuthFailure(code)`) : `invalid-email`, `user-disabled`, `invalid-credential`, `email-already-in-use`, `weak-password`, `too-many-requests`, `network-request-failed`, `requires-recent-login`.

### 3.1 Suppression de compte (orchestrée par l'app)

Sans trigger serveur, l'app enchaîne les étapes (chacune autorisée par les règles) :

1. Ré-authentification si nécessaire (`requires-recent-login`).
2. Pour chaque favori : transaction « supprimer le favori + `favoriteCount − 1` » (spot absent → simple suppression).
3. Pour chaque note (`collectionGroup('ratings').where('userId', '==', uid)`) : transaction « supprimer + décrémenter les compteurs ».
4. Ses commentaires (`collectionGroup('comments').where('authorId', '==', uid)`) : suppression.
5. Ses spots : suppression (+ images via le Worker).
6. `DELETE /v1/media/me` (avatar et dossier Cloudinary restant).
7. Suppression de `users/{uid}`, puis `FirebaseAuth.instance.currentUser!.delete()`.

## 4. Cloud Firestore — modèle de données

### 4.1 Conventions

- Noms de collections au pluriel, champs en `camelCase`.
- Identifiants de spots et commentaires **générés côté client** (`collection.doc().id`) → rejeux idempotents depuis la file offline.
- Dates : `Timestamp`, écrites avec `FieldValue.serverTimestamp()` ; les règles imposent `== request.time`.
- Énumérations stockées en `string` (nom de la valeur Dart : `SpotCategory.streetArt` → `"streetArt"`).
- **Compteurs** (marqués 🔢) : modifiés par le client uniquement via `FieldValue.increment`, dans la **même transaction** que le document qu'ils comptent ; les règles vérifient la cohérence (§5).
- **Aucune dénormalisation** : pas de copie du nom de l'auteur ni du titre d'un spot ailleurs (rien ne pourrait la maintenir à jour sans trigger serveur).

### 4.2 Arborescence

```
users/{uid}
  favorites/{spotId}
spots/{spotId}
  ratings/{uid}
  comments/{commentId}
```

```mermaid
erDiagram
  USERS ||--o{ FAVORITES : "users/{uid}/favorites"
  USERS ||--o{ SPOTS : "authorId"
  SPOTS ||--o{ RATINGS : "spots/{id}/ratings"
  SPOTS ||--o{ COMMENTS : "spots/{id}/comments"
  USERS ||--o{ COMMENTS : "authorId"
  USERS ||--o{ RATINGS : "userId (= id du doc)"
  FAVORITES }o--|| SPOTS : "spotId (= id du doc)"
```

### 4.3 `users/{uid}`

Profil public. Id = `uid` Firebase Auth. Créé par l'utilisateur lui-même au premier login.

| Champ | Type | Oblig. | Contraintes |
|---|---|---|---|
| `displayName` | string | oui | 2–40 caractères |
| `avatarUrl` | string \| null | oui | URL Cloudinary `…/spotshare/users/{uid}/avatar` ou `null` |
| `bio` | string | oui | 0–300 caractères |
| `preferences` | map | oui | exactement les 3 clés ci-dessous |
| `preferences.localeCode` | string \| null | oui | `"fr"`, `"en"` ou `null` (= langue système) |
| `preferences.themeMode` | string | oui | `"system"`, `"light"`, `"dark"` |
| `preferences.favoriteCategories` | array<string> | oui | valeurs de `SpotCategory`, ≤ 5 |
| `createdAt` | timestamp | oui | `== request.time` à la création, puis figé |
| `updatedAt` | timestamp | oui | `== request.time` |

Le rôle n'est **pas** stocké ici (custom claim). L'email n'est pas copié (donnée privée, disponible via Auth pour le propriétaire). Le nombre de spots de l'utilisateur est obtenu par `count()` (§4.8).

```json
{
  "displayName": "Camille",
  "avatarUrl": null,
  "bio": "Chasseuse de cafés de spécialité",
  "preferences": { "localeCode": "fr", "themeMode": "system", "favoriteCategories": ["cafe", "park"] },
  "createdAt": "<Timestamp>",
  "updatedAt": "<Timestamp>"
}
```

### 4.4 `users/{uid}/favorites/{spotId}`

Spots mis en favori. Id = id du spot (un favori par spot et par utilisateur, garanti par le chemin). Lisible uniquement par son propriétaire.

| Champ | Type | Oblig. | Contraintes |
|---|---|---|---|
| `spotId` | string | oui | `== id du document` |
| `createdAt` | timestamp | oui | `== request.time` |

Ajout / retrait : transaction avec `spots/{spotId}.favoriteCount ± 1` (§6.2). Pas de mise à jour.

### 4.5 `spots/{spotId}`

| Champ | Type | Oblig. | Contraintes | Modifiable par |
|---|---|---|---|---|
| `authorId` | string | oui | `== request.auth.uid` | — (figé) |
| `title` | string | oui | 3–80 caractères | auteur |
| `description` | string | oui | 0–2000 caractères | auteur |
| `category` | string | oui | `cafe` \| `viewpoint` \| `streetArt` \| `restaurant` \| `park` | auteur |
| `tags` | array<string> | oui | ≤ 10 éléments, chacun 1–24 caractères, minuscules (vérifié côté client) | auteur |
| `geo` | map | oui | exactement `{ geohash, geopoint }` — format de `geoflutterfire_plus` | auteur |
| `geo.geopoint` | geopoint | oui | | auteur |
| `geo.geohash` | string | oui | 9 caractères | auteur |
| `address` | string | oui | 3–200 caractères | auteur |
| `imageUrls` | array<string> | oui | 1–10 URLs `https://res.cloudinary.com/…` ; `[0]` = couverture | auteur |
| `ratingSum` 🔢 | number (int) | oui | 0 à la création ; somme des `value` des notes | tout utilisateur, via sa note |
| `ratingCount` 🔢 | number (int) | oui | 0 à la création ; nombre de notes | tout utilisateur, via sa note |
| `favoriteCount` 🔢 | number (int) | oui | 0 à la création ; nombre de favoris | tout utilisateur, via son favori |
| `createdAt` | timestamp | oui | `== request.time` | — (figé) |
| `updatedAt` | timestamp | oui | `== request.time` lors d'une modification par l'auteur | auteur |

Note moyenne = `ratingSum / ratingCount` (0 si aucune note), calculée par le domaine. Le nom et l'avatar de l'auteur sont lus dans `users/{authorId}`.

```json
{
  "authorId": "u_8f2…",
  "title": "Café des Arts",
  "description": "Torréfaction maison, terrasse au calme.",
  "category": "cafe",
  "tags": ["specialty", "terrasse"],
  "geo": { "geohash": "u09tvw0f6", "geopoint": "<GeoPoint 48.8566, 2.3522>" },
  "address": "12 rue de Rivoli, 75004 Paris",
  "imageUrls": ["https://res.cloudinary.com/<cloud>/image/upload/v1733/spotshare/users/u_8f2/spots/s_91a/img_1.jpg"],
  "ratingSum": 54,
  "ratingCount": 12,
  "favoriteCount": 30,
  "createdAt": "<Timestamp>",
  "updatedAt": "<Timestamp>"
}
```

### 4.6 `spots/{spotId}/ratings/{uid}`

Note d'un utilisateur. Id = `uid` → une note par utilisateur et par spot. On ne peut pas noter son propre spot.

| Champ | Type | Oblig. | Contraintes |
|---|---|---|---|
| `userId` | string | oui | `== id du document == request.auth.uid` |
| `value` | number (int) | oui | 1–5 |
| `updatedAt` | timestamp | oui | `== request.time` |

Créer / modifier / retirer sa note : transaction avec `ratingSum` / `ratingCount` (§6.1).

### 4.7 `spots/{spotId}/comments/{commentId}`

| Champ | Type | Oblig. | Contraintes |
|---|---|---|---|
| `authorId` | string | oui | `== request.auth.uid` |
| `text` | string | oui | 1–500 caractères |
| `createdAt` | timestamp | oui | `== request.time` |

Non modifiable. Suppression : auteur du commentaire, auteur du spot (modération de son spot) ou admin. Le nombre de commentaires n'est pas stocké : `count()`.

### 4.8 Requêtes utilisées par l'app

| Écran | Requête | Index |
|---|---|---|
| Feed | `spots` orderBy `createdAt` desc, limit 10, `startAfter(createdAt du dernier spot)` (le domaine ne transporte pas de `DocumentSnapshot`) | auto |
| Feed filtré | `spots` where `category ==` orderBy `createdAt` desc, limit 10 | composite #1 |
| Carte (proximité) | `geoflutterfire_plus` : plages sur `geo.geohash` + filtre de distance client | auto |
| Fiche lieu | `spots/{id}` (snapshots) | — |
| Auteur | `users/{authorId}` (snapshots, mis en cache) | — |
| Avis | `spots/{id}/comments` orderBy `createdAt` desc, limit 20 | auto |
| Nombre d'avis | `spots/{id}/comments` `.count()` | auto |
| Ma note | `spots/{id}/ratings/{uid}` (get) | — |
| Est-ce un favori | `users/{uid}/favorites/{spotId}` (get) | — |
| Dashboard — mes spots | `spots` where `authorId == uid` orderBy `createdAt` desc | composite #2 |
| Dashboard — nombre de spots | `spots` where `authorId == uid` `.count()` | auto |
| Dashboard — favoris | `users/{uid}/favorites` orderBy `createdAt` desc, puis `spots` where `FieldPath.documentId` `whereIn` (lots de 30) | auto |
| Suppression de compte | collection group `ratings` where `userId ==` ; `comments` where `authorId ==` | exemptions ci-dessous |

### 4.9 `firestore.indexes.json`

```json
{
  "indexes": [
    {
      "collectionGroup": "spots",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "category", "order": "ASCENDING" },
        { "fieldPath": "createdAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "spots",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "authorId", "order": "ASCENDING" },
        { "fieldPath": "createdAt", "order": "DESCENDING" }
      ]
    }
  ],
  "fieldOverrides": [
    {
      "collectionGroup": "ratings",
      "fieldPath": "userId",
      "indexes": [
        { "order": "ASCENDING", "queryScope": "COLLECTION" },
        { "order": "ASCENDING", "queryScope": "COLLECTION_GROUP" }
      ]
    },
    {
      "collectionGroup": "comments",
      "fieldPath": "authorId",
      "indexes": [
        { "order": "ASCENDING", "queryScope": "COLLECTION" },
        { "order": "ASCENDING", "queryScope": "COLLECTION_GROUP" }
      ]
    }
  ]
}
```

## 5. Règles de sécurité Firestore (`firestore.rules`)

Principes : refus par défaut ; lecture réservée aux utilisateurs connectés ; chaque écriture vérifie l'identité, la liste **exacte** des champs, les types et les bornes ; un compteur ne peut bouger que si le document compté (note ou favori **de l'appelant**) change dans la même écriture — vérifié avec `get()` (état avant) et `getAfter()` (état après).

> **État actuel** : `firestore.rules` v1 refuse tout. Le contenu ci-dessous est la cible : chaque tâche y ajoute les règles de sa collection **avec leurs tests** (`users` : AU3, `spots` : ED7, `favorites` : SO1, `comments` : SO2, `ratings` : SO3, admin : SO6).

```
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {

    // ---------- Helpers génériques ----------
    function isSignedIn() { return request.auth != null; }
    function isSelf(uid) { return isSignedIn() && request.auth.uid == uid; }
    function isAdmin() { return isSignedIn() && request.auth.token.admin == true; }
    function incoming() { return request.resource.data; }
    function existing() { return resource.data; }
    function onlyChanged(fields) {
      return incoming().diff(existing()).affectedKeys().hasOnly(fields);
    }
    function hasExactly(fields) {
      return incoming().keys().hasAll(fields) && incoming().keys().hasOnly(fields);
    }
    function isString(v, min, max) { return v is string && v.size() >= min && v.size() <= max; }
    function isNullableString(v) { return v == null || v is string; }
    function categories() { return ['cafe', 'viewpoint', 'streetArt', 'restaurant', 'park']; }

    // ---------- Chemins ----------
    function spotPath(spotId) {
      return /databases/$(database)/documents/spots/$(spotId);
    }
    function myRatingPath(spotId) {
      return /databases/$(database)/documents/spots/$(spotId)/ratings/$(request.auth.uid);
    }
    function myFavoritePath(spotId) {
      return /databases/$(database)/documents/users/$(request.auth.uid)/favorites/$(spotId);
    }
    function spotBefore(spotId) { return get(spotPath(spotId)).data; }
    function spotAfter(spotId) { return getAfter(spotPath(spotId)).data; }

    // ---------- users ----------
    function isValidProfile(d) {
      return isString(d.displayName, 2, 40)
        && isString(d.bio, 0, 300)
        && isNullableString(d.avatarUrl)
        && d.preferences is map
        && d.preferences.keys().hasAll(['localeCode', 'themeMode', 'favoriteCategories'])
        && d.preferences.keys().hasOnly(['localeCode', 'themeMode', 'favoriteCategories'])
        && d.preferences.localeCode in [null, 'fr', 'en']
        && d.preferences.themeMode in ['system', 'light', 'dark']
        && d.preferences.favoriteCategories is list
        && d.preferences.favoriteCategories.size() <= 5;
    }

    match /users/{uid} {
      allow read: if isSignedIn();
      allow create: if isSelf(uid)
        && hasExactly(['displayName', 'avatarUrl', 'bio', 'preferences', 'createdAt', 'updatedAt'])
        && isValidProfile(incoming())
        && incoming().createdAt == request.time
        && incoming().updatedAt == request.time;
      allow update: if isSelf(uid)
        && onlyChanged(['displayName', 'avatarUrl', 'bio', 'preferences', 'updatedAt'])
        && isValidProfile(incoming())
        && incoming().updatedAt == request.time;
      allow delete: if isSelf(uid);

      match /favorites/{spotId} {
        allow read: if isSelf(uid);
        allow create: if isSelf(uid)
          && hasExactly(['spotId', 'createdAt'])
          && incoming().spotId == spotId
          && incoming().createdAt == request.time
          && spotAfter(spotId).favoriteCount == spotBefore(spotId).favoriteCount + 1;
        allow update: if false;
        allow delete: if isSelf(uid) && (
          !exists(spotPath(spotId))
          || spotAfter(spotId).favoriteCount == spotBefore(spotId).favoriteCount - 1);
      }
    }

    // ---------- spots ----------
    function spotContentFields() {
      return ['title', 'description', 'category', 'tags', 'geo', 'address', 'imageUrls'];
    }
    function isValidSpotContent(d) {
      return isString(d.title, 3, 80)
        && isString(d.description, 0, 2000)
        && d.category in categories()
        && d.tags is list && d.tags.size() <= 10
        && d.geo is map
        && d.geo.keys().hasAll(['geohash', 'geopoint'])
        && d.geo.keys().hasOnly(['geohash', 'geopoint'])
        && d.geo.geopoint is latlng
        && isString(d.geo.geohash, 9, 9)
        && isString(d.address, 3, 200)
        && d.imageUrls is list && d.imageUrls.size() >= 1 && d.imageUrls.size() <= 10
        && d.imageUrls[0].matches('https://res[.]cloudinary[.]com/.+');
    }
    function isAuthorContentUpdate() {
      return existing().authorId == request.auth.uid
        && onlyChanged(spotContentFields().concat(['updatedAt']))
        && isValidSpotContent(incoming())
        && incoming().updatedAt == request.time;
    }
    // La somme et le nombre de notes suivent exactement la note de l'appelant.
    function myRatingBefore(spotId) {
      return exists(myRatingPath(spotId)) ? get(myRatingPath(spotId)).data.value : 0;
    }
    function myRatingAfter(spotId) {
      return existsAfter(myRatingPath(spotId)) ? getAfter(myRatingPath(spotId)).data.value : 0;
    }
    function isRatingCounterUpdate(spotId) {
      return onlyChanged(['ratingSum', 'ratingCount'])
        && incoming().ratingSum == existing().ratingSum
             + myRatingAfter(spotId) - myRatingBefore(spotId)
        && incoming().ratingCount == existing().ratingCount
             + (existsAfter(myRatingPath(spotId)) ? 1 : 0)
             - (exists(myRatingPath(spotId)) ? 1 : 0);
    }
    // Le nombre de favoris suit exactement le favori de l'appelant.
    function isFavoriteCounterUpdate(spotId) {
      return onlyChanged(['favoriteCount'])
        && incoming().favoriteCount == existing().favoriteCount
             + (existsAfter(myFavoritePath(spotId)) ? 1 : 0)
             - (exists(myFavoritePath(spotId)) ? 1 : 0);
    }

    match /spots/{spotId} {
      allow read: if isSignedIn();

      allow create: if isSignedIn()
        && hasExactly(spotContentFields().concat([
             'authorId', 'ratingSum', 'ratingCount', 'favoriteCount', 'createdAt', 'updatedAt']))
        && incoming().authorId == request.auth.uid
        && isValidSpotContent(incoming())
        && incoming().ratingSum == 0
        && incoming().ratingCount == 0
        && incoming().favoriteCount == 0
        && incoming().createdAt == request.time
        && incoming().updatedAt == request.time;

      allow update: if isSignedIn() && (
        isAuthorContentUpdate()
        || isRatingCounterUpdate(spotId)
        || isFavoriteCounterUpdate(spotId));

      allow delete: if isSignedIn() && (existing().authorId == request.auth.uid || isAdmin());

      // ---------- ratings ----------
      function isRatingValue(v) { return v is int && v >= 1 && v <= 5; }

      match /ratings/{uid} {
        allow read: if isSignedIn();
        allow create: if isSelf(uid)
          && hasExactly(['userId', 'value', 'updatedAt'])
          && incoming().userId == uid
          && isRatingValue(incoming().value)
          && incoming().updatedAt == request.time
          && spotBefore(spotId).authorId != uid
          && spotAfter(spotId).ratingCount == spotBefore(spotId).ratingCount + 1
          && spotAfter(spotId).ratingSum == spotBefore(spotId).ratingSum + incoming().value;
        allow update: if isSelf(uid)
          && onlyChanged(['value', 'updatedAt'])
          && isRatingValue(incoming().value)
          && incoming().updatedAt == request.time
          && spotAfter(spotId).ratingCount == spotBefore(spotId).ratingCount
          && spotAfter(spotId).ratingSum
               == spotBefore(spotId).ratingSum + incoming().value - existing().value;
        allow delete: if isSelf(uid) && (
          !exists(spotPath(spotId))
          || (spotAfter(spotId).ratingCount == spotBefore(spotId).ratingCount - 1
              && spotAfter(spotId).ratingSum == spotBefore(spotId).ratingSum - existing().value));
      }

      // ---------- comments ----------
      match /comments/{commentId} {
        allow read: if isSignedIn();
        allow create: if isSignedIn()
          && hasExactly(['authorId', 'text', 'createdAt'])
          && incoming().authorId == request.auth.uid
          && isString(incoming().text, 1, 500)
          && incoming().createdAt == request.time
          && exists(spotPath(spotId));
        allow update: if false;
        allow delete: if isSignedIn() && (
          existing().authorId == request.auth.uid
          || (exists(spotPath(spotId)) && spotBefore(spotId).authorId == request.auth.uid)
          || isAdmin());
      }
    }

    // ---------- Requêtes collection group (suppression de compte) ----------
    match /{path=**}/ratings/{ratingId} {
      allow read: if isSignedIn();
    }
    match /{path=**}/comments/{commentId} {
      allow read: if isSignedIn();
    }
  }
}
```

Limites connues (contrôlées côté client, pas dans les règles) : format de chaque tag et de chaque URL après la première (les règles ne bouclent pas sur une liste), cohérence `geohash` ↔ `geopoint`. Les règles limitent le nombre d'appels `get`/`exists` par requête : faire **une transaction par note ou favori**, pas de lot groupé.

### 5.1 Tests des règles (obligatoires)

`backend/rules-tests/firestore.rules.test.ts` avec `@firebase/rules-unit-testing` sur l'émulateur. Pour chaque collection, un test « autorisé » et un test « refusé » par condition. Minimum :

- un utilisateur non connecté ne lit rien ;
- un utilisateur ne crée pas le profil d'un autre ; profil avec un champ en trop refusé ;
- création de spot refusée si `authorId` ≠ uid, si un compteur ≠ 0, si un champ en trop, si un titre de 2 caractères ;
- `ratingSum + 5` sans document de note → refusé ; note + compteurs cohérents → autorisé ; note 4 avec `ratingSum + 5` → refusé ;
- modifier sa note de 3 à 5 → `ratingSum + 2`, `ratingCount` inchangé → autorisé ;
- noter son propre spot → refusé ; note 6 → refusé ;
- favori sans `favoriteCount + 1` → refusé ; `favoriteCount + 1` sans favori → refusé ;
- suppression d'un commentaire par l'auteur du spot → autorisée, par un tiers → refusée ;
- les favoris d'un utilisateur sont illisibles pour les autres.

## 6. Écritures transactionnelles côté app

### 6.1 Noter un spot

```dart
Future<void> setRating({required String spotId, required String uid, required int value}) {
  final spotRef = _firestore.collection('spots').doc(spotId);
  final ratingRef = spotRef.collection('ratings').doc(uid);

  return _firestore.runTransaction((tx) async {
    final current = await tx.get(ratingRef);
    final previous = current.exists ? current.get('value') as int : 0;

    tx.set(ratingRef, {
      'userId': uid,
      'value': value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    tx.update(spotRef, {
      'ratingSum': FieldValue.increment(value - previous),
      'ratingCount': FieldValue.increment(current.exists ? 0 : 1),
    });
  });
}
```

### 6.2 Ajouter / retirer un favori

```dart
Future<void> setFavorite({required String spotId, required String uid, required bool value}) {
  final spotRef = _firestore.collection('spots').doc(spotId);
  final favoriteRef = _firestore.collection('users').doc(uid).collection('favorites').doc(spotId);

  return _firestore.runTransaction((tx) async {
    final current = await tx.get(favoriteRef);
    if (current.exists == value) return; // déjà dans l'état voulu : rejeu idempotent

    if (value) {
      tx.set(favoriteRef, {'spotId': spotId, 'createdAt': FieldValue.serverTimestamp()});
    } else {
      tx.delete(favoriteRef);
    }
    tx.update(spotRef, {'favoriteCount': FieldValue.increment(value ? 1 : -1)});
  });
}
```

`FieldValue.increment` est appliqué côté serveur et les règles voient la valeur résultante : deux utilisateurs simultanés ne s'écrasent pas. Les exceptions (`FirebaseException`) sont converties en `Failure` dans le repository.

## 7. API serverless — Cloudflare Worker `spotshare-api`

Remplace les Cloud Functions (cf. [ADR-0002](adr/0002-cloudflare-worker-au-lieu-de-cloud-functions.md)). TypeScript, déployé sur `https://spotshare-api.<sous-domaine>.workers.dev`.

### 7.1 Configuration

`backend/worker/wrangler.toml` :

```toml
name = "spotshare-api"
main = "src/index.ts"
compatibility_date = "2026-11-01"

[vars]
FIREBASE_PROJECT_ID = "<project-id>"
CLOUDINARY_CLOUD_NAME = "<cloud-name>"
CLOUDINARY_UPLOAD_PRESET = "spotshare_signed"
AUTH_EMULATOR = "false"
```

Secrets (chiffrés chez Cloudflare, jamais dans git) :

```bash
npx wrangler secret put GEOAPIFY_API_KEY
npx wrangler secret put CLOUDINARY_API_KEY
npx wrangler secret put CLOUDINARY_API_SECRET
```

En local : fichier `backend/worker/.dev.vars` (ignoré par git, modèle `.dev.vars.example`).

### 7.2 Authentification des requêtes

Toutes les routes exigent `Authorization: Bearer <Firebase ID token>`.

```ts
// backend/worker/src/auth.ts
import { createRemoteJWKSet, jwtVerify } from 'jose';

const googleKeys = createRemoteJWKSet(
  new URL('https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com'),
);

export async function requireUid(request: Request, env: Env): Promise<string> {
  const header = request.headers.get('Authorization') ?? '';
  if (!header.startsWith('Bearer ')) throw new HttpError('unauthenticated');
  const token = header.slice('Bearer '.length);

  const { payload } = await jwtVerify(token, googleKeys, {
    issuer: `https://securetoken.google.com/${env.FIREBASE_PROJECT_ID}`,
    audience: env.FIREBASE_PROJECT_ID,
  });
  if (typeof payload.sub !== 'string' || payload.sub.length === 0) {
    throw new HttpError('unauthenticated');
  }
  return payload.sub; // uid Firebase
}
```

> ⚠️ Les jetons de l'émulateur Auth ne sont pas signés. `AUTH_EMULATOR = "true"` (qui désactive la vérification de signature) n'est autorisé **que** dans `.dev.vars` pour `wrangler dev`, jamais dans `wrangler.toml` déployé.

### 7.3 Format des erreurs

Réponse JSON `{ "error": { "code": "<code>", "message": "<texte>" } }`.

| HTTP | `code` | Cas | `Failure` côté app |
|---|---|---|---|
| 400 | `invalid-argument` | entrée invalide | `ValidationFailure` |
| 401 | `unauthenticated` | jeton absent / invalide / expiré | `PermissionFailure` (+ rafraîchir le jeton et réessayer une fois) |
| 403 | `permission-denied` | ressource d'un autre utilisateur | `PermissionFailure` |
| 404 | `not-found` | route inconnue | `UnknownFailure` |
| 429 | `resource-exhausted` | quota fournisseur atteint | `NetworkFailure` |
| 500 | `internal` | erreur imprévue du Worker (détail seulement dans les logs) | `UnknownFailure` |
| 502 | `unavailable` | Geoapify / Cloudinary en erreur, clés Google injoignables | `NetworkFailure` |

### 7.4 Routes

#### `POST /v1/geocode` — adresse → coordonnées (autocomplétion)

| | |
|---|---|
| Corps | `{ "query": string (3–200), "locale": "fr" \| "en" }` |
| Réponse 200 | `{ "results": [ { "label": string, "latitude": number, "longitude": number } ] }` (≤ 5, liste vide si aucun résultat) |
| Fournisseur | `GET https://api.geoapify.com/v1/geocode/autocomplete?text=…&lang=…&limit=5&format=json&apiKey=<secret>` |

#### `POST /v1/reverse-geocode` — coordonnées → adresse

| | |
|---|---|
| Corps | `{ "latitude": number (−90..90), "longitude": number (−180..180), "locale": "fr" \| "en" }` |
| Réponse 200 | `{ "label": string \| null }` |
| Fournisseur | `GET https://api.geoapify.com/v1/geocode/reverse?lat=…&lon=…&lang=…&format=json&apiKey=<secret>` |

#### `POST /v1/media/sign` — autorisation d'upload Cloudinary

| | |
|---|---|
| Corps | `{ "kind": "spot", "spotId": id, "imageId": id }` ou `{ "kind": "avatar" }` — `id` : `^[A-Za-z0-9_-]{1,40}$` |
| Réponse 200 | `{ "uploadUrl", "apiKey", "timestamp", "signature", "folder", "publicId", "overwrite": true, "uploadPreset" }` |
| Dossier imposé | `spot` → `spotshare/users/{uid}/spots/{spotId}`, `publicId = imageId` ; `avatar` → `spotshare/users/{uid}`, `publicId = "avatar"` |

Le dossier est calculé à partir de l'**uid vérifié** : un utilisateur ne peut pas écrire dans le dossier d'un autre. Signature Cloudinary = SHA-1 hexadécimal de la chaîne des paramètres signés triés par ordre alphabétique, suivie du secret :

```ts
// backend/worker/src/media.ts (extrait)
const timestamp = Math.floor(Date.now() / 1000);
const params: Record<string, string> = {
  folder,
  overwrite: 'true',
  public_id: publicId,
  timestamp: String(timestamp),
  upload_preset: env.CLOUDINARY_UPLOAD_PRESET,
};
const toSign = Object.keys(params).sort().map((k) => `${k}=${params[k]}`).join('&');
const signature = await sha1Hex(toSign + env.CLOUDINARY_API_SECRET);
```

Le preset `spotshare_signed` (mode *signed*, configuré dans la console Cloudinary) limite les formats à `jpg` / `png` et applique une transformation entrante `c_limit,w_2048` (taille maximale stockée).

Upload côté app : `POST uploadUrl` en `multipart/form-data` avec `file` + tous les champs renvoyés (`api_key`, `timestamp`, `signature`, `folder`, `public_id`, `overwrite`, `upload_preset`). La réponse Cloudinary contient `secure_url`, stockée dans `imageUrls` ou `avatarUrl`.

#### `DELETE /v1/media/spots/{spotId}` — images d'un spot

Supprime toutes les ressources sous `spotshare/users/{uid}/spots/{spotId}/` (API Admin Cloudinary, suppression par préfixe, authentification Basic `api_key:api_secret`). Réponse `204`. Appelée par l'app après suppression du spot.

#### `DELETE /v1/media/me` — toutes les images de l'utilisateur

Supprime le préfixe `spotshare/users/{uid}/` (avatar compris). Réponse `204`. Utilisée lors de la suppression du compte.

### 7.5 Appel depuis Flutter

```dart
// lib/core/api/api_client.dart (extrait)
Future<Map<String, Object?>> post(String path, Map<String, Object?> body) async {
  final token = await _auth.currentUser?.getIdToken();
  if (token == null) throw const PermissionFailure();

  final response = await _http
      .post(
        Uri.parse('${Env.apiBaseUrl}$path'),
        headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      )
      .timeout(const Duration(seconds: 10));

  return switch (response.statusCode) {
    200 => jsonDecode(response.body) as Map<String, Object?>,
    400 => throw const ValidationFailure('api'),
    401 || 403 => throw const PermissionFailure(),
    429 || 502 || 503 => throw const NetworkFailure(),
    _ => throw UnknownFailure('http-${response.statusCode}'),
  };
}
```

Erreur lors de l'obtention du jeton : `network-request-failed` → `NetworkFailure`, autre `FirebaseAuthException` → `PermissionFailure`. Réponse 200 qui n'est pas un objet JSON → `UnknownFailure`.

### 7.6 Tests

Vitest + `@cloudflare/vitest-plugin` (ex-`vitest-pool-workers`, renommé) dans le runtime Workers (`backend/worker/test/`, `npm test`). Les jetons de test sont signés par une paire de clés générée dans `test/tokens.ts` : aucun appel aux clés de Google.
- requête sans jeton / jeton expiré / mauvais `aud` / mauvais émetteur / clé inconnue → 401 ;
- `query` de 2 caractères → 400 ;
- `/v1/media/sign` : le `folder` contient toujours l'uid du jeton, quel que soit le corps envoyé ;
- signature calculée = signature attendue pour des paramètres fixés ;
- Geoapify mocké (`fetchMock`) : réponse mappée au format de l'API, erreur fournisseur → 502.

## 8. Hosting (liens profonds)

- Domaine : `https://<project-id>.web.app` (gratuit).
- `/spots/**` → réécrit vers `spot.html` (page « Ouvrir dans SpotShare ») quand l'app n'est pas installée.
- `/.well-known/assetlinks.json` : package Android + empreintes SHA-256 des certificats de signature (debug **et** release).
- `/.well-known/apple-app-site-association` : `appID` (`<TeamID>.<bundleId>`) et chemin `/spots/*` ; servi avec `Content-Type: application/json`.

Extrait de `firebase.json` (`hosting` et son émulateur sont ajoutés par SO5, avec le dossier `hosting/public`) :

```json
{
  "firestore": { "rules": "firestore.rules", "indexes": "firestore.indexes.json" },
  "hosting": {
    "public": "hosting/public",
    "rewrites": [{ "source": "/spots/**", "destination": "/spot.html" }],
    "headers": [{
      "source": "/.well-known/apple-app-site-association",
      "headers": [{ "key": "Content-Type", "value": "application/json" }]
    }]
  },
  "emulators": {
    "auth": { "host": "0.0.0.0", "port": 9099 },
    "firestore": { "host": "0.0.0.0", "port": 8080 },
    "hosting": { "port": 5000 },
    "ui": { "enabled": true, "port": 4000 }
  }
}
```

## 9. Configuration et secrets

| Élément | Où | Versionné |
|---|---|---|
| `firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist` | générés par `flutterfire configure` | **non** (`.gitignore`) |
| `.env` (config publique de l'app : émulateur, URL du Worker, cloud name, host des liens) | racine | **non** ; `.env.example` oui |
| `GEOAPIFY_API_KEY`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` | secrets Cloudflare (`wrangler secret put`) ; `.dev.vars` en local | **non** ; `.dev.vars.example` oui |
| Compte de service Firebase (script admin) | poste de l'administrateur | **non** |
| `.firebaserc`, `firebase.json`, règles, index, `wrangler.toml` (sans secret), code du Worker | dépôt | oui |

## 10. Développement local et déploiement

```bash
# Émulateurs Firebase (Auth, Firestore, Hosting)
firebase emulators:start --import=./emulator-data --export-on-exit

# Worker en local (http://localhost:8787), AUTH_EMULATOR=true dans .dev.vars
# Node >= 22.12 (exigé par wrangler 4)
cd backend/worker && npm ci && npm run dev

# App
flutter run --dart-define-from-file=.env     # USE_FIREBASE_EMULATOR=true, API_BASE_URL=http://<ip>:8787

# Tests backend
cd backend/rules-tests && npm ci && npm test # firebase emulators:exec --only firestore "vitest run" (firebase-tools + Java 21)
cd backend/worker && npm test

# Déploiement
firebase deploy --only firestore:rules,firestore:indexes,hosting
cd backend/worker && npx wrangler deploy

# Donner le rôle admin
cd backend/scripts && GOOGLE_APPLICATION_CREDENTIALS=/chemin/hors-depot/sa.json npx tsx set-admin.ts <uid>
```

Depuis un émulateur Android, l'hôte de la machine est `10.0.2.2` ; depuis un appareil physique, l'IP locale de la machine (`EMULATOR_HOST`). Auth et Firestore écoutent donc sur toutes les interfaces (`host: 0.0.0.0` dans `firebase.json`) : ils sont joignables par tout le réseau local, à lancer seulement sur un réseau de confiance et avec des données de test. Le Worker local, lui, n'écoute que sur la machine ; pour un appareil physique : `npm run dev -- --ip 0.0.0.0`, avec la même prudence (`AUTH_EMULATOR=true` accepte des jetons non signés, donc n'importe quelle identité). En démo, utiliser les services **déployés** (aucune dépendance au réseau local).

## 11. Faire évoluer le modèle

1. Mettre à jour ce document (champ, type, contraintes, qui écrit).
2. Mettre à jour `firestore.rules` **et** leurs tests.
3. Mettre à jour DTO + mapper côté app (valeur par défaut si le champ manque sur les anciens documents) et leurs tests.
4. Si la base locale stocke la donnée : migration `sqflite` (version + 1).
5. Déployer les règles **avant** de publier l'app qui écrit le nouveau champ.
