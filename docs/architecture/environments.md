# Environnements et configuration

| Environnement | Backend | Lancement |
|---|---|---|
| Développement | Firebase Emulator Suite (Auth, Firestore, Hosting) + `wrangler dev` (Worker local) | `firebase emulators:start`, `npm run dev` dans `backend/worker`, puis `flutter run --dart-define-from-file=.env` |
| Démo / soutenance | Projet Firebase Spark + Worker déployé sur `workers.dev` | `flutter run --release --dart-define-from-file=.env` |

Fichier `.env` (ignoré par git, modèle `.env.example` versionné) — **aucun secret dedans**, uniquement de la configuration publique :

```
USE_FIREBASE_EMULATOR=false
EMULATOR_HOST=10.0.2.2
API_BASE_URL=https://spotshare-api.<sous-domaine>.workers.dev
CLOUDINARY_CLOUD_NAME=<cloud-name>
DEEP_LINK_HOST=<project-id>.web.app
```

Lu dans `core/config/env.dart` via `String.fromEnvironment` / `bool.fromEnvironment`.

