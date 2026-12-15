// ============================================================================
//  Build de Cloudflare Pages: lee la base D1 por su API REST y genera los
//  archivos estáticos (site/assets/ek-*.js). Se ejecuta como "build command".
//  Variables de entorno necesarias (en el proyecto de Pages):
//    CLOUDFLARE_ACCOUNT_ID, D1_DATABASE_ID, CLOUDFLARE_API_TOKEN
//  Propiedad de Taller Creativo EK · diciembre de 2026
//  Desarrollado por Luis Alan Álvarez Ramírez
// ============================================================================
import { writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { mapear } from "./mapear.mjs";
import { normalizarFila } from "../functions/_lib/columns.mjs";

const __dirname = dirname(fileURLToPath(import.meta.url));
const RAIZ = join(__dirname, "..");

const CUENTA = process.env.CLOUDFLARE_ACCOUNT_ID;
const BASE = process.env.D1_DATABASE_ID;
const TOKEN = process.env.CLOUDFLARE_API_TOKEN;

if (!CUENTA || !BASE || !TOKEN) {
  console.warn("Sin CLOUDFLARE_ACCOUNT_ID / D1_DATABASE_ID / CLOUDFLARE_API_TOKEN.");
  console.warn("Se conservan los archivos estáticos ya incluidos en site/assets (no se consulta D1).");
  process.exit(0);
}

const URL_API = `https://api.cloudflare.com/client/v4/accounts/${CUENTA}/d1/database/${BASE}/query`;

async function consultar(sql) {
  const res = await fetch(URL_API, {
    method: "POST",
    headers: { Authorization: `Bearer ${TOKEN}`, "content-type": "application/json" },
    body: JSON.stringify({ sql }),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok || !data.success) {
    throw new Error("D1: " + JSON.stringify(data.errors || data));
  }
  const primero = data.result && data.result[0];
  return (primero && primero.results) || [];
}

async function traer(tabla) {
  const rows = await consultar(`SELECT * FROM "${tabla}"`);
  return rows.map((r) => normalizarFila(tabla, r));
}

async function main() {
  console.log("Generando estáticos desde D1…");
  const datos = {
    categorias: await traer("Categoria"),
    subcategorias: await traer("Subcategoria"),
    productos: await traer("Producto"),
    banners: await traer("Banner"),
    articulos: await traer("Articulo"),
    resenas: await traer("Resena"),
    config: await traer("Configuracion"),
    cupones: await traer("Cupon"),
    variantes: await traer("Variante"),
    relPC: await traer("_CategoriaToProducto"),
    relPS: await traer("_ProductoToSubcategoria"),
    relCS: await traer("_CategoriaToSubcategoria"),
    pagina: await traer("Pagina"),
  };
  const archivos = mapear(datos);
  for (const [nombre, contenido] of Object.entries(archivos)) {
    writeFileSync(join(RAIZ, "site", "assets", nombre), contenido, "utf8");
    console.log("  ✔ site/assets/" + nombre);
  }
  console.log(`Listo: ${datos.productos.length} productos, ${datos.categorias.length} categorías, ${datos.subcategorias.length} subcategorías, ${datos.banners.length} banners.`);
}

main().catch((e) => { console.error("Error:", e.message); process.exit(1); });
