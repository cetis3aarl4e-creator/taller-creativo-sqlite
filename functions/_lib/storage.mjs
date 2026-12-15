/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// ============================================================================
//  TALLER CREATIVO EK · Almacenamiento de imágenes (R2 en Cloudflare, carpeta
//  local en Node/PHP). Las URLs públicas siempre son /img/uploads/<ruta>.
// ============================================================================

export function urlImagen(ruta) {
  return "/img/uploads/" + String(ruta).replace(/^\/+/, "");
}

/**
 * Guarda una imagen en el almacenamiento disponible.
 *  · Cloudflare: binding R2 en env.IMAGENES (put/get).
 *  · Node: env.STORAGE con { put(ruta, bytes, mime) }.
 * Devuelve la URL pública (/img/uploads/...).
 */
export async function guardarImagen(env, ruta, bytes, mime) {
  if (env && env.IMAGENES && typeof env.IMAGENES.put === "function") {
    await env.IMAGENES.put(ruta, bytes, { httpMetadata: { contentType: mime } });
    return urlImagen(ruta);
  }
  if (env && env.STORAGE && typeof env.STORAGE.put === "function") {
    await env.STORAGE.put(ruta, bytes, mime);
    return urlImagen(ruta);
  }
  throw new Error("Almacenamiento de imágenes no configurado");
}

export function hayAlmacenamiento(env) {
  return !!(env && ((env.IMAGENES && typeof env.IMAGENES.put === "function") || (env.STORAGE && typeof env.STORAGE.put === "function")));
}
