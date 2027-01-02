// Jetons de test signés par une paire de clés générée localement, à la place
// des clés de Google (aucun appel réseau dans les tests).
import { createLocalJWKSet, exportJWK, generateKeyPair, SignJWT, UnsecuredJWT, type JWTPayload } from 'jose';

export const PROJECT_ID = 'spotshare-a8553';
export const ISSUER = `https://securetoken.google.com/${PROJECT_ID}`;

const { publicKey, privateKey } = await generateKeyPair('RS256', { extractable: true });
const other = await generateKeyPair('RS256');

/** JWKS contenant seulement la clé publique de confiance. */
export const testKeys = createLocalJWKSet({
  keys: [{ ...(await exportJWK(publicKey)), kid: 'test-key', alg: 'RS256' }],
});

interface TokenOptions {
  sub?: string;
  audience?: string;
  issuer?: string;
  /** Expiration en secondes epoch (par défaut : dans une heure). */
  expiresAt?: number;
  /** Signer avec une clé inconnue du JWKS. */
  untrustedKey?: boolean;
}

/** ID token « Firebase » valide, sauf ce que [options] modifie. */
export function signToken({
  sub = 'user-1',
  audience = PROJECT_ID,
  issuer = ISSUER,
  expiresAt = Math.floor(Date.now() / 1000) + 3600,
  untrustedKey = false,
}: TokenOptions = {}): Promise<string> {
  return new SignJWT({})
    .setProtectedHeader({ alg: 'RS256', kid: 'test-key' })
    .setSubject(sub)
    .setAudience(audience)
    .setIssuer(issuer)
    .setIssuedAt(expiresAt - 3600)
    .setExpirationTime(expiresAt)
    .sign(untrustedKey ? other.privateKey : privateKey);
}

/** Jeton non signé, comme ceux de l'émulateur Auth. */
export function emulatorToken(claims: JWTPayload): string {
  return new UnsecuredJWT(claims).encode();
}

export function requestWith(token?: string, init: RequestInit & { url?: string } = {}): Request {
  const headers = new Headers(init.headers);
  if (token !== undefined) headers.set('Authorization', `Bearer ${token}`);
  return new Request(init.url ?? 'https://api.test/v1/anything', { ...init, headers });
}
