# Couches et dépendances

```mermaid
flowchart TB
  P[presentation<br/>pages, widgets, notifiers] --> D[domain<br/>entités, value objects,<br/>use cases, interfaces repo]
  DA[data<br/>DTO, mappers, data sources,<br/>repositories impl] --> D
  CR[feature_providers.dart<br/>composition root] --> DA
  CR --> D
  P --> CR
```

| Couche | Peut importer | Ne peut **pas** importer |
|---|---|---|
| `domain` | Dart pur, `core/error` | Flutter, `material_ui`, Firebase, `sqflite`, `http`, `data/`, `presentation/` |
| `data` | `domain`, Firebase, `sqflite`, `http`, `core` | `presentation/`, `material_ui` |
| `presentation` | `domain`, `<feature>_providers.dart`, `core`, `material_ui`, Riverpod | `data/`, Firebase |
| `<feature>_providers.dart` | tout ce qui précède | — (seul point de câblage) |

Conventions de code associées :
- Entités immuables (`final class`, constructeur `const`, `copyWith` manuel), aucun type Firebase (`GeoPoint`, `Timestamp`) hors de `data/`.
- Interfaces de repository en `abstract interface class` ; use cases en `final class` avec une méthode `call`.
- DTO ↔ entité par des mappers explicites (extensions `toEntity()` / `toDto()`), testés.
- Providers de repository typés par l'**interface** (`Provider<SpotRepository>`) pour être surchargés en test.

## Arborescence

```
lib/
  main.dart                    # init Firebase, base locale, ProviderScope, runApp
  app.dart                     # MaterialApp.router (thème, locale, router)
  core/
    config/env.dart            # lecture des --dart-define
    error/failure.dart         # sealed Failure
    firebase/                  # firestoreProvider, firebaseAuthProvider, connectFirebaseEmulators, erreurs Firestore → Failure
    api/api_client.dart        # client HTTP du Worker (ajoute l'ID token)
    database/local_database.dart       # ouverture sqflite + migrations
    network/connectivity_provider.dart
    preferences/shared_preferences_provider.dart   # surchargé dans main
    l10n/                      # extension context.l10n, LocaleNotifier
    routing/                   # app_router (go_router + redirections), AppRoutes, AppShell
    theme/                     # AppTheme, Spacing, Breakpoints, ThemeModeNotifier
    widgets/                   # ErrorView, LoadingView, composants partagés
  shared/                      # modèle métier partagé par plusieurs features
    spot/   domain/  data/  spot_providers.dart
    user/   domain/  data/  user_providers.dart
    media/  domain/  data/  media_providers.dart      # upload Cloudinary signé
    sync/   domain/  data/  sync_providers.dart       # SyncOperation, SyncQueue (éditeur + social + offline)
  features/
    auth/          # connexion, inscription, session, profil, dashboard
    feed/          # feed vertical + vue carte
    spot_detail/   # fiche lieu, carrousel, avis
    spot_editor/   # formulaire, photo, annotation, localisation
    social/        # favoris, commentaires, notes, partage
    offline/       # file de synchro, service de synchro, indicateurs
  l10n/
    app_fr.arb
    app_en.arb
```

Règle `shared/` vs `features/` : une entité ou un repository utilisé par **au moins deux features** (`Spot`, `UserProfile`, upload média) vit dans `shared/`. Les use cases et la présentation restent dans la feature qui les utilise.

## Décisions liées

- [ADR-0003](../adr/0003-clean-architecture-par-feature.md) — Clean Architecture découpée par feature
- [ADR-0005](../adr/0005-pas-de-freezed-ni-json-serializable.md) — Pas de `freezed` ni `json_serializable`
