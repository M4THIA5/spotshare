# Modèle de domaine et erreurs

Vue métier (types Dart du domaine). Le stockage Firestore correspondant est décrit dans [`backend.md`](../backend.md).

```mermaid
classDiagram
  class UserProfile {
    String id
    String displayName
    String? avatarUrl
    String bio
    UserPreferences preferences
    bool isAdmin
  }
  class UserPreferences {
    String? localeCode
    ThemeMode themeMode
    List~SpotCategory~ favoriteCategories
  }
  class Spot {
    String id
    String authorId
    String title
    String description
    SpotCategory category
    List~String~ tags
    GeoPosition position
    String address
    List~String~ imageUrls
    int ratingSum
    int ratingCount
    int favoriteCount
    DateTime createdAt
    DateTime updatedAt
    double averageRating()
  }
  class SpotCategory {
    <<enum>>
    cafe
    viewpoint
    streetArt
    restaurant
    park
  }
  class Comment {
    String id
    String spotId
    String authorId
    String text
    DateTime createdAt
    bool isPendingSync
  }
  class Rating {
    String spotId
    String userId
    int value
  }
  class Favorite {
    String spotId
    DateTime createdAt
  }
  class SpotDraft {
    String id
    String title
    String description
    SpotCategory? category
    List~String~ tags
    GeoPosition? position
    String address
    List~DraftImage~ images
  }
  class SyncOperation {
    <<sealed>>
    String id
    String userId
    DateTime createdAt
    int attempts
  }

  UserProfile "1" *-- "1" UserPreferences
  UserProfile "1" --> "*" Spot : crée
  Spot "1" *-- "*" Comment
  Spot "1" *-- "*" Rating
  UserProfile "1" --> "*" Favorite
  Favorite "*" --> "1" Spot
  Spot --> SpotCategory
  SpotDraft ..> Spot : publié en
  SyncOperation <|-- CreateSpotOperation
  SyncOperation <|-- UpdateSpotOperation
  SyncOperation <|-- AddCommentOperation
  SyncOperation <|-- SetRatingOperation
  SyncOperation <|-- SetFavoriteOperation
  SyncOperation <|-- DeleteCommentOperation
```

- `GeoPosition` est un record `({double latitude, double longitude})`.
- `averageRating()` = `ratingCount == 0 ? 0 : ratingSum / ratingCount` (calcul du domaine, pas stocké).
- Le nom et l'avatar de l'auteur ne sont **pas copiés** dans les spots et commentaires : l'UI les lit via `userProfileProvider(authorId)` (mis en cache), ce qui évite toute propagation sans trigger serveur.
- Le nombre de commentaires n'est pas stocké : requête d'agrégation `count()` (`commentCountProvider(spotId)`), valeur mise en cache localement pour l'offline.
- `SpotDraft` est l'état de l'éditeur ; `DraftImage` référence un fichier **local** tant qu'il n'est pas envoyé.
- `SyncOperation` est une `sealed class` : le service de synchro fait un `switch` exhaustif dessus. Création et modification d'un spot sont deux opérations distinctes : une modification ne touche ni aux compteurs ni à `createdAt`. Un favori enregistre l'état voulu (`isFavorite`), pas un « basculer », pour que le rejeu soit idempotent. Interface de la file : `SyncQueue` (`shared/sync/domain/`).

## Gestion des erreurs

Hiérarchie `sealed class Failure` dans `core/error/` :

| Failure | Origine typique | Affichage |
|---|---|---|
| `NetworkFailure` | `unavailable`, timeout HTTP, pas de réseau, `429` du Worker | « Hors connexion » + données en cache si disponibles |
| `NotFoundFailure` | document absent, `404` | « Ce spot n'existe plus » |
| `PermissionFailure` | `permission-denied`, `401` / `403` du Worker | « Action non autorisée » |
| `AuthFailure(code)` | erreurs Firebase Auth (`invalid-credential`, `email-already-in-use`…) | message traduit par code |
| `ValidationFailure(field)` | contrôle du domaine, `400` du Worker | sous le champ concerné |
| `UnknownFailure` | reste | message générique + bouton réessayer |

Les data sources lèvent des exceptions techniques ; **le repository les convertit** en `Failure`. Au-dessus du repository, plus aucune exception Firebase ou HTTP ne circule. L'UI fait un `switch` exhaustif sur la `Failure` pour afficher le message traduit.

## Décisions liées

- [ADR-0005](../adr/0005-pas-de-freezed-ni-json-serializable.md) — Pas de `freezed` ni `json_serializable`
- [ADR-0012](../adr/0012-pas-de-denormalisation.md) — Aucune dénormalisation (auteur, favoris)
- [ADR-0013](../adr/0013-count-pour-les-commentaires.md) — Nombre de commentaires par `count()`
