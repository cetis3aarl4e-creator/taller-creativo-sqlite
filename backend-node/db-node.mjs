/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// Adaptador de node:sqlite con la misma interfaz que usa el puente REST (parecida a D1).
import { DatabaseSync } from "node:sqlite";

export function crearDb(ruta) {
  const db = new DatabaseSync(ruta);
  db.exec("PRAGMA foreign_keys = ON;");
  return {
    _raw: db,
    prepare(sql) {
      const st = db.prepare(sql);
      let params = [];
      const api = {
        bind(...p) { params = p; return api; },
        async all() { return { success: true, results: st.all(...params) }; },
        async first() { return st.get(...params) ?? null; },
        async run() {
          const info = st.run(...params);
          return { success: true, meta: { changes: info.changes, last_row_id: info.lastInsertRowid } };
        },
      };
      return api;
    },
  };
}
