/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// POST /api/upload  →  sube una imagen (R2 en Cloudflare, carpeta local en Node/PHP)
// Solo administradores. Recibe { base64, nombre, tipo } y devuelve la URL pública.
import { json, cors, verifyJwt, tokenDe } from "../_lib/auth.mjs";
import { guardarImagen } from "../_lib/storage.mjs";

export async function onRequestPost(context) {
  const env = context.env;
  const payload = await verifyJwt(tokenDe(context.request), env.JWT_SECRET);
  if (!payload) return cors(json({ ok: false, error: "No autorizado" }, 401));
  if (payload.rol !== "ADMINISTRADOR") {
    return cors(json({ ok: false, error: "No tienes permisos de administrador" }, 403));
  }

  let body;
  try {
    body = await context.request.json();
  } catch (e) {
    return cors(json({ ok: false, error: "JSON inválido" }, 400));
  }

  const base64 = body.base64;
  const nombre = String(body.nombre || "imagen.jpg");
  const tipo = String(body.tipo || "productos").replace(/[^a-zA-Z0-9_-]/g, "");
  if (!base64) return cors(json({ ok: false, error: "Falta la imagen (base64)" }, 400));

  const m = base64.match(/^data:([^;]+);base64,/);
  const mime = m ? m[1] : "image/png";
  const ext = ({ "image/png": "png", "image/jpeg": "jpg", "image/webp": "webp", "image/gif": "gif", "image/avif": "avif" })[mime];
  if (!ext) {
    if (mime === "image/heic" || mime === "image/heif") {
      return cors(json({ ok: false, error: "Las fotos de iPhone vienen en formato HEIC y el navegador no las muestra. Conviértela a JPG o PNG (o en el iPhone activa Ajustes > Cámara > Formato > Más compatible)." }, 400));
    }
    return cors(json({ ok: false, error: "Tipo de imagen no permitido (solo PNG, JPG, WebP, GIF o AVIF)" }, 400));
  }

  const limpio = base64.replace(/^data:[^;]+;base64,/, "");
  let bytes;
  try {
    bytes = Uint8Array.from(atob(limpio), function (c) { return c.charCodeAt(0); });
  } catch (e) {
    return cors(json({ ok: false, error: "Base64 inválido" }, 400));
  }
  if (!bytes.length) return cors(json({ ok: false, error: "Imagen vacía" }, 400));
  if (bytes.length > 5 * 1024 * 1024) return cors(json({ ok: false, error: "Imagen demasiado grande (máx. 5 MB)" }, 400));

  const base = nombre.replace(/\.[^.]+$/, "").replace(/[^a-zA-Z0-9._-]/g, "-");
  const path = tipo + "/" + Date.now() + "-" + base + "." + ext;

  try {
    const url = await guardarImagen(env, path, bytes, mime);
    return cors(json({ ok: true, url }));
  } catch (e) {
    return cors(json({ ok: false, error: "Error al subir: " + e.message }, 500));
  }
}
