// Vérification de l'ID token Firebase envoyé par l'app (§7.2).
import { createRemoteJWKSet, decodeJwt, errors, jwtVerify, type JWTPayload, type JWTVerifyGetKey } from 'jose';

import type { Env } from './env';
import { HttpError } from './http';

/** Clés publiques de Firebase Auth (mises en cache par `jose`). */
const googleKeys = createRemoteJWKSet(
  new URL('https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com'),
);

/**
 * uid Firebase de l'appelant, lu dans `Authorization: Bearer <ID token>`.
 * Lève 401 si le jeton est absent, mal signé, expiré ou destiné à un autre
 * projet. [keys] n'est remplacé que dans les tests.
 */
export async function requireUid(request: Request, env: Env, keys: JWTVerifyGetKey = googleKeys): Promise<string> {
  const header = request.headers.get('Authorization') ?? '';
  if (!header.startsWith('Bearer ')) throw new HttpError('unauthenticated');
  const token = header.slice('Bearer '.length);

  const payload = env.AUTH_EMULATOR === 'true' ? decodeEmulatorToken(token, env) : await verifyToken(token, env, keys);

  if (typeof payload.sub !== 'string' || payload.sub.length === 0) {
    throw new HttpError('unauthenticated');
  }
  return payload.sub;
}

async function verifyToken(token: string, env: Env, keys: JWTVerifyGetKey): Promise<JWTPayload> {
  try {
    const { payload } = await jwtVerify(token, orUnavailable(keys), {
      issuer: `https://securetoken.google.com/${env.FIREBASE_PROJECT_ID}`,
      audience: env.FIREBASE_PROJECT_ID,
      algorithms: ['RS256'],
    });
    return payload;
  } catch (error) {
    if (error instanceof errors.JOSEError) throw new HttpError('unauthenticated');
    throw error;
  }
}

/**
 * Clés de Google injoignables (réseau, délai, réponse invalide) : 502, car ce
 * n'est pas la faute du jeton. Une clé absente du jeu reste une erreur du jeton.
 */
function orUnavailable(keys: JWTVerifyGetKey): JWTVerifyGetKey {
  return async (header, token) => {
    try {
      return await keys(header, token);
    } catch (error) {
      if (error instanceof errors.JWKSNoMatchingKey) throw error;
      throw new HttpError('unavailable');
    }
  };
}

/**
 * Jetons de l'émulateur Auth : non signés, donc seule l'audience est
 * vérifiée. N'est atteint que si `AUTH_EMULATOR = "true"` (.dev.vars).
 */
function decodeEmulatorToken(token: string, env: Env): JWTPayload {
  let payload: JWTPayload;
  try {
    payload = decodeJwt(token);
  } catch {
    throw new HttpError('unauthenticated');
  }
  if (payload.aud !== env.FIREBASE_PROJECT_ID) throw new HttpError('unauthenticated');
  return payload;
}
