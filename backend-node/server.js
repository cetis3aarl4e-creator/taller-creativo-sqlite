// ============================================================================
//  TALLER CREATIVO EK · Backend Node.js con SQLite (todas las funciones)
//  Propiedad de Taller Creativo EK · diciembre de 2026
//  Desarrollado por Luis Alan Álvarez Ramírez
//  Reutiliza los mismos handlers que las Pages Functions (carpeta functions/api).
//  Uso:  node server.js   (lee .env en esta carpeta o en la raíz)
// ============================================================================
import http from "node:http";
import { readFile } from "node:fs/promises";
import { existsSync, readFileSync, statSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join, resolve, extname } from "node:path";

import { crearDb } from "./db-node.mjs";
import { crearStorage } from "./storage-node.mjs";
import { construir } from "../build/build-sqlite.mjs";
import * as hLogin from "../functions/api/login.js";
import * as hRegistro from "../functions/api/registro.js";
import * as hMe from "../functions/api/me.js";
import * as hPerfil from "../functions/api/perfil.js";
import * as hMisPedidos from "../functions/api/mis-pedidos.js";
import * as hAdmin from "../functions/api/admin.js";
import * as hPublish from "../functions/api/publish.js";
import * as hUpload from "../functions/api/upload.js";
import * as hSubir from "../functions/api/subir-personalizacion.js";
import * as hCotizaciones from "../functions/api/cotizaciones.js";
import * as hCheckout from "../functions/api/checkout.js";
import * as hCheckoutMp from "../functions/api/checkout-mp.js";
import * as hWebhook from "../functions/api/webhook.js";
import * as hWebhookMp from "../functions/api/webhook-mp.js";

const __dirname = dirname(fileURLToPath(import.meta.url));
const RAIZ = resolve(__dirname, "..");

