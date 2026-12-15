// ============================================================================
//  TALLER CREATIVO EK · Puente REST compatible con PostgREST sobre SQLite/D1
//  Propiedad de Taller Creativo EK · diciembre de 2026
//  Desarrollado por Luis Alan Álvarez Ramírez
// ----------------------------------------------------------------------------
//  Los endpoints del proyecto hablan con rutas tipo:
//    GET    /rest/v1/Producto?select=*&order=nombre.asc
//    POST   /rest/v1/Producto            { ... }
//    PATCH  /rest/v1/Producto?id=eq.123  { ... }
//    DELETE /rest/v1/Producto?id=eq.123
//    POST   /rest/v1/rpc/ek_login        { p_email, p_password }
//  Este módulo traduce esas llamadas a SQL sobre SQLite (Node) o D1 (Cloudflare).
// ============================================================================
import { TABLAS, EMBEBIDOS, tablaExiste, columnaExiste, normalizarFila, serializarFila } from "./columns.mjs";
import { hashPassword, verifyPassword, uuid } from "./auth.mjs";

function dbDe(env) {
  return env && (env.DB || env.db);
}

async function todos(db, sql, params = []) {
  const r = await db.prepare(sql).bind(...params).all();
  return (r && r.results) || [];
}
async function uno(db, sql, params = []) {
  const rows = await todos(db, sql, params);
  return rows[0] || null;
}

const RESERVADOS = new Set(["select", "order", "limit", "offset"]);

function dividirComas(texto) {
  const out = [];
  let nivel = 0, actual = "";
  for (const ch of String(texto)) {
    if (ch === "(") nivel++;
    if (ch === ")") nivel--;
    if (ch === "," && nivel === 0) { out.push(actual.trim()); actual = ""; }
    else actual += ch;
  }
  if (actual.trim()) out.push(actual.trim());
  return out;
}

function parsearSelect(select, tabla) {
  const cols = [];
  const embebidos = [];
  if (!select || !String(select).trim() || String(select).trim() === "*") {
    return { cols: [...TABLAS[tabla]], embebidos };
  }
  for (const token of dividirComas(select)) {
    const m = token.match(/^([A-Za-z_][A-Za-z0-9_]*)\((.+)\)$/);
    if (m) {
      embebidos.push({ tabla: m[1], cols: m[2].split(",").map((s) => s.trim()).filter(Boolean) });
    } else if (token === "*") {
      cols.push(...TABLAS[tabla]);
    } else {
      if (!columnaExiste(tabla, token)) throw new Error("column " + token + " does not exist");
      cols.push(token);
    }
  }
  if (!cols.length) cols.push(...TABLAS[tabla]);
  return { cols: [...new Set(cols)], embebidos };
}

function parsearFiltros(tabla, entradas) {
  const filtros = [];
  for (const [k, v] of entradas) {
    if (RESERVADOS.has(k)) continue;
    if (!columnaExiste(tabla, k)) throw new Error("column " + k + " does not exist");
    if (v === "is.null") { filtros.push({ col: k, op: "IS NULL", val: null }); continue; }
    if (v.startsWith("eq.")) { filtros.push({ col: k, op: "=", val: v.slice(3) }); continue; }
    if (v.startsWith("neq.")) { filtros.push({ col: k, op: "!=", val: v.slice(4) }); continue; }
    if (v.startsWith("in.(") && v.endsWith(")")) {
      const vals = v.slice(4, -1).split(",").map((s) => s.trim()).filter((s) => s !== "");
      filtros.push({ col: k, op: "IN", val: vals });
      continue;
    }
    throw new Error("operador no soportado: " + v);
  }
  return filtros;
}

function construirWhere(filtros, params) {
  const partes = [];
  for (const f of filtros) {
    if (f.op === "IS NULL") { partes.push(`"${f.col}" IS NULL`); continue; }
    if (f.op === "IN") {
      if (!f.val.length) { partes.push("0"); continue; }
      partes.push(`"${f.col}" IN (${f.val.map(() => "?").join(",")})`);
      params.push(...f.val);
      continue;
    }
    partes.push(`"${f.col}" ${f.op} ?`);
    params.push(f.val);
  }
  return partes.length ? " WHERE " + partes.join(" AND ") : "";
}

