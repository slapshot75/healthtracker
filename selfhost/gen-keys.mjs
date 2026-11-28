// Erzeugt die Zugangsdaten für den Selfhost-Stack als .env-Inhalt.
// Aufruf: node selfhost/gen-keys.mjs > selfhost/.env
import { createHmac, randomBytes } from 'node:crypto';

const b64u = (s) => Buffer.from(s).toString('base64url');
const secret = randomBytes(48).toString('base64url');
const now = Math.floor(Date.now() / 1000);

// Supabase-kompatible JWTs (HS256), Rollen "anon" und "service_role"
function jwt(role) {
  const header = b64u(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const payload = b64u(JSON.stringify({ role, iss: 'supabase', iat: now, exp: now + 10 * 365 * 24 * 3600 }));
  const sig = createHmac('sha256', secret).update(`${header}.${payload}`).digest('base64url');
  return `${header}.${payload}.${sig}`;
}

const pw = () => randomBytes(24).toString('hex');

console.log(`PUBLIC_URL=http://localhost:8080`);
console.log(`POSTGRES_PASSWORD=${pw()}`);
console.log(`AUTH_DB_PASSWORD=${pw()}`);
console.log(`REST_DB_PASSWORD=${pw()}`);
console.log(`JWT_SECRET=${secret}`);
console.log(`ANON_KEY=${jwt('anon')}`);
console.log(`SERVICE_KEY=${jwt('service_role')}`);