function cargarEnv(archivo) {
  const out = {};
  if (!existsSync(archivo)) return out;
  for (const linea of readFileSync(archivo, "utf8").split(/\r?\n/)) {
    const m = linea.match(/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$/);
    if (m) out[m[1]] = m[2].trim().replace(/^["']|["']$/g, "");
  }
  return out;
}

const envArchivo = { ...cargarEnv(join(RAIZ, ".env")), ...cargarEnv(join(__dirname, ".env")), ...process.env };
const PORT = Number(envArchivo.PORT) || 3000;
const DB_PATH = resolve(RAIZ, envArchivo.DB_PATH || "db/taller.db");
const SITE_DIR = resolve(RAIZ, envArchivo.SITE_DIR || "site");
const UPLOAD_DIR = join(SITE_DIR, "img", "uploads");

const db = crearDb(DB_PATH);
const storage = crearStorage(UPLOAD_DIR);

const env = {
  DB: db,
  STORAGE: storage,
  JWT_SECRET: envArchivo.JWT_SECRET || "cambia-este-secreto-en-env",
  PUBLIC_URL: envArchivo.PUBLIC_URL || "",
  DEPLOY_HOOK_URL: envArchivo.DEPLOY_HOOK_URL || "",
  STRIPE_SECRET_KEY: envArchivo.STRIPE_SECRET_KEY || "",
  STRIPE_WEBHOOK_SECRET: envArchivo.STRIPE_WEBHOOK_SECRET || "",
  MERCADO_PAGO_ACCESS_TOKEN: envArchivo.MERCADO_PAGO_ACCESS_TOKEN || "",
  RESEND_API_KEY: envArchivo.RESEND_API_KEY || "",
  EMAIL_FROM: envArchivo.EMAIL_FROM || "Taller Creativo EK <onboarding@resend.dev>",
  PUBLICAR: async () => {
    const r = construir(DB_PATH, SITE_DIR);
    let deploy = null;
    if (env.DEPLOY_HOOK_URL) {
      try {
        const resp = await fetch(env.DEPLOY_HOOK_URL, { method: "POST", headers: { "content-type": "application/json" }, body: "{}" });
        deploy = resp.ok ? "despliegue iniciado" : "deploy hook respondió " + resp.status;
      } catch (e) { deploy = "deploy hook falló: " + e.message; }
    }
    return { ok: true, mensaje: "Catálogo regenerado", ...r, deploy };
  },
};

const RUTAS = {
  "POST /api/login": hLogin.onRequestPost,
  "POST /api/registro": hRegistro.onRequestPost,
  "GET /api/me": hMe.onRequest,
  "GET /api/mis-pedidos": hMisPedidos.onRequest,
  "POST /api/perfil": hPerfil.onRequestPost,
  "POST /api/admin": hAdmin.onRequestPost,
  "POST /api/publish": hPublish.onRequestPost,
  "POST /api/upload": hUpload.onRequestPost,
  "POST /api/subir-personalizacion": hSubir.onRequestPost,
  "POST /api/cotizaciones": hCotizaciones.onRequestPost,
  "POST /api/checkout": hCheckout.onRequestPost,
  "POST /api/checkout-mp": hCheckoutMp.onRequestPost,
  "POST /api/webhook": hWebhook.onRequestPost,
  "POST /api/webhook-mp": hWebhookMp.onRequestPost,
};

const MIME = {
  ".html": "text/html; charset=utf-8", ".css": "text/css; charset=utf-8", ".js": "text/javascript; charset=utf-8",
  ".mjs": "text/javascript; charset=utf-8", ".json": "application/json; charset=utf-8", ".png": "image/png",
  ".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".webp": "image/webp", ".gif": "image/gif", ".svg": "image/svg+xml",
  ".ico": "image/x-icon", ".avif": "image/avif", ".txt": "text/plain; charset=utf-8", ".xml": "application/xml; charset=utf-8",
  ".webmanifest": "application/manifest+json", ".woff": "font/woff", ".woff2": "font/woff2", ".ttf": "font/ttf",
  ".pdf": "application/pdf", ".map": "application/json",
};

function leerCuerpo(req) {
  return new Promise((resolveBody, reject) => {
    const partes = [];
    req.on("data", (c) => partes.push(c));
    req.on("end", () => resolveBody(Buffer.concat(partes)));
    req.on("error", reject);
  });
}

async function enviarWeb(res, response) {
  res.statusCode = response.status;
  response.headers.forEach((v, k) => res.setHeader(k, v));
  const buf = Buffer.from(await response.arrayBuffer());
  res.end(buf);
}

async function servirEstatico(req, res, pathname) {
  let rel = decodeURIComponent(pathname);
  if (rel === "/") rel = "/index.html";
  const base = resolve(SITE_DIR);
  let full = resolve(base, "." + rel);
  if (!full.startsWith(base)) { res.statusCode = 403; return res.end("Prohibido"); }
  if (existsSync(full) && statSync(full).isDirectory()) {
    if (!pathname.endsWith("/")) { res.statusCode = 301; res.setHeader("location", pathname + "/"); return res.end(); }
    full = join(full, "index.html");
  } else if (!extname(full)) {
    if (existsSync(full + ".html")) full += ".html";
    else if (existsSync(full) && statSync(full).isDirectory()) full = join(full, "index.html");
    else full += ".html";
  }
  try {
    const data = await readFile(full);
    res.statusCode = 200;
    res.setHeader("content-type", MIME[extname(full).toLowerCase()] || "application/octet-stream");
    res.setHeader("cache-control", full.includes("\\assets\\") || full.includes("/assets/") ? "public, max-age=300" : "no-cache");
    res.end(data);
  } catch (e) {
    try {
      const data404 = await readFile(join(SITE_DIR, "404.html"));
      res.statusCode = 404;
      res.setHeader("content-type", "text/html; charset=utf-8");
      res.end(data404);
    } catch (e2) {
      res.statusCode = 404;
      res.setHeader("content-type", "text/plain; charset=utf-8");
      res.end("No encontrado");
    }
  }
}

const server = http.createServer(async (req, res) => {
  try {
    if (req.method === "OPTIONS") {
      res.statusCode = 204;
      res.setHeader("Access-Control-Allow-Origin", "*");
      res.setHeader("Access-Control-Allow-Headers", "authorization, content-type");
      res.setHeader("Access-Control-Allow-Methods", "GET, POST, PATCH, DELETE, OPTIONS");
      return res.end();
    }

    const url = new URL(req.url, "http://" + (req.headers.host || "localhost"));
    const rawPathname = url.pathname;
    const pathname = rawPathname.replace(/\/+$/, "") || "/";

    const handler = RUTAS[req.method + " " + pathname];
    if (handler) {
      const body = ["GET", "HEAD"].includes(req.method) ? undefined : await leerCuerpo(req);
      const headers = new Headers();
      for (const [k, v] of Object.entries(req.headers)) {
        if (v === undefined) continue;
        headers.set(k, Array.isArray(v) ? v.join(", ") : v);
      }
      const request = new Request(url.toString(), { method: req.method, headers, body });
      const response = await handler({ request, env });
      return enviarWeb(res, response);
    }

    if (pathname.startsWith("/api/")) {
      res.statusCode = 404;
      res.setHeader("content-type", "application/json; charset=utf-8");
      return res.end(JSON.stringify({ ok: false, error: "Ruta no encontrada" }));
    }

    if (req.method === "GET" || req.method === "HEAD") return servirEstatico(req, res, rawPathname);
    res.statusCode = 405; res.end("Método no permitido");
  } catch (e) {
    console.error("Error:", e);
    res.statusCode = 500;
    res.setHeader("content-type", "application/json; charset=utf-8");
    res.end(JSON.stringify({ ok: false, error: e.message }));
  }
});

server.listen(PORT, () => {
  console.log(`Taller Creativo EK (SQLite) en http://localhost:${PORT}`);
  console.log(`DB: ${DB_PATH}`);
  console.log(`Sitio: ${SITE_DIR}`);
});