function valorFiltro(tabla, col, v) {
  // Los booleanos se comparan como 0/1 en SQLite
  if (v === "true" || v === "false") {
    const esBool = (TABLAS_BOOL[tabla] || []).includes(col);
    if (esBool) return v === "true" ? 1 : 0;
  }
  return v;
}

export const TABLAS_BOOL = {
  Usuario: ["activo"], Categoria: ["activo", "esPrincipal", "enNav", "enSidebar"], Subcategoria: ["activo"],
  Producto: ["destacado", "activo", "nuevo", "liquidacion", "personalizable"], Resena: ["aprobada"],
  Banner: ["chipMostrar", "offMostrar", "trustMostrar", "activo"], Cupon: ["activo"],
};

function normalizarFiltros(tabla, filtros) {
  return filtros.map((f) => {
    if (f.op === "IN") return { ...f, val: f.val.map((x) => valorFiltro(tabla, f.col, x)) };
    return { ...f, val: valorFiltro(tabla, f.col, f.val) };
  });
}

async function insertar(db, tabla, objeto) {
  const fila = serializarFila(tabla, objeto);
  if (TABLAS[tabla].includes("id") && !fila.id) fila.id = uuid();
  if (TABLAS[tabla].includes("creadoEn") && !fila.creadoEn) fila.creadoEn = new Date().toISOString();
  if (TABLAS[tabla].includes("actualizadoEn") && !fila.actualizadoEn) fila.actualizadoEn = new Date().toISOString();
  const cols = Object.keys(fila).filter((c) => columnaExiste(tabla, c));
  if (!cols.length) throw new Error("Sin columnas válidas para insertar");
  const sql = `INSERT INTO "${tabla}" (${cols.map((c) => `"${c}"`).join(",")}) VALUES (${cols.map(() => "?").join(",")})`;
  await db.prepare(sql).bind(...cols.map((c) => fila[c] === undefined ? null : fila[c])).run();
  if (fila.id) {
    const rows = await todos(db, `SELECT * FROM "${tabla}" WHERE "id" = ?`, [fila.id]);
    return normalizarFila(tabla, rows[0] || fila);
  }
  return normalizarFila(tabla, fila);
}

async function armarEmbebidos(db, tabla, filas, embebidos) {
  for (const e of embebidos) {
    const rel = EMBEBIDOS[tabla] && EMBEBIDOS[tabla][e.tabla];
    if (!rel || !tablaExiste(e.tabla)) continue;
    for (const c of e.cols) {
      if (!columnaExiste(e.tabla, c)) throw new Error("column " + c + " does not exist");
    }
    const ids = [...new Set(filas.map((r) => r[rel.fk]).filter((x) => x !== null && x !== undefined && x !== ""))];
    if (!ids.length) { filas.forEach((r) => (r[e.tabla] = null)); continue; }
    const ph = ids.map(() => "?").join(",");
    const relRows = await todos(db, `SELECT ${e.cols.map((c) => `"${c}"`).join(",")}, "${rel.pk}" AS "__pk" FROM "${e.tabla}" WHERE "${rel.pk}" IN (${ph})`, ids);
    const mapa = {};
    for (const rr of relRows) {
      const pk = rr.__pk;
      delete rr.__pk;
      mapa[pk] = normalizarFila(e.tabla, rr);
    }
    filas.forEach((r) => { r[e.tabla] = mapa[r[rel.fk]] || null; });
  }
}

