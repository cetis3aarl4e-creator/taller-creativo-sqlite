/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// Almacenamiento de imágenes en carpeta local (site/img/uploads/<ruta>).
import { mkdir, writeFile } from "node:fs/promises";
import { join, dirname, resolve } from "node:path";

export function crearStorage(dirUploads) {
  const base = resolve(dirUploads);
  return {
    async put(ruta, bytes, mime) {
      const full = resolve(base, ruta);
      if (!full.startsWith(base)) throw new Error("ruta de imagen inválida");
      await mkdir(dirname(full), { recursive: true });
      await writeFile(full, Buffer.from(bytes));
    },
  };
}
