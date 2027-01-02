import { env } from 'cloudflare:workers';
import { createRemoteJWKSet, customFetch } from 'jose';
import { describe, expect, it } from 'vitest';

import { requireUid } from '../src/auth';
import { HttpError } from '../src/http';
import { emulatorToken, PROJECT_ID, requestWith, signToken, testKeys } from './tokens';

/** Code d'erreur levé par `requireUid`, ou `null` s'il réussit. */
async function errorCode(request: Request, environment = env): Promise<string | null> {
  try {
    await requireUid(request, environment, testKeys);
    return null;
  } catch (error) {
    if (error instanceof HttpError) return error.code;
    throw error;
  }
}

describe('requireUid', () => {
  it('renvoie le uid (sub) d’un jeton valide', async () => {
    const token = await signToken({ sub: 'abc' });

    await expect(requireUid(requestWith(token), env, testKeys)).resolves.toBe('abc');
  });

  it('sans en-tête Authorization : 401', async () => {
    expect(await errorCode(requestWith())).toBe('unauthenticated');
  });

  it('en-tête qui n’est pas Bearer : 401', async () => {
    const request = requestWith(undefined, { headers: { Authorization: 'Basic abc' } });

    expect(await errorCode(request)).toBe('unauthenticated');
  });

  it('jeton illisible : 401', async () => {
    expect(await errorCode(requestWith('pas-un-jwt'))).toBe('unauthenticated');
  });

  it('jeton expiré : 401', async () => {
    const token = await signToken({ expiresAt: Math.floor(Date.now() / 1000) - 60 });

    expect(await errorCode(requestWith(token))).toBe('unauthenticated');
  });

  it('mauvaise audience (autre projet) : 401', async () => {
    const token = await signToken({ audience: 'autre-projet' });

    expect(await errorCode(requestWith(token))).toBe('unauthenticated');
  });

  it('mauvais émetteur : 401', async () => {
    const token = await signToken({ issuer: 'https://evil.example' });

    expect(await errorCode(requestWith(token))).toBe('unauthenticated');
  });

  it('signé par une clé inconnue : 401', async () => {
    const token = await signToken({ untrustedKey: true });

    expect(await errorCode(requestWith(token))).toBe('unauthenticated');
  });

  it('jeton non signé refusé hors émulateur : 401', async () => {
    const token = emulatorToken({ sub: 'abc', aud: PROJECT_ID });

    expect(await errorCode(requestWith(token))).toBe('unauthenticated');
  });

  it('sub vide : 401', async () => {
    const token = await signToken({ sub: '' });

    expect(await errorCode(requestWith(token))).toBe('unauthenticated');
  });

  it.each([
    ['réponse 503', async () => new Response('', { status: 503 })],
    ['réponse illisible', async () => new Response('<html>')],
    [
      'réseau coupé',
      async () => {
        throw new TypeError('network error');
      },
    ],
  ])('clés de Google injoignables (%s) : 502 et non 401', async (_, fetchKeys) => {
    const keys = createRemoteJWKSet(new URL('https://keys.test'), { [customFetch]: fetchKeys });

    await expect(requireUid(requestWith(await signToken()), env, keys)).rejects.toMatchObject({ code: 'unavailable' });
  });

  describe('AUTH_EMULATOR = "true"', () => {
    const emulatorEnv = { ...env, AUTH_EMULATOR: 'true' };

    it('accepte un jeton non signé du bon projet', async () => {
      const token = emulatorToken({ sub: 'abc', aud: PROJECT_ID });

      await expect(requireUid(requestWith(token), emulatorEnv)).resolves.toBe('abc');
    });

    it('refuse un jeton d’un autre projet', async () => {
      const token = emulatorToken({ sub: 'abc', aud: 'autre-projet' });

      expect(await errorCode(requestWith(token), emulatorEnv)).toBe('unauthenticated');
    });
  });
});