export async function rest(env, path, opts = {}) {
  const db = dbDe(env);
  if (!db) return { ok: false, status: 500, data: { message: "Base de datos no configurada" } };
  const method = String(opts.method || "GET").toUpperCase();
  const [ruta, query] = String(path || "").split("?");

  // ---- RPC ----
  if (ruta.startsWith("/rest/v1/rpc/")) {
    const nombre = ruta.slice("/rest/v1/rpc/".length);
    try {
      const data = await rpc(env, nombre, opts.body || {});
      return { ok: true, status: 200, data };
    } catch (e) {
      return { ok: false, status: e.status || 400, data: { message: e.message } };
    }
  }

  if (!ruta.startsWith("/rest/v1/")) return { ok: false, status: 400, data: { message: "Ruta inválida" } };
  const tabla = ruta.slice("/rest/v1/".length).split("/")[0];
  if (!tablaExiste(tabla)) return { ok: false, status: 404, data: { message: "Tabla no permitida: " + tabla } };

  try {
    const entradas = [...new URLSearchParams(query || "").entries()];
    const params = new URLSearchParams(query || "");
    const { cols, embebidos } = parsearSelect(params.get("select"), tabla);
    let filtros = parsearFiltros(tabla, entradas);
    filtros = normalizarFiltros(tabla, filtros);

    // orden
    let orderSql = "";
    const order = params.get("order");
    if (order) {
      const partes = order.split(",").map((p) => p.trim()).filter(Boolean);
      const orden = [];
      for (const p of partes) {
        const [col, dir] = p.split(".");
        if (!columnaExiste(tabla, col)) throw new Error("column " + col + " does not exist");
        orden.push(`"${col}" ${(dir || "asc").toLowerCase() === "desc" ? "DESC" : "ASC"}`);
      }
      orderSql = " ORDER BY " + orden.join(",");
    }
    let limitSql = "";
    const limit = params.get("limit");
    if (limit && /^\d+$/.test(limit)) limitSql = " LIMIT " + limit;

    if (method === "GET") {
      const whereParams = [];
      const where = construirWhere(filtros, whereParams);
      const sql = `SELECT ${cols.map((c) => `"${c}"`).join(",")} FROM "${tabla}"${where}${orderSql}${limitSql}`;
      let filas = await todos(db, sql, whereParams);
      filas = filas.map((r) => normalizarFila(tabla, r));
      await armarEmbebidos(db, tabla, filas, embebidos);
      return { ok: true, status: 200, data: filas };
    }

    if (method === "POST") {
      const cuerpos = Array.isArray(opts.body) ? opts.body : [opts.body || {}];
      const creados = [];
      for (const c of cuerpos) creados.push(await insertar(db, tabla, c));
      return { ok: true, status: 201, data: creados };
    }

    if (method === "PATCH") {
      const fila = serializarFila(tabla, opts.body || {});
      if (TABLAS[tabla].includes("actualizadoEn") && !fila.actualizadoEn) fila.actualizadoEn = new Date().toISOString();
      const colsUpd = Object.keys(fila).filter((c) => columnaExiste(tabla, c) && c !== "id");
      if (!colsUpd.length) return { ok: true, status: 200, data: [] };
      const whereParams = [];
      const where = construirWhere(filtros, whereParams);
      const sql = `UPDATE "${tabla}" SET ${colsUpd.map((c) => `"${c}" = ?`).join(", ")}${where}`;
      await db.prepare(sql).bind(...colsUpd.map((c) => fila[c] === undefined ? null : fila[c]), ...whereParams).run();
      const selParams = [];
      const where2 = construirWhere(filtros, selParams);
      let filas = await todos(db, `SELECT ${cols.map((c) => `"${c}"`).join(",")} FROM "${tabla}"${where2}${orderSql}${limitSql}`, selParams);
      filas = filas.map((r) => normalizarFila(tabla, r));
      await armarEmbebidos(db, tabla, filas, embebidos);
      return { ok: true, status: 200, data: filas };
    }

    if (method === "DELETE") {
      const selParams = [];
      const where = construirWhere(filtros, selParams);
      let previas = await todos(db, `SELECT ${cols.map((c) => `"${c}"`).join(",")} FROM "${tabla}"${where}${orderSql}${limitSql}`, selParams);
      previas = previas.map((r) => normalizarFila(tabla, r));
      const delParams = [];
      const whereDel = construirWhere(filtros, delParams);
      await db.prepare(`DELETE FROM "${tabla}"${whereDel}`).bind(...delParams).run();
      return { ok: true, status: 200, data: previas };
    }

    return { ok: false, status: 405, data: { message: "Método no soportado" } };
  } catch (e) {
    return { ok: false, status: 400, data: { message: e.message } };
  }
}

