/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// ============================================================================
//  Exporta los datos actuales de Supabase a db/taller.db (SQLite).
//  Uso:  node build/exportar-supabase.mjs
//  Lee las credenciales de ../../../taller creativo esperimental/.env
// ============================================================================
import { readFileSync, writeFileSync, existsSync, rmSync, mkdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { pbkdf2Sync, randomBytes } from "node:crypto";
import { DatabaseSync } from "node:sqlite";

const __dirname = dirname(fileURLToPath(import.meta.url));
const RAIZ = join(__dirname, "..");

function cargarEnv(ruta) {
  if (!existsSync(ruta)) return {};
  const out = {};
  for (const linea of readFileSync(ruta, "utf8").split(/\r?\n/)) {
    const m = linea.match(/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$/);
    if (m) out[m[1]] = m[2].trim().replace(/^["']|["']$/g, "");
  }
  return out;
}

const env = cargarEnv(process.env.SUPABASE_ENV || join(RAIZ, "..", "..", "..", "taller creativo esperimental", ".env"));
const URL_SUPA = env.SUPABASE_URL || process.env.SUPABASE_URL;
const KEY_SUPA = env.SUPABASE_SERVICE_ROLE_KEY || process.env.SUPABASE_SERVICE_ROLE_KEY;
if (!URL_SUPA || !KEY_SUPA) {
  console.error("Falta SUPABASE_URL o SUPABASE_SERVICE_ROLE_KEY (en .env o variables de entorno).");
  process.exit(1);
}

// --- hash PBKDF2 con el MISMO formato que usa el backend ---
function hashPassword(password, iter = 10000) {
  const salt = randomBytes(16);
  const hash = pbkdf2Sync(String(password), salt, iter, 32, "sha256");
  return "pbkdf2$" + iter + "$" + salt.toString("hex") + "$" + hash.toString("hex");
}

// --- traer una tabla de Supabase con paginación ---
async function traer(tabla) {
  const out = [];
  const paso = 1000;
  for (let desde = 0; ; desde += paso) {
    const res = await fetch(`${URL_SUPA}/rest/v1/${tabla}?select=*&limit=${paso}&offset=${desde}`, {
      headers: { apikey: KEY_SUPA, Authorization: `Bearer ${KEY_SUPA}` },
    });
    if (!res.ok) throw new Error(`${tabla}: HTTP ${res.status} ${(await res.text()).slice(0, 200)}`);
    const lote = await res.json();
    out.push(...lote);
    if (lote.length < paso) break;
  }
  return out;
}

// --- limpiar URLs de Supabase Storage (se re-suben desde el panel) ---
const RE_SUPA = /https?:\/\/[^"'\s]*supabase\.co\/storage\/v1\/[^"'\s]*/gi;
function limpiarValor(v) {
  if (typeof v === "string") return v.replace(RE_SUPA, "").trim();
  if (Array.isArray(v)) return v.map(limpiarValor).filter((x) => x !== "" && x !== null && x !== undefined);
  if (v && typeof v === "object") {
    const o = {};
    for (const k of Object.keys(v)) o[k] = limpiarValor(v[k]);
    return o;
  }
  return v;
}
function limpiarFila(row) {
  const o = {};
  for (const k of Object.keys(row)) o[k] = limpiarValor(row[k]);
  return o;
}

const ORDEN = [
  "Usuario", "Categoria", "Subcategoria", "Producto", "Variante", "Resena", "Pedido",
  "DetallePedido", "Factura", "Cotizacion", "Articulo", "Banner", "Cupon", "Pagina", "Configuracion",
  "_CategoriaToProducto", "_ProductoToSubcategoria", "_CategoriaToSubcategoria",
];

const COLUMNAS = {
  Usuario: ["id","nombre","email","contrasena","rol","telefono","activo","creadoEn"],
  Categoria: ["id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca"],
  Subcategoria: ["id","nombre","slug","icono","iconoImagen","orden","activo","padreId"],
  Producto: ["id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn"],
  Variante: ["id","productoId","talla","color","stock","extra","precio","precioDistribuidor","imagen","imagen_personalizacion","print_area","areas_campos"],
  Resena: ["id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn"],
  Pedido: ["id","usuarioId","cliente","telefono","codigo","estado","subtotal","impuesto","envio","total","direccionEnvio","metodoPago","creadoEn"],
  DetallePedido: ["id","pedidoId","productoId","nombreProducto","cantidad","precioUnitario","tipoPrecio","talla","personalizacion"],
  Factura: ["id","numero","pedidoId","pdfUrl","creadoEn"],
  Cotizacion: ["id","nombre","telefono","email","producto","descripcion","cantidad","materiales","medidas","fecha","imagen","estado","creadoEn"],
  Articulo: ["id","titulo","slug","resumen","contenido","bloques","imagen","publicado","autor","categoria","keywords","minutos","fecha","creadoEn","actualizadoEn"],
  Banner: ["id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn"],
  Cupon: ["id","codigo","tipo","valor","minimo","texto","activo","usos","creadoEn"],
  Pagina: ["id","slug","nombre","bloques","actualizadoEn"],
  Configuracion: ["id","clave","valor"],
  _CategoriaToProducto: ["A","B"],
  _ProductoToSubcategoria: ["A","B"],
  _CategoriaToSubcategoria: ["A","B"],
};
const JSON_COLS = {
  Producto: ["colores","tallas","caracteristicas","imagenes","imagenes_personalizacion","print_areas","imagenes_mini","print_area","personalizacion_campos"],
  Variante: ["print_area","areas_campos"],
  Banner: ["trust"],
  Articulo: ["bloques"],
  Pagina: ["bloques"],
  DetallePedido: ["personalizacion"],
};
const BOOL_COLS = {
  Usuario: ["activo"], Categoria: ["activo","esPrincipal","enNav","enSidebar"], Subcategoria: ["activo"],
  Producto: ["destacado","activo","nuevo","liquidacion","personalizable"], Resena: ["aprobada"],
  Banner: ["chipMostrar","offMostrar","trustMostrar","activo"], Cupon: ["activo"],
};
const jset = (t) => new Set(JSON_COLS[t] || []);
const bset = (t) => new Set(BOOL_COLS[t] || []);

function aSqlite(tabla, row) {
  const out = {};
  const js = jset(tabla), bs = bset(tabla);
  for (const col of COLUMNAS[tabla]) {
    let v = row[col];
    if (v === undefined) continue;
    if (bs.has(col)) v = (v === true || v === 1 || v === "1" || v === "true") ? 1 : 0;
    else if (js.has(col)) v = (v === null || v === undefined || v === "") ? null : (typeof v === "string" ? v : JSON.stringify(v));
    out[col] = v;
  }
  return out;
}

async function main() {
  console.log("Exportando Supabase → SQLite…");
  const data = {};
  for (const t of ORDEN) data[t] = await traer(t);

  // Admin: contraseña admin123 con PBKDF2. Los demás usuarios conservan su hash bcrypt.
  for (const u of data.Usuario) {
    if ((u.email || "").toLowerCase() === "admin@ek.com") u.contrasena = hashPassword("admin123");
  }
  // Limpiar URLs de imágenes de Supabase
  for (const t of ORDEN) data[t] = data[t].map(limpiarFila);

  const dbPath = join(RAIZ, "db", "taller.db");
  if (existsSync(dbPath)) rmSync(dbPath);
  const db = new DatabaseSync(dbPath);
  db.exec("PRAGMA foreign_keys = OFF;");
  db.exec(readFileSync(join(RAIZ, "db", "schema.sqlite.sql"), "utf8"));

  const total = {};
  for (const t of ORDEN) {
    const cols = COLUMNAS[t];
    const sql = `INSERT INTO "${t}" (${cols.map((c) => `"${c}"`).join(",")}) VALUES (${cols.map(() => "?").join(",")})`;
    const st = db.prepare(sql);
    let n = 0;
    for (const row of data[t]) {
      const r = aSqlite(t, row);
      try { st.run(...cols.map((c) => r[c] === undefined ? null : r[c])); n++; }
      catch (e) { console.error(`  ⚠ ${t}: ${e.message}`); }
    }
    total[t] = n;
    console.log(`  ${t.padEnd(30)} ${n}`);
  }
  db.exec("PRAGMA foreign_keys = ON;");
  db.close();
  console.log("\nBase creada:", dbPath);
  console.log("Conteos:", JSON.stringify(total));
}
main().catch((e) => { console.error("Error:", e.message); process.exit(1); });
