/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// POST /api/admin  →  proxy protegido del panel administrativo (SQLite/D1)
// Solo administradores autenticados. Mantiene el mismo contrato que usaba Supabase/PostgREST.
import { json, cors, verifyJwt, tokenDe } from "../_lib/auth.mjs";
import { rest } from "../_lib/db.mjs";

const TABLAS_PERMITIDAS = new Set([
  "Usuario", "Categoria", "Subcategoria", "Producto", "Variante", "Resena", "Pedido",
  "DetallePedido", "Factura", "Cotizacion", "Articulo", "Banner", "Cupon", "Pagina", "Configuracion", "Auditoria",
  "_CategoriaToProducto", "_ProductoToSubcategoria", "_CategoriaToSubcategoria",
]);

const RPCS_PERMITIDAS = new Set(["ek_upsert_usuario"]);

async function registrarAuditoria(env, payload, accion, detalle) {
  if (!payload || !payload.sub) return;
  await rest(env, "/rest/v1/Auditoria", {
    method: "POST",
    body: { adminId: payload.sub, accion, detalle: String(detalle || "").slice(0, 500) },
  }).catch(function () {});
}

export async function onRequestPost(context) {
  const env = context.env;
  const payload = await verifyJwt(tokenDe(context.request), env.JWT_SECRET);
  if (!payload) return cors(json({ ok: false, error: "No autorizado" }, 401));
  if (payload.rol !== "ADMINISTRADOR") {
    return cors(json({ ok: false, error: "No tienes permisos de administrador" }, 403));
  }

  let req;
  try {
    req = await context.request.json();
  } catch (e) {
    return cors(json({ ok: false, error: "JSON inválido" }, 400));
  }

  const method = String(req.method || "GET").toUpperCase();
  const url = String(req.url || "");

  // RPC (funciones del backend, p.ej. ek_upsert_usuario)
  if (/^\/rpc\/[A-Za-z_][A-Za-z0-9_]*$/.test(url.split("?")[0])) {
    const rpc = url.split("?")[0].replace(/^\/rpc\//, "");
    if (!RPCS_PERMITIDAS.has(rpc)) {
      return cors(json({ ok: false, error: "Función no permitida: " + rpc }, 403));
    }
    const r = await rest(env, "/rest/v1/rpc/" + rpc, { method: "POST", body: req.body || {} });
    if (!r.ok) return cors(json({ ok: false, error: (r.data && r.data.message) || "Error en RPC" }, r.status));
    await registrarAuditoria(env, payload, "RPC " + rpc, JSON.stringify(req.body || {}));
    return cors(json({ ok: true, data: r.data }));
  }

  if (!/^\/rest\/v1\/[A-Za-z_]/.test(url)) {
    return cors(json({ ok: false, error: "Ruta inválida" }, 400));
  }

  const path = url.split("?")[0].replace(/^\/rest\/v1\//, "");
  const tabla = path.split("/")[0];
  if (!TABLAS_PERMITIDAS.has(tabla)) {
    return cors(json({ ok: false, error: "Tabla no permitida: " + tabla }, 403));
  }

  const r = await rest(env, url, {
    method,
    body: ["POST", "PATCH"].includes(method) && req.body !== undefined ? req.body : undefined,
  });

  if (!r.ok) {
    return cors(json({ ok: false, error: (r.data && r.data.message) || "Error de la base de datos", detalle: r.data }, r.status));
  }
  if (["POST", "PATCH", "DELETE"].includes(method)) {
    await registrarAuditoria(env, payload, method + " " + tabla, url);
  }
  return cors(json({ ok: true, data: r.data }));
}