// ============================================================================
//  RPC equivalentes a las funciones SQL de Supabase
// ============================================================================
async function rpc(env, nombre, b) {
  const db = dbDe(env);
  const error = (msg, status = 400) => Object.assign(new Error(msg), { status });

  if (nombre === "ek_login") {
    const email = String(b.p_email || "").trim().toLowerCase();
    const u = await uno(db, 'SELECT * FROM "Usuario" WHERE lower("email") = lower(?) LIMIT 1', [email]);
    if (!u || !u.activo) return { ok: false };
    const valida = await verifyPassword(String(b.p_password || ""), u.contrasena);
    if (!valida) return { ok: false };
    return { ok: true, id: u.id, nombre: u.nombre, email: u.email, rol: u.rol, telefono: u.telefono };
  }

  if (nombre === "ek_registrar_cliente") {
    const email = String(b.p_email || "").trim().toLowerCase();
    const existe = await uno(db, 'SELECT "id" FROM "Usuario" WHERE lower("email") = lower(?) LIMIT 1', [email]);
    if (existe) return { ok: false, error: "Ya existe una cuenta con ese correo" };
    const id = uuid();
    const hash = await hashPassword(String(b.p_password || ""));
    await db.prepare('INSERT INTO "Usuario" ("id","nombre","email","contrasena","rol","telefono","activo","creadoEn") VALUES (?,?,?,?,?,?,?,?)')
      .bind(id, String(b.p_nombre || ""), email, hash, "CLIENTE", b.p_telefono || null, 1, new Date().toISOString()).run();
    return { ok: true, id, nombre: b.p_nombre, email, rol: "CLIENTE", telefono: b.p_telefono || null };
  }

  if (nombre === "ek_actualizar_perfil") {
    const u = await uno(db, 'SELECT * FROM "Usuario" WHERE "id" = ? LIMIT 1', [b.p_id]);
    if (!u) return { ok: false, error: "Usuario no encontrado" };
    const nombre = b.p_nombre !== undefined && b.p_nombre !== "" ? String(b.p_nombre) : u.nombre;
    const telefono = b.p_telefono !== undefined ? (b.p_telefono || null) : u.telefono;
    const hash = b.p_password ? await hashPassword(String(b.p_password)) : u.contrasena;
    await db.prepare('UPDATE "Usuario" SET "nombre" = ?, "telefono" = ?, "contrasena" = ? WHERE "id" = ?')
      .bind(nombre, telefono, hash, u.id).run();
    return { ok: true, nombre, telefono };
  }

  if (nombre === "ek_upsert_usuario") {
    const email = String(b.p_email || "").trim().toLowerCase();
    if (!email) throw error("Correo inválido");
    const existe = await uno(db, 'SELECT * FROM "Usuario" WHERE lower("email") = lower(?) LIMIT 1', [email]);
    const rol = b.p_rol || "CLIENTE";
    const activo = (b.p_activo === true || b.p_activo === 1 || b.p_activo === "1" || b.p_activo === "true") ? 1 : 0;
    if (existe) {
      const hash = b.p_password ? await hashPassword(String(b.p_password)) : existe.contrasena;
      await db.prepare('UPDATE "Usuario" SET "nombre" = ?, "rol" = ?, "telefono" = ?, "activo" = ?, "contrasena" = ? WHERE "id" = ?')
        .bind(String(b.p_nombre || existe.nombre), rol, b.p_telefono || null, activo, hash, existe.id).run();
      return { ok: true, id: existe.id };
    }
    const id = b.p_id || uuid();
    const hash = b.p_password ? await hashPassword(String(b.p_password)) : "";
    await db.prepare('INSERT INTO "Usuario" ("id","nombre","email","contrasena","rol","telefono","activo","creadoEn") VALUES (?,?,?,?,?,?,?,?)')
      .bind(id, String(b.p_nombre || ""), email, hash, rol, b.p_telefono || null, activo, new Date().toISOString()).run();
    return { ok: true, id };
  }

  throw error("Función no permitida: " + nombre, 403);
}
