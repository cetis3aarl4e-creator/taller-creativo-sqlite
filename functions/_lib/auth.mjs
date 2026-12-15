/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// ============================================================================
//  TALLER CREATIVO EK · Utilidades HTTP, JWT (HS256) y contraseñas (PBKDF2)
//  Sirve igual en Cloudflare Workers/Pages Functions y en Node.js.
// ============================================================================

export function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "content-type": "application/json; charset=utf-8" },
  });
}

export function cors(response) {
  response.headers.set("Access-Control-Allow-Origin", "*");
  response.headers.set("Access-Control-Allow-Headers", "authorization, content-type");
  response.headers.set("Access-Control-Allow-Methods", "GET, POST, PATCH, DELETE, OPTIONS");
  return response;
}

function b64url(bytes) {
  const arr = new Uint8Array(bytes);
  let s = "";
  for (let i = 0; i < arr.length; i++) s += String.fromCharCode(arr[i]);
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function b64urlDecode(str) {
  str = str.replace(/-/g, "+").replace(/_/g, "/");
  while (str.length % 4) str += "=";
  const bin = atob(str);
  const bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  return bytes;
}

function decodeUtf8(bytes) {
  return new TextDecoder().decode(bytes);
}

async function hmacKey(secret) {
  return crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign", "verify"]
  );
}

export async function signJwt(payload, secret, expSeconds = 60 * 60 * 8) {
  const enc = new TextEncoder();
  const header = { alg: "HS256", typ: "JWT" };
  const p = { ...payload, iat: Math.floor(Date.now() / 1000), exp: Math.floor(Date.now() / 1000) + expSeconds };
  const h = b64url(enc.encode(JSON.stringify(header)));
  const body = b64url(enc.encode(JSON.stringify(p)));
  const key = await hmacKey(secret);
  const sig = await crypto.subtle.sign("HMAC", key, enc.encode(h + "." + body));
  return h + "." + body + "." + b64url(sig);
}

export async function verifyJwt(token, secret) {
  if (!token) return null;
  const parts = token.split(".");
  if (parts.length !== 3) return null;
  try {
    const key = await hmacKey(secret);
    const sig = b64urlDecode(parts[2]);
    const ok = await crypto.subtle.verify("HMAC", key, sig, new TextEncoder().encode(parts[0] + "." + parts[1]));
    if (!ok) return null;
    const payload = JSON.parse(decodeUtf8(b64urlDecode(parts[1])));
    if (payload.exp && Date.now() >= payload.exp * 1000) return null;
    return payload;
  } catch (e) {
    return null;
  }
}

export function tokenDe(request) {
  const auth = request.headers.get("authorization") || "";
  return auth.startsWith("Bearer ") ? auth.slice(7) : "";
}

export function uuid() {
  return crypto.randomUUID();
}

// ---------------------------------------------------------------------------
//  Contraseñas: PBKDF2-SHA256 (nuevo formato) y bcrypt (compatibilidad).
//  Formato PBKDF2:  pbkdf2$<iteraciones>$<sal hex>$<hash hex>
// ---------------------------------------------------------------------------
const ITERACIONES = 10000;

function hex(bytes) {
  return Array.from(new Uint8Array(bytes)).map((b) => b.toString(16).padStart(2, "0")).join("");
}
function deHex(h) {
  const out = new Uint8Array(h.length / 2);
  for (let i = 0; i < out.length; i++) out[i] = parseInt(h.slice(i * 2, i * 2 + 2), 16);
  return out;
}
function igualSeguro(a, b) {
  if (a.length !== b.length) return false;
  let r = 0;
  for (let i = 0; i < a.length; i++) r |= a[i] ^ b[i];
  return r === 0;
}

export async function hashPassword(password, iter = ITERACIONES) {
  const enc = new TextEncoder();
  const salt = crypto.getRandomValues(new Uint8Array(16));
  const key = await crypto.subtle.importKey("raw", enc.encode(String(password)), "PBKDF2", false, ["deriveBits"]);
  const bits = await crypto.subtle.deriveBits({ name: "PBKDF2", salt, iterations: iter, hash: "SHA-256" }, key, 256);
  return "pbkdf2$" + iter + "$" + hex(salt) + "$" + hex(bits);
}

export async function verifyPassword(password, stored) {
  if (!stored) return false;
  if (stored.startsWith("pbkdf2$")) {
    try {
      const [, iterStr, saltHex, hashHex] = stored.split("$");
      const iter = Number(iterStr) || ITERACIONES;
      const enc = new TextEncoder();
      const salt = deHex(saltHex);
      const key = await crypto.subtle.importKey("raw", enc.encode(String(password)), "PBKDF2", false, ["deriveBits"]);
      const bits = new Uint8Array(await crypto.subtle.deriveBits({ name: "PBKDF2", salt, iterations: iter, hash: "SHA-256" }, key, 256));
      return igualSeguro(bits, deHex(hashHex));
    } catch (e) {
      return false;
    }
  }
  if (stored.startsWith("$2")) {
    try {
      const mod = await import("bcryptjs");
      const bcrypt = mod.default || mod;
      return await bcrypt.compare(String(password), stored);
    } catch (e) {
      return false;
    }
  }
  return false;
}
