# ADR-0011 — Compteurs mis à jour par le client, validés par les règles

- Statut : acceptée
- Date : 03/12/2026

## Contexte

La fiche et le feed affichent une note moyenne et un nombre de favoris. Sans Cloud Functions ([ADR-0001](0001-backend-100-gratuit.md)), aucun trigger serveur ne peut maintenir ces agrégats.

## Décision

- Le spot stocke `ratingSum`, `ratingCount`, `favoriteCount`.
- Le client les met à jour dans une **transaction** qui écrit aussi le document de note / favori, avec `FieldValue.increment`.
- Les **règles Firestore** comparent l'état avant (`get`) et après (`getAfter`) : un compteur ne bouge que si le document correspondant change dans la même écriture.
- La moyenne n'est pas stockée : le domaine la calcule (`ratingSum / ratingCount`).

Détail : [`architecture/flows.md`](../architecture/flows.md) ; règles et transactions : [`backend.md`](../backend.md) §5, §6.

## Conséquences

- ✅ Impossible de falsifier un compteur ; `increment` évite les écrasements entre utilisateurs simultanés.
- ❌ Règles plus riches, à couvrir par des tests sur émulateur.
