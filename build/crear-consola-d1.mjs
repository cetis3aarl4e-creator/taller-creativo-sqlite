/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// Parte db/d1_import.sql en bloques para pegar en la pestaña Console de D1 (sin comandos).
import { readFileSync, writeFileSync, mkdirSync, rmSync, readdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { DatabaseSync } from "node:sqlite";

const __dirname = dirname(fileURLToPath(import.meta.url));
const RAIZ = join(__dirname, "..");
const LIMITE = 50000; // bytes por bloque

function dividirSQL(sql) {
  const stmts = [];
  let actual = "";
  let enSimple = false, enDoble = false, enLinea = false, enBloque = false;
  for (let i = 0; i < sql.length; i++) {
    const ch = sql[i];
    const sig = sql[i + 1];
    if (enLinea) { actual += ch; if (ch === "\n") enLinea = false; continue; }
    if (enBloque) { actual += ch; if (ch === "*" && sig === "/") { actual += sig; i++; enBloque = false; } continue; }
    if (enSimple) { actual += ch; if (ch === "'") { if (sig === "'") { actual += sig; i++; } else enSimple = false; } continue; }
    if (enDoble) { actual += ch; if (ch === '"') { if (sig === '"') { actual += sig; i++; } else enDoble = false; } continue; }
    if (ch === "'") { enSimple = true; actual += ch; continue; }
    if (ch === '"') { enDoble = true; actual += ch; continue; }
    if (ch === "-" && sig === "-") { enLinea = true; actual += ch; continue; }
    if (ch === "/" && sig === "*") { enBloque = true; actual += ch; continue; }
    if (ch === ";") {
      actual += ch;
      if (actual.trim()) stmts.push(actual.trim());
      actual = "";
      continue;
    }
    actual += ch;
  }
  if (actual.trim()) stmts.push(actual.trim());
  return stmts;
}

const sql = readFileSync(join(RAIZ, "db", "d1_import.sql"), "utf8");
const stmts = dividirSQL(sql);

const dir = join(RAIZ, "db", "d1_console");
rmSync(dir, { recursive: true, force: true });
mkdirSync(dir, { recursive: true });

let bloque = "", numero = 1;
const bloques = [];
function cerrar() {
  if (!bloque.trim()) return;
  bloques.push(bloque.trim() + "\n");
  bloque = "";
}
for (const s of stmts) {
  if (bloque && (bloque.length + s.length + 1) > LIMITE) cerrar();
  bloque += (bloque ? "\n" : "") + s;
}
cerrar();
bloques.forEach((b, i) => {
  const nombre = String(i + 1).padStart(2, "0") + ".sql";
  writeFileSync(join(dir, nombre), b, "utf8");
});
writeFileSync(join(dir, "LEEME.txt"),
  "Instrucciones para cargar la base en Cloudflare D1 sin comandos:\n\n" +
  "1. En el panel de Cloudflare abre: Workers & Pages -> D1 -> tu base -> Console.\n" +
  "2. Abre cada archivo en orden (01.sql, 02.sql, ...), copia todo su contenido,\n" +
  "   pégalo en el recuadro de la consola y pulsa Execute.\n" +
  "3. Al final, en la misma consola ejecuta:\n" +
  "   SELECT COUNT(*) FROM Producto;\n" +
  "   Debe responder 101.\n\n" +
  "Cada bloque contiene varias sentencias SQL; la consola las ejecuta juntas.\n" +
  "No borres ni reordenes los archivos.\n",
  "utf8");

// Validar ejecutando todos los bloques en una base temporal.
const tmp = join(RAIZ, "db", "_validacion.sqlite");
rmSync(tmp, { force: true });
const db = new DatabaseSync(tmp);
for (const b of bloques) db.exec(b);
const n = db.prepare('SELECT COUNT(*) c FROM "Producto"').get().c;
const u = db.prepare('SELECT COUNT(*) c FROM "Usuario"').get().c;
db.close();
rmSync(tmp, { force: true });

console.log("Bloques:", bloques.length, "| productos:", n, "| usuarios:", u);
console.log("Archivos:", readdirSync(dir).join(", "));
