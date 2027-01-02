import { env, exports } from 'cloudflare:workers';
import { describe, expect, it } from 'vitest';

import { HttpError, json } from '../src/http';
import { handleRequest, type Route } from '../src/index';
import { requestWith, signToken, testKeys } from './tokens';

/** Route de test qui renvoie ce qu'elle reçoit. */
const echo: Route = {
  method: 'DELETE',
  pattern: new URLPattern({ pathname: '/v1/media/spots/:spotId' }),
  handler: async ({ uid, params }) => json({ uid, spotId: params.spotId }),
};

const failing = (error: unknown): Route => ({
  method: 'POST',
  pattern: new URLPattern({ pathname: '/v1/fail' }),
  handler: async () => {
    throw error;
  },
});

describe('Worker déployé (fetch)', () => {
  it('sans jeton : 401 au format d’erreur de l’API', async () => {
    const response = await exports.default.fetch('https://api.test/v1/geocode', { method: 'POST' });

    expect(response.status).toBe(401);
    expect(await response.json()).toEqual({ error: { code: 'unauthenticated', message: 'unauthenticated' } });
  });
});

describe('handleRequest', () => {
  it('appelle la route avec le uid vérifié et les paramètres du chemin', async () => {
    const request = requestWith(await signToken({ sub: 'u1' }), {
      method: 'DELETE',
      url: 'https://api.test/v1/media/spots/s42',
    });

    const response = await handleRequest(request, env, [echo], testKeys);

    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({ uid: 'u1', spotId: 's42' });
  });

  it('l’authentification passe avant le routage', async () => {
    const request = requestWith(undefined, { method: 'DELETE', url: 'https://api.test/v1/media/spots/s42' });

    const response = await handleRequest(request, env, [echo], testKeys);

    expect(response.status).toBe(401);
  });

  it('route inconnue : 404', async () => {
    const request = requestWith(await signToken(), { url: 'https://api.test/v1/nope' });

    const response = await handleRequest(request, env, [echo], testKeys);

    expect(response.status).toBe(404);
    expect(await response.json()).toMatchObject({ error: { code: 'not-found' } });
  });

  it('bon chemin mais mauvaise méthode : 404', async () => {
    const request = requestWith(await signToken(), { method: 'GET', url: 'https://api.test/v1/media/spots/s42' });

    const response = await handleRequest(request, env, [echo], testKeys);

    expect(response.status).toBe(404);
  });

  it('HttpError levée par une route : statut et code conservés', async () => {
    const request = requestWith(await signToken(), { method: 'POST', url: 'https://api.test/v1/fail' });

    const response = await handleRequest(request, env, [failing(new HttpError('invalid-argument', 'bad'))], testKeys);

    expect(response.status).toBe(400);
    expect(await response.json()).toEqual({ error: { code: 'invalid-argument', message: 'bad' } });
  });

  it('erreur imprévue : 500 sans détail interne', async () => {
    const request = requestWith(await signToken(), { method: 'POST', url: 'https://api.test/v1/fail' });

    const response = await handleRequest(request, env, [failing(new Error('secret détail'))], testKeys);

    expect(response.status).toBe(500);
    expect(await response.json()).toEqual({ error: { code: 'internal', message: 'internal' } });
  });
});
