# ADR-0012 — Aucune dénormalisation (auteur, favoris)

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Copier le nom et l'avatar de l'auteur dans chaque spot et commentaire éviterait des lectures, mais il faudrait propager chaque modification de profil. Sans trigger serveur ([ADR-0001](0001-backend-100-gratuit.md)), cette propagation n'est pas fiable.

## Décision

Ne rien copier. L'UI lit l'auteur via `userProfileProvider(authorId)`, mis en cache en mémoire et dans `cached_users`.

## Conséquences

- ✅ Une seule source de vérité, aucune incohérence possible.
- ❌ Lectures supplémentaires de profils (atténuées par le cache).
