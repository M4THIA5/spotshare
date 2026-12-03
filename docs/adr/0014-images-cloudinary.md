# ADR-0014 — Images sur Cloudinary, dossier imposé par le Worker

- Statut : acceptée
- Date : 03/12/2026

## Contexte

Les spots ont plusieurs photos haute résolution, affichées en miniature dans le feed et en plein écran dans la fiche. Firebase Storage exige le plan Blaze ([ADR-0001](0001-backend-100-gratuit.md)).

## Décision

- Stockage et CDN **Cloudinary** (offre gratuite), redimensionnement par URL (`w_<largeur>,c_limit,q_auto,f_auto`).
- Upload direct de l'app vers Cloudinary, **signé par le Worker** (`POST /v1/media/sign`). Le Worker impose le dossier `spotshare/users/{uid}/spots/{spotId}` à partir de l'uid du jeton vérifié.
- Suppression via le Worker (`DELETE /v1/media/...`).

Détail : [`architecture/media.md`](../architecture/media.md) ; API : [`backend.md`](../backend.md) §7.4.

## Alternatives écartées

- Firebase Storage : plan Blaze.
- Base64 dans Firestore : limite de 1 Mo par document, pas de cache par URL.

## Conséquences

- ✅ Propriété des fichiers garantie sans lecture Firestore ; upload possible avant la création du spot.
- ✅ Miniatures servies à la bonne taille → feed fluide.
- ❌ Suppression explicite à orchestrer par l'app (pas de trigger).
