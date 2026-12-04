// Point d'entrée du Worker spotshare-api : authentification puis routage.
import type { JWTVerifyGetKey } from 'jose';

import { requireUid } from './auth';
import type { Env } from './env';
import { errorResponse, HttpError } from './http';

/** Contexte passé à chaque route : uid vérifié et paramètres du chemin. */
export interface RouteContext {
  request: Request;
  env: Env;
  uid: string;
  params: Record<string, string | undefined>;
}

export interface Route {
  method: string;
  pattern: URLPattern;
  handler: (context: RouteContext) => Promise<Response>;
}

/** Routes de l'API (ajoutées par ED4 : media, ED5 : géocodage). */
const routes: Route[] = [];

/**
 * Traite [request] : toutes les routes exigent un ID token valide (401
 * sinon), une route inconnue donne 404, et toute erreur devient une
 * réponse JSON `{ error: { code, message } }`.
 */
export async function handleRequest(
  request: Request,
  env: Env,
  routeTable: Route[],
  keys?: JWTVerifyGetKey,
): Promise<Response> {
  try {
    const uid = await requireUid(request, env, keys);
    for (const route of routeTable) {
      const match = route.pattern.exec(request.url);
      if (match && route.method === request.method) {
        return await route.handler({ request, env, uid, params: match.pathname.groups });
      }
    }
    throw new HttpError('not-found');
  } catch (error) {
    if (error instanceof HttpError) return errorResponse(error);
    console.error(error);
    return errorResponse(new HttpError('internal'));
  }
}

export default {
  fetch: (request, env) => handleRequest(request, env, routes),
} satisfies ExportedHandler<Env>;
