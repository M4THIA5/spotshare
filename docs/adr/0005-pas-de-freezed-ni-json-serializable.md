# ADR-0005 — Pas de `freezed` ni `json_serializable`

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Même contrainte que [ADR-0004](0004-riverpod-sans-generation-de-code.md) : code explicable en soutenance. Dart 3 apporte `sealed`, records et pattern matching, qui couvrent l'essentiel de ce qu'apportait `freezed`.

## Décision

Entités immuables écrites à la main (`final class`, constructeur `const`, `copyWith` manuel), unions en `sealed class`, mappers DTO ↔ entité explicites (extensions `toEntity()` / `toDto()`). Mocks de test avec `mocktail` (pas `mockito`, qui génère du code).

## Conséquences

- ✅ Aucune étape de génération, aucun fichier `.g.dart` / `.freezed.dart`.
- ❌ `copyWith` et mappers à écrire et **à tester**.
