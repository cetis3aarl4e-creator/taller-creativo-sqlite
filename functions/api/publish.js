/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// POST /api/publish  →  regenera los archivos estáticos (Node/PHP) o dispara el Deploy Hook (Cloudflare)
import { json, cors, verifyJwt, tokenDe } from "../_lib/auth.mjs";

export async function onRequestPost(context) {
  const env = context.env;
  const payload = await verifyJwt(tokenDe(context.request), env.JWT_SECRET);
  if (!payload) return cors(json({ ok: false, error: "No autorizado" }, 401));
  if (payload.rol !== "ADMINISTRADOR") {
    return cors(json({ ok: false, error: "No tienes permisos de administrador" }, 403));
  }

  // Node/PHP: regenera los assets localmente desde la base.
  if (typeof env.PUBLICAR === "function") {
    try {
      const r = await env.PUBLICAR();
      return cors(json(r || { ok: true, mensaje: "Catálogo regenerado" }));
    } catch (e) {
      return cors(json({ ok: false, error: "No se pudo regenerar: " + e.message }, 500));
    }
  }

  // Cloudflare: el build del proyecto regenera los assets desde D1; aquí se dispara el redeploy.
  if (!env.DEPLOY_HOOK_URL) {
    return cors(json({ ok: false, error: "Sin Deploy Hook configurado. En local ejecuta: node build/build-sqlite.mjs" }, 200));
  }

  try {
    const res = await fetch(env.DEPLOY_HOOK_URL, { method: "POST", headers: { "content-type": "application/json" }, body: "{}" });
    if (!res.ok) {
      return cors(json({ ok: false, error: "Cloudflare respondió " + res.status }, res.status));
    }
    return cors(json({ ok: true, mensaje: "Despliegue iniciado" }));
  } catch (e) {
    return cors(json({ ok: false, error: "No se pudo disparar el despliegue: " + e.message }, 500));
  }
}
