// Réponses JSON, erreurs (format §7.3) et validation des entrées.

/** Codes d'erreur de l'API et statut HTTP associé. */
const STATUS = {
  'invalid-argument': 400,
  unauthenticated: 401,
  'permission-denied': 403,
  'not-found': 404,
  'resource-exhausted': 429,
  internal: 500,
  unavailable: 502,
} as const;

export type ErrorCode = keyof typeof STATUS;

/** Erreur prévue : convertie par le routeur en `{ error: { code, message } }`. */
export class HttpError extends Error {
  constructor(
    readonly code: ErrorCode,
    message: string = code,
  ) {
    super(message);
  }

  get status(): number {
    return STATUS[this.code];
  }
}

export function json(body: unknown, status = 200): Response {
  return Response.json(body, { status });
}

export function noContent(): Response {
  return new Response(null, { status: 204 });
}

export function errorResponse(error: HttpError): Response {
  return json({ error: { code: error.code, message: error.message } }, error.status);
}

/** Corps JSON de la requête, qui doit être un objet ; sinon 400. */
export async function readJsonObject(request: Request): Promise<Record<string, unknown>> {
  let body: unknown;
  try {
    body = await request.json();
  } catch {
    throw new HttpError('invalid-argument', 'body must be JSON');
  }
  if (typeof body !== 'object' || body === null || Array.isArray(body)) {
    throw new HttpError('invalid-argument', 'body must be a JSON object');
  }
  return body as Record<string, unknown>;
}

/** `body[field]`, chaîne de [min, max] caractères ; sinon 400. */
export function requireString(
  body: Record<string, unknown>,
  field: string,
  { min = 0, max = Infinity }: { min?: number; max?: number } = {},
): string {
  const value = body[field];
  if (typeof value !== 'string' || value.length < min || value.length > max) {
    throw new HttpError('invalid-argument', `${field} must be a string of ${min}-${max} characters`);
  }
  return value;
}

/** `body[field]`, nombre fini dans [min, max] ; sinon 400. */
export function requireNumber(
  body: Record<string, unknown>,
  field: string,
  { min = -Infinity, max = Infinity }: { min?: number; max?: number } = {},
): number {
  const value = body[field];
  if (typeof value !== 'number' || !Number.isFinite(value) || value < min || value > max) {
    throw new HttpError('invalid-argument', `${field} must be a number in [${min}, ${max}]`);
  }
  return value;
}

/** `body[field]`, l'une des [allowed] ; sinon 400. */
export function requireOneOf<T extends string>(
  body: Record<string, unknown>,
  field: string,
  allowed: readonly T[],
): T {
  const value = body[field];
  if (typeof value !== 'string' || !allowed.includes(value as T)) {
    throw new HttpError('invalid-argument', `${field} must be one of ${allowed.join(', ')}`);
  }
  return value as T;
}
