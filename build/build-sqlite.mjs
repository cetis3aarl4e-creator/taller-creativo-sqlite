/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// ============================================================================
//  TALLER CREATIVO EK · Genera los archivos estáticos del sitio desde SQLite.
//  Uso:  node build/build-sqlite.mjs
//  También se usa desde el backend Node al pulsar "Publicar cambios".
// ============================================================================
import { writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { DatabaseSync } from "node:sqlite";
import { mapear, leerTablasSqlite } from "./mapear.mjs";
import { normalizarFila } from "../functions/_lib/columns.mjs";

const __dirname = dirname(fileURLToPath(import.meta.url));
const RAIZ = join(__dirname, "..");

const TABLAS_NORM = ["categorias", "subcategorias", "productos", "variantes", "resenas", "articulos", "banners", "cupones", "config", "pagina", "relPC", "relPS", "relCS"];
const TABLA_NOMBRE = {
  categorias: "Categoria", subcategorias: "Subcategoria", productos: "Producto", variantes: "Variante",
  resenas: "Resena", articulos: "Articulo", banners: "Banner", cupones: "Cupon", config: "Configuracion",
  pagina: "Pagina", relPC: "_CategoriaToProducto", relPS: "_ProductoToSubcategoria", relCS: "_CategoriaToSubcategoria",
};

export function construir(rutaDb = process.env.DB_PATH || join(RAIZ, "db", "taller.db"), sitio = process.env.SITE_DIR || join(RAIZ, "site")) {
  const db = new DatabaseSync(rutaDb);
  const datos = leerTablasSqlite(db);
  db.close();
  for (const k of TABLAS_NORM) {
    datos[k] = (datos[k] || []).map((r) => normalizarFila(TABLA_NOMBRE[k], r));
  }
  const archivos = mapear(datos);
  const escritos = [];
  for (const [nombre, contenido] of Object.entries(archivos)) {
    writeFileSync(join(sitio, "assets", nombre), contenido, "utf8");
    escritos.push(nombre);
  }
  return { escritos, conteo: { productos: datos.productos.length, categorias: datos.categorias.length, subcategorias: datos.subcategorias.length, banners: datos.banners.length, resenas: datos.resenas.length, articulos: datos.articulos.length } };
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  try {
    const r = construir();
    console.log("Generados:", r.escritos.join(", "));
    console.log("Conteos:", JSON.stringify(r.conteo));
  } catch (e) {
    console.error("Error:", e.message);
    process.exit(1);
  }
}
