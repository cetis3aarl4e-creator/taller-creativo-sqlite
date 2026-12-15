/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// Prueba de humo del backend Node/SQLite. Uso: node build/prueba-node.mjs
const BASE = process.env.PRUEBA_URL || "http://localhost:3000";

async function j(method, url, body, token) {
  const headers = {};
  if (body !== undefined) headers["content-type"] = "application/json";
  if (token) headers.authorization = "Bearer " + token;
  const res = await fetch(BASE + url, { method, headers, body: body !== undefined ? JSON.stringify(body) : undefined });
  const txt = await res.text();
  let data; try { data = JSON.parse(txt); } catch (e) { data = txt; }
  return { status: res.status, data };
}

let fallos = 0;
function ok(cond, msg) { console.log((cond ? "  ✔ " : "  ✘ ") + msg); if (!cond) fallos++; }

async function main() {
  console.log("== Estático ==");
  const home = await fetch(BASE + "/");
  const html = await home.text();
  ok(home.status === 200 && /Taller Creativo/i.test(html), "GET / sirve index.html");
  const dataJs = await fetch(BASE + "/assets/ek-data.js");
  ok(dataJs.status === 200, "GET /assets/ek-data.js");

  console.log("== Auth ==");
  const me0 = await j("GET", "/api/me");
  ok(me0.status === 401, "GET /api/me sin token = 401");
  const login = await j("POST", "/api/login", { email: "admin@ek.com", password: "admin123" });
  ok(login.status === 200 && login.data.ok && login.data.token, "login admin");
  const token = login.data.token;
  if (!token) { console.log("Sin token, se detiene la prueba."); process.exit(1); }
  const me1 = await j("GET", "/api/me", undefined, token);
  ok(me1.status === 200 && me1.data.usuario.rol === "ADMINISTRADOR", "GET /api/me con token");

  console.log("== Panel (proxy) ==");
  const prods = await j("POST", "/api/admin", { method: "GET", url: "/rest/v1/Producto?select=id,nombre&limit=2" }, token);
  ok(prods.status === 200 && prods.data.ok && prods.data.data.length === 2, "GET Producto limit 2");
  const resenas = await j("POST", "/api/admin", { method: "GET", url: "/rest/v1/Resena?select=*,Producto(nombre)&limit=2" }, token);
  ok(resenas.status === 200 && resenas.data.ok && resenas.data.data[0] && resenas.data.data[0].Producto, "select embebido Producto(nombre)");
  const pagina = await j("POST", "/api/admin", { method: "GET", url: "/rest/v1/Pagina?slug=eq.inicio&select=*" }, token);
  ok(pagina.status === 200 && pagina.data.ok, "GET Pagina");
  const usuarios = await j("POST", "/api/admin", { method: "GET", url: "/rest/v1/Usuario?select=id,nombre,email,rol,activo&order=creadoEn.desc" }, token);
  ok(usuarios.status === 200 && usuarios.data.data.length >= 4, "GET Usuario (lista)");
  const conf = await j("POST", "/api/admin", { method: "GET", url: "/rest/v1/Configuracion?select=clave,valor" }, token);
  ok(conf.status === 200 && conf.data.data.length > 40, "GET Configuracion");

  console.log("== Cotizaciones (alta y borrado) ==");
  const cot = await j("POST", "/api/cotizaciones", { nombre: "Prueba Automática", descripcion: "Prueba de humo del backend SQLite", telefono: "5555555555" });
  ok(cot.status === 200 && cot.data.ok && cot.data.id, "POST /api/cotizaciones");
  const cotId = cot.data.id;
  const delCot = await j("POST", "/api/admin", { method: "DELETE", url: "/rest/v1/Cotizacion?id=eq." + cotId }, token);
  ok(delCot.status === 200 && delCot.data.ok, "DELETE cotización de prueba");

  console.log("== Imágenes ==");
  const png1x1 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9Y9Z1ZcAAAAASUVORK5CYII=";
  const up = await j("POST", "/api/upload", { base64: "data:image/png;base64," + png1x1, nombre: "prueba.png", tipo: "pruebas" }, token);
  ok(up.status === 200 && up.data.ok && /^\/img\/uploads\//.test(up.data.url), "POST /api/upload");
  if (up.status === 200 && up.data.url) {
    const img = await fetch(BASE + up.data.url);
    ok(img.status === 200, "GET " + up.data.url);
    const fs = await import("node:fs/promises");
    const path = new URL("..", import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, "$1");
    try { await fs.unlink(await fs.realpath(new URL("../site" + up.data.url, import.meta.url))); } catch (e) {}
  }

  console.log("== Publicar ==");
  const pub = await j("POST", "/api/publish", {}, token);
  ok(pub.status === 200 && pub.data.ok, "POST /api/publish regenera estáticos");

  console.log("== Panel: alta/edición/borrado de producto ==");
  const slugPrueba = "prueba-sqlite-" + Date.now();
  const nuevo = await j("POST", "/api/admin", { method: "POST", url: "/rest/v1/Producto", body: { nombre: "Producto de prueba", slug: slugPrueba, descripcion: "Prueba", precioMinorista: 12.5, colores: ["Rojo", "Azul"], tallas: ["Chica"], imagenes: ["/img/uploads/x.png"] } }, token);
  const pid = nuevo.data && nuevo.data.ok && nuevo.data.data[0] && nuevo.data.data[0].id;
  ok(!!pid, "POST Producto (admin)");
  const leido = await j("POST", "/api/admin", { method: "GET", url: "/rest/v1/Producto?slug=eq." + slugPrueba + "&select=*" }, token);
  ok(leido.data.ok && Array.isArray(leido.data.data[0].colores) && leido.data.data[0].colores.length === 2, "lee colores como arreglo");
  const patch = await j("POST", "/api/admin", { method: "PATCH", url: "/rest/v1/Producto?id=eq." + pid, body: { precioMinorista: 15 } }, token);
  ok(patch.data.ok, "PATCH Producto");
  const del = await j("POST", "/api/admin", { method: "DELETE", url: "/rest/v1/Producto?id=eq." + pid }, token);
  ok(del.data.ok, "DELETE Producto");

  console.log("== Usuario nuevo (RPC) y login ==");
  const emailPrueba = "prueba" + Date.now() + "@ek.com";
  const ups = await j("POST", "/api/admin", { method: "POST", url: "/rpc/ek_upsert_usuario", body: { p_id: null, p_nombre: "Usuario Prueba", p_email: emailPrueba, p_password: "prueba123", p_rol: "CLIENTE", p_telefono: "555", p_activo: true } }, token);
  ok(ups.data.ok && ups.data.data.id, "RPC ek_upsert_usuario");
  const uid = ups.data.ok && ups.data.data.id;
  // Los clientes están deshabilitados por configuración: se habilita un momento para probar el login.
  const cfg = await j("POST", "/api/admin", { method: "GET", url: "/rest/v1/Configuracion?clave=eq.loginDeshabilitado&select=id,valor" }, token);
  const cfgId = cfg.data.ok && cfg.data.data[0] && cfg.data.data[0].id;
  if (cfgId) await j("POST", "/api/admin", { method: "PATCH", url: "/rest/v1/Configuracion?id=eq." + cfgId, body: { valor: "false" } }, token);
  const loginPrueba = await j("POST", "/api/login", { email: emailPrueba, password: "prueba123" });
  ok(loginPrueba.status === 200 && loginPrueba.data.ok, "login del usuario nuevo (PBKDF2)");
  if (cfgId) await j("POST", "/api/admin", { method: "PATCH", url: "/rest/v1/Configuracion?id=eq." + cfgId, body: { valor: "true" } }, token);
  if (uid) {
    const delU = await j("POST", "/api/admin", { method: "DELETE", url: "/rest/v1/Usuario?id=eq." + uid }, token);
    ok(delU.data.ok, "DELETE usuario de prueba");
  }

  console.log("\n" + (fallos ? "FALLOS: " + fallos : "TODO OK"));
  process.exit(fallos ? 1 : 0);
}
main().catch((e) => { console.error(e); process.exit(1); });
