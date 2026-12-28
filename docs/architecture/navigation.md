# Navigation et liens profonds

`go_router`, défini dans `core/routing/app_router.dart`.

| Route | Écran | Auth |
|---|---|---|
| `/login`, `/register` | Connexion / inscription | non |
| `/` (onglet 1) | Feed vertical | oui |
| `/map` (onglet 2) | Vue carte | oui |
| `/dashboard` (onglet 3) | Mes spots + favoris | oui |
| `/spots/new` | Éditeur (création) | oui |
| `/spots/:id` | Fiche lieu | oui |
| `/spots/:id/edit` | Éditeur (modification, auteur uniquement) | oui |
| `/profile/edit` | Édition du profil | oui |
| `/settings` | Langue, thème, déconnexion, suppression du compte | oui |

- Onglets : `StatefulShellRoute.indexedStack` (chaque onglet conserve son état et sa position de scroll).
- Redirection (`auth_redirect.dart`) : `redirect` attend `authStateProvider` (aucune page affichée tant que la session est inconnue) ; non connecté → `/login?from=<route>` ; après connexion → retour à `from`. Le routeur se rafraîchit à chaque changement de session : les pages n'ont pas à naviguer après une connexion ou une déconnexion.
- **Liens profonds** : `https://<project-id>.web.app/spots/<id>`. Android App Links (`intent-filter` `autoVerify`) et iOS Universal Links (entitlement `applinks:`) ; fichiers de vérification servis par Firebase Hosting (gratuit, cf. [`backend.md`](../backend.md)). Le chemin du lien est identique à la route `go_router`.
- Partage : `share_plus` avec le titre du spot + ce lien.

## Décisions liées

- [ADR-0015](../adr/0015-hosting-pour-les-liens-profonds.md) — Firebase Hosting pour les liens profonds
