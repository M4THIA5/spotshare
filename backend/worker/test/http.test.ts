import { describe, expect, it } from 'vitest';

import { errorResponse, HttpError, readJsonObject, requireNumber, requireOneOf, requireString } from '../src/http';

function post(body: string): Request {
  return new Request('https://api.test/v1/x', { method: 'POST', body });
}

/** Code de l'`HttpError` levée par [fn]. */
function codeOf(fn: () => unknown): string | undefined {
  try {
    fn();
  } catch (error) {
    if (error instanceof HttpError) return error.code;
    throw error;
  }
  return undefined;
}

describe('errorResponse', () => {
  it('produit le format { error: { code, message } } et le bon statut', async () => {
    const response = errorResponse(new HttpError('permission-denied', 'not yours'));

    expect(response.status).toBe(403);
    expect(await response.json()).toEqual({ error: { code: 'permission-denied', message: 'not yours' } });
  });

  it.each([
    ['invalid-argument', 400],
    ['unauthenticated', 401],
    ['not-found', 404],
    ['resource-exhausted', 429],
    ['internal', 500],
    ['unavailable', 502],
  ] as const)('%s → %i', (code, status) => {
    expect(new HttpError(code).status).toBe(status);
  });
});

describe('readJsonObject', () => {
  it('renvoie l’objet JSON', async () => {
    await expect(readJsonObject(post('{"query":"Paris"}'))).resolves.toEqual({ query: 'Paris' });
  });

  it.each(['pas du json', '[1, 2]', 'null', '"texte"'])('refuse %s : 400', async (body) => {
    await expect(readJsonObject(post(body))).rejects.toMatchObject({ code: 'invalid-argument' });
  });
});

describe('validation des champs', () => {
  const body = { query: 'Pa', latitude: 48.8, locale: 'fr', count: Number.NaN };

  it('requireString vérifie le type et la longueur', () => {
    expect(requireString(body, 'query', { min: 1, max: 5 })).toBe('Pa');
    expect(codeOf(() => requireString(body, 'query', { min: 3 }))).toBe('invalid-argument');
    expect(codeOf(() => requireString(body, 'latitude'))).toBe('invalid-argument');
    expect(codeOf(() => requireString(body, 'absent'))).toBe('invalid-argument');
  });

  it('requireNumber vérifie le type et les bornes', () => {
    expect(requireNumber(body, 'latitude', { min: -90, max: 90 })).toBe(48.8);
    expect(codeOf(() => requireNumber(body, 'latitude', { max: 10 }))).toBe('invalid-argument');
    expect(codeOf(() => requireNumber(body, 'count'))).toBe('invalid-argument');
    expect(codeOf(() => requireNumber(body, 'query'))).toBe('invalid-argument');
  });

  it('requireOneOf n’accepte que les valeurs listées', () => {
    expect(requireOneOf(body, 'locale', ['fr', 'en'])).toBe('fr');
    expect(codeOf(() => requireOneOf(body, 'locale', ['en']))).toBe('invalid-argument');
  });
});
