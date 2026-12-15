/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// POST /api/registro  →  crea una cuenta de CLIENTE
import { json, cors, signJwt } from "../_lib/auth.mjs";
import { rest } from "../_lib/db.mjs";

export async function onRequestPost(context) {
  const env = context.env;
  let body;
  try {
    body = await context.request.json();
  } catch (e) {
    return cors(json({ ok: false, error: "JSON inválido" }, 400));
  }

  const nombre = String(body.nombre || "").trim();
  const email = String(body.email || "").trim().toLowerCase();
  const telefono = String(body.telefono || "").trim() || null;
  const password = String(body.password || "");

  // Honeypot anti-spam: campo oculto que solo los bots rellenan
  if (body.website && String(body.website).length) return cors(json({ ok: false, error: "Solicitud rechazada" }, 400));

  // Si el registro de clientes está deshabilitado, rechazar.
  try {
    const confRes = await rest(env, "/rest/v1/Configuracion?clave=eq.loginDeshabilitado&select=valor");
    const confRows = confRes.ok ? confRes.data : [];
    if (confRows && confRows[0] && confRows[0].valor === "true") {
      return cors(json({ ok: false, error: "El registro está deshabilitado por ahora" }, 403));
    }
  } catch (e) { /* continúa si no se puede leer la configuración */ }

  if (!nombre) return cors(json({ ok: false, error: "Escribe tu nombre" }, 400));
  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) return cors(json({ ok: false, error: "Correo inválido" }, 400));
  if (password.length < 6) return cors(json({ ok: false, error: "La contraseña debe tener al menos 6 caracteres" }, 400));

  const r = await rest(env, "/rest/v1/rpc/ek_registrar_cliente", {
    method: "POST",
    body: { p_nombre: nombre, p_email: email, p_telefono: telefono, p_password: password },
  });
  const data = Array.isArray(r.data) ? r.data[0] : r.data;
  if (!r.ok || !data || data.ok !== true) {
    return cors(json({ ok: false, error: (data && data.error) || "No se pudo crear la cuenta" }, 400));
  }

  const usuario = { id: data.id, nombre: data.nombre, email: data.email, rol: data.rol, telefono: data.telefono || null };
  const token = await signJwt({ sub: data.id, email: data.email, nombre: data.nombre, rol: data.rol }, env.JWT_SECRET);

  return cors(json({ ok: true, token, usuario }));
}
