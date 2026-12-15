/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// Genera db/seed.sqlite.sql y las migraciones de Cloudflare D1 a partir de db/taller.db
import { DatabaseSync } from "node:sqlite";
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

const __dirname = dirname(fileURLToPath(import.meta.url));
const RAIZ = join(__dirname, "..");

const ORDEN = [
  "Usuario", "Categoria", "Subcategoria", "Producto", "Variante", "Resena", "Pedido",
  "DetallePedido", "Factura", "Cotizacion", "Articulo", "Banner", "Cupon", "Pagina", "Configuracion",
  "_CategoriaToProducto", "_ProductoToSubcategoria", "_CategoriaToSubcategoria",
];

function sqlVal(v) {
  if (v === null || v === undefined) return "NULL";
  if (typeof v === "number" || typeof v === "bigint") return String(v);
  return "'" + String(v).replace(/'/g, "''") + "'";
}

const db = new DatabaseSync(join(RAIZ, "db", "taller.db"));
let seed = "-- Datos exportados de la base original (SQLite).\n";
for (const t of ORDEN) {
  const cols = db.prepare(`PRAGMA table_info("${t}")`).all().map((r) => r.name);
  const rows = db.prepare(`SELECT * FROM "${t}"`).all();
  for (const row of rows) {
    seed += `INSERT INTO "${t}" (${cols.map((c) => `"${c}"`).join(",")}) VALUES (${cols.map((c) => sqlVal(row[c])).join(",")});\n`;
  }
  console.log(t.padEnd(30), rows.length);
}
db.close();

writeFileSync(join(RAIZ, "db", "seed.sqlite.sql"), seed, "utf8");

const schema = readFileSync(join(RAIZ, "db", "schema.sqlite.sql"), "utf8")
  .split(/\r?\n/).filter((l) => !/^\s*PRAGMA\s/i.test(l)).join("\n");

mkdirSync(join(RAIZ, "migrations"), { recursive: true });
writeFileSync(join(RAIZ, "migrations", "0001_schema.sql"), schema, "utf8");
writeFileSync(join(RAIZ, "migrations", "0002_seed.sql"), seed, "utf8");
console.log("\nEscrito db/seed.sqlite.sql y migrations/0001_schema.sql + 0002_seed.sql");
console.log("Tamaño seed:", (seed.length / 1024).toFixed(0), "KB");
