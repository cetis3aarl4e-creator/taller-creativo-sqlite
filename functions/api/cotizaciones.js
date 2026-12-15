/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// POST /api/cotizaciones  →  recibe una solicitud de cotización del público
// y la guarda en la tabla "Cotizacion". El panel la consulta vía /api/admin.
import { json, cors } from "../_lib/auth.mjs";
import { guardarImagen } from "../_lib/storage.mjs";
import { rest } from "../_lib/db.mjs";

const MIME_EXT = { "image/png": "png", "image/jpeg": "jpg", "image/webp": "webp", "image/gif": "gif" };

async function subirImagen(env, base64) {
  const m = (base64 || "").match(/^data:([^;]+);base64,/);
  const mime = m ? m[1] : null;
  if (!mime || !MIME_EXT[mime]) return null;

  const limpio = base64.replace(/^data:[^;]+;base64,/, "");
  let bytes;
  try {
    bytes = Uint8Array.from(atob(limpio), (c) => c.charCodeAt(0));
  } catch (e) {
    return null;
  }
  if (!bytes.length || bytes.length > 4 * 1024 * 1024) return null;

  const path = "cotizaciones/" + Date.now() + "." + MIME_EXT[mime];
  try {
    return await guardarImagen(env, path, bytes, mime);
  } catch (e) {
    return null;
  }
}

export async function onRequestPost(context) {
  const env = context.env;
  let body;
  try {
    body = await context.request.json();
  } catch (e) {
    return cors(json({ ok: false, error: "JSON inválido" }, 400));
  }

  const nombre = String(body.nombre || "").trim();
  const telefono = String(body.telefono || "").trim() || null;
  const email = String(body.email || "").trim().toLowerCase() || null;
  const producto = String(body.producto || "").trim() || null;
  const descripcion = String(body.descripcion || "").trim();
  const cantidad = String(body.cantidad || "").trim() || null;
  const materiales = String(body.materiales || "").trim() || null;
  const medidas = String(body.medidas || "").trim() || null;
  const fecha = String(body.fecha || "").trim() || null;

  if (body.website && String(body.website).length) return cors(json({ ok: false, error: "Solicitud rechazada" }, 400));

  if (!nombre) return cors(json({ ok: false, error: "Escribe tu nombre" }, 400));
  if (descripcion.length < 5) return cors(json({ ok: false, error: "Describe brevemente qué necesitas" }, 400));
  if (email && !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) return cors(json({ ok: false, error: "Correo inválido" }, 400));

  const imagen = await subirImagen(env, body.imagen);

  const r = await rest(env, "/rest/v1/Cotizacion", {
    method: "POST",
    body: { nombre, telefono, email, producto, descripcion, cantidad, materiales, medidas, fecha, imagen, estado: "PENDIENTE" },
  });
  if (!r.ok) return cors(json({ ok: false, error: (r.data && r.data.message) || "No se pudo guardar la cotización" }, r.status));
  return cors(json({ ok: true, id: Array.isArray(r.data) && r.data[0] ? r.data[0].id : null }));
}
