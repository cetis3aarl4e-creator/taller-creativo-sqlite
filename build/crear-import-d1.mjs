/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// Genera db/d1_import.sql (esquema + datos en un solo archivo para importar a D1).
import { readFileSync, writeFileSync, rmSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { DatabaseSync } from "node:sqlite";

const __dirname = dirname(fileURLToPath(import.meta.url));
const RAIZ = join(__dirname, "..");

const schema = readFileSync(join(RAIZ, "migrations", "0001_schema.sql"), "utf8");
const seed = readFileSync(join(RAIZ, "migrations", "0002_seed.sql"), "utf8");

function limpiar(s) {
  return s.split(/\r?\n/)
    .filter((l) => !/^\s*(BEGIN\s+TRANSACTION|COMMIT\s*;|PRAGMA\s)/i.test(l))
    .join("\n");
}

const sql = "-- Taller Creativo EK · esquema + datos para importar a Cloudflare D1\n" +
  limpiar(schema) + "\n\n" + limpiar(seed);
writeFileSync(join(RAIZ, "db", "d1_import.sql"), sql, "utf8");

// Validar localmente ejecutando todo el SQL en una base temporal.
const tmp = join(RAIZ, "db", "_validacion.sqlite");
try { rmSync(tmp, { force: true }); } catch (e) {}
const db = new DatabaseSync(tmp);
db.exec(sql);
const n = db.prepare('SELECT COUNT(*) c FROM "Producto"').get().c;
const u = db.prepare('SELECT COUNT(*) c FROM "Usuario"').get().c;
db.close();
rmSync(tmp, { force: true });
console.log("db/d1_import.sql generado:", (sql.length / 1024).toFixed(0), "KB | productos:", n, "| usuarios:", u);
