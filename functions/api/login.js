/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// POST /api/login  →  verifica credenciales (PBKDF2 o bcrypt) y firma JWT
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

  const email = String(body.email || "").trim().toLowerCase();
  const password = String(body.password || "");
  if (!email || !password) {
    return cors(json({ ok: false, error: "Escribe correo y contraseña" }, 400));
  }

  const r = await rest(env, "/rest/v1/rpc/ek_login", {
    method: "POST",
    body: { p_email: email, p_password: password },
  });
  const data = Array.isArray(r.data) ? r.data[0] : r.data;
  if (!r.ok || !data || data.ok !== true) {
    return cors(json({ ok: false, error: "Correo o contraseña incorrectos" }, 401));
  }

  // Si las cuentas de clientes están deshabilitadas, solo entra el administrador.
  try {
    const confRes = await rest(env, "/rest/v1/Configuracion?clave=eq.loginDeshabilitado&select=valor");
    const confRows = confRes.ok ? confRes.data : [];
    if (confRows && confRows[0] && confRows[0].valor === "true" && data.rol !== "ADMINISTRADOR") {
      return cors(json({ ok: false, error: "El acceso a cuentas está deshabilitado por ahora" }, 403));
    }
  } catch (e) { /* si no se puede leer la configuración, se permite el acceso */ }

  const token = await signJwt(
    { sub: data.id, email: data.email, nombre: data.nombre, rol: data.rol },
    env.JWT_SECRET
  );

  return cors(json({
    ok: true,
    token,
    usuario: { id: data.id, nombre: data.nombre, email: data.email, rol: data.rol, telefono: data.telefono || null },
  }));
}
