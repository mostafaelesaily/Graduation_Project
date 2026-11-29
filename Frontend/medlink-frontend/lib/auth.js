const ROLE_CLAIM =
  'http://schemas.microsoft.com/ws/2008/06/identity/claims/role';
const NAME_CLAIM =
  'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name';

/** Name of the cookie that stores the session token. */
export const SESSION_COOKIE = 'token';

/** Decodes the JWT payload (no signature check, that's the backend's job). */
export function decodeJwt(token) {
  if (!token || typeof token !== 'string') return null;
  try {
    const payload = token.split('.')[1].replace(/-/g, '+').replace(/_/g, '/');
    const padded = payload + '='.repeat((4 - (payload.length % 4)) % 4);
    const json = decodeURIComponent(
      atob(padded)
        .split('')
        .map((c) => '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2))
        .join('')
    );
    return JSON.parse(json);
  } catch {
    return null;
  }
}

/** Kept because login/page.jsx still imports decodeToken. */
export const decodeToken = decodeJwt;

/** Returns the first claim found among the given keys. */
export function getClaim(claims, ...keys) {
  if (!claims) return undefined;
  for (const key of keys) {
    if (claims[key] !== undefined && claims[key] !== null) return claims[key];
  }
  return undefined;
}

/** Accepts either a token string or already-decoded claims. */
function toClaims(input) {
  return typeof input === 'string' ? decodeJwt(input) : input;
}

export function getRoles(input) {
  const claims = toClaims(input);
  const r = claims?.[ROLE_CLAIM] ?? claims?.role;
  return Array.isArray(r) ? r : r ? [r] : [];
}

export function getUserName(input) {
  const claims = toClaims(input);
  return claims?.[NAME_CLAIM] ?? claims?.name ?? '';
}

/** Where a user lands after signing in. Takes an array of role names. */
export function getHomePath(roles = []) {
  if (roles.includes('Admin')) return '/admin';
  if (roles.includes('Provider')) return '/provider/dashboard';
  return '/home';
}

/** Seconds until the token expires (0 if expired or unknown). */
export function tokenExpiresInSeconds(token) {
  const claims = decodeJwt(token);
  if (!claims?.exp) return 0;
  return Math.max(0, Math.floor(claims.exp - Date.now() / 1000));
}

/** True if the token decodes and has not expired. */
export function isTokenValid(token) {
  const claims = decodeJwt(token);
  if (!claims) return false;
  if (claims.exp && claims.exp * 1000 <= Date.now()) return false;
  return true;
}

/** True if the token is valid and carries the Admin role. */
export function isAdminToken(token) {
  if (!isTokenValid(token)) return false;
  return getRoles(token).some((r) => String(r).toLowerCase() === 'admin');
}

/** Only allows same-site relative paths, to avoid open redirects. */
export function sanitizeNextPath(next) {
  if (
    typeof next !== 'string' ||
    !next.startsWith('/') ||
    next.startsWith('//') ||
    next.startsWith('/\\') ||
    next.startsWith('/login') ||
    next.startsWith('/register')
  ) {
    return '/home';
  }
  return next;
}
