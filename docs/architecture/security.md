# Sécurité

| Sujet | Mesure |
|---|---|
| Authentification | Firebase Auth (email/mdp, Google) ; session persistée et rafraîchie par le SDK |
| Autorisation Firestore | Règles **versionnées** (`firestore.rules`) et **testées** sur émulateur ; refus par défaut |
| Compteurs | Écrits par le client mais **validés par les règles** (`get` / `getAfter`) : un compteur ne bouge que si le document de note / favori correspondant change dans la même écriture |
| Rôles | `user` (défaut) et `admin` via **custom claim** `admin: true`, posé par un script local (Admin SDK, gratuit), jamais par le client |
| Usurpation d'auteur | Règles : `authorId == request.auth.uid` ; Worker : dossier d'upload dérivé de l'uid du jeton vérifié |
| API serverless | Chaque appel exige `Authorization: Bearer <ID token Firebase>` ; signature RS256 vérifiée avec les clés publiques Google, `aud` / `iss` = projet |
| Secrets | Clés Geoapify et Cloudinary en **secrets Cloudflare** (`wrangler secret put`) ; jamais dans le client ni dans git |
| Fichiers de config Firebase | `firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist` **non versionnés**, générés par `flutterfire configure` |
| Abus | Quotas gratuits plafonnés par les fournisseurs (aucune facture possible) ; Worker : validation stricte des entrées, CORS fermé |
| Données personnelles | Suppression du compte : spots, favoris, notes, profil, images (Worker) puis compte Auth (cf. [`backend.md`](../backend.md)) |

## Décisions liées

- [ADR-0002](../adr/0002-cloudflare-worker-au-lieu-de-cloud-functions.md) — Cloudflare Worker au lieu de Cloud Functions
- [ADR-0011](../adr/0011-compteurs-valides-par-les-regles.md) — Compteurs mis à jour par le client, validés par les règles
- [ADR-0014](../adr/0014-images-cloudinary.md) — Images sur Cloudinary, dossier imposé par le Worker
