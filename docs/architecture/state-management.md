# Gestion d'état (Riverpod 3)

| Besoin | Type de provider | Exemple |
|---|---|---|
| Dépendance (instance) | `Provider` | `firestoreProvider`, `apiClientProvider`, `spotRepositoryProvider`, `getSpotDetailProvider` |
| Lecture ponctuelle | `FutureProvider(.autoDispose.family)` | `spotDetailProvider(id)`, `commentCountProvider(spotId)` |
| Flux temps réel | `StreamProvider` | `authStateProvider`, `userProfileProvider(uid)`, `commentsProvider(spotId)`, `pendingSyncCountProvider` |
| État mutable synchrone | `Notifier` | `LocaleNotifier`, `ThemeModeNotifier`, `AnnotationNotifier` |
| État mutable asynchrone | `AsyncNotifier(.family)` | `FeedNotifier` (pagination), `FavoriteNotifier(spotId)`, `SpotEditorNotifier` |

Règles : `autoDispose` par défaut pour tout ce qui dépend d'un écran ; `family` par identifiant pour isoler les rebuilds (une carte du feed = ses propres providers de favori, note, nombre de commentaires, auteur) ; aucun provider legacy (`StateProvider`, `StateNotifierProvider`) ; `ref.watch` dans `build`, `ref.read` dans les callbacks.

Graphe type (fiche lieu) :

```mermaid
flowchart LR
  fs[firestoreProvider] --> repo[spotRepositoryProvider]
  db[localDatabaseProvider] --> repo
  repo --> uc[getSpotDetailProvider]
  uc --> sd["spotDetailProvider(id)"]
  repo --> fav["favoriteProvider(id)"]
  urepo[userRepositoryProvider] --> author["userProfileProvider(authorId)"]
  sd --> Page[SpotDetailPage]
  fav --> Btn[FavoriteButton]
  author --> Hdr[AuthorHeader]
```

## Décisions liées

- [ADR-0004](../adr/0004-riverpod-sans-generation-de-code.md) — Riverpod 3 sans génération de code
