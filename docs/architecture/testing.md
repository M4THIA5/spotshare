# Stratégie de tests

| Niveau | Cible | Outils |
|---|---|---|
| Unitaire | use cases, mappers, repositories (data sources mockées), notifiers (`ProviderContainer.test` + `overrides`), `SyncService` | `flutter_test`, `mocktail` |
| Widget | fiche lieu, formulaire de l'éditeur, carte, bouton favori, feed | `flutter_test`, helper `pumpApp` (ProviderScope + l10n + thème) |
| Règles Firestore | chaque collection, chaque condition (autorisé / refusé), cohérence des compteurs | `@firebase/rules-unit-testing` + émulateur Firestore |
| Worker | vérification du jeton, validation des entrées, signature Cloudinary, appels Geoapify mockés | Vitest + `@cloudflare/vitest-pool-workers` |

Jamais d'appel réel à Firebase ou au Worker dans les tests Flutter : on surcharge le provider du repository ou de la data source.

