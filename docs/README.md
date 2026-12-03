# Documentation SpotShare

Lire seulement le fichier utile à la tâche en cours.

| Fichier | Contenu |
|---|---|
| [`consignes-spotshare.md`](consignes-spotshare.md) | Sujet officiel : user stories, exigences techniques, livrables, barème. |
| [`backend.md`](backend.md) | **Source de vérité** : modèle Firestore, règles, transactions, API du Worker, Cloudinary, quotas, déploiement. |
| [`team.md`](team.md) | Répartition des features par membre, jalons. |
| [`adr/`](adr/) | Pourquoi chaque choix technique a été fait (une décision par fichier). |

## Architecture (`architecture/`)

| Fichier | Contenu |
|---|---|
| [`overview.md`](architecture/overview.md) | Exigences du sujet → réponses, schéma général, principes, limites connues. |
| [`stack.md`](architecture/stack.md) | Packages et services retenus, alternatives écartées. |
| [`layers.md`](architecture/layers.md) | Couches, dépendances autorisées, conventions, arborescence `lib/`. |
| [`domain.md`](architecture/domain.md) | Entités du domaine (diagramme de classes), hiérarchie `Failure`. |
| [`state-management.md`](architecture/state-management.md) | Types de providers Riverpod, règles, graphe type. |
| [`navigation.md`](architecture/navigation.md) | Routes `go_router`, onglets, redirections, liens profonds, partage. |
| [`flows.md`](architecture/flows.md) | Démarrage, feed, publication d'un spot, notes et favoris. |
| [`offline.md`](architecture/offline.md) | Stratégie offline, schéma SQLite, synchronisation. |
| [`media.md`](architecture/media.md) | Capture, annotation, upload, affichage des images. |
| [`map.md`](architecture/map.md) | Carte, clustering, proximité, géolocalisation, géocodage. |
| [`security.md`](architecture/security.md) | Mesures de sécurité (auth, règles, rôles, secrets). |
| [`ui.md`](architecture/ui.md) | Thème, l10n, découpage des widgets, animations, responsive. |
| [`environments.md`](architecture/environments.md) | Dev (émulateurs) / démo, fichier `.env`. |
| [`testing.md`](architecture/testing.md) | Niveaux de tests et outils. |
