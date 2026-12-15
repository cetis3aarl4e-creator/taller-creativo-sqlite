/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// Sirve /img/uploads/<ruta> desde el bucket R2 (binding IMAGENES) en Cloudflare Pages.
export async function onRequest(context) {
  const metodo = context.request.method;
  if (metodo !== "GET" && metodo !== "HEAD") return new Response("Método no permitido", { status: 405 });
  const env = context.env;
  const partes = context.params && context.params.path ? context.params.path : [];
  const key = Array.isArray(partes) ? partes.join("/") : String(partes || "");
  if (!key) return new Response("No encontrado", { status: 404 });
  if (!env.IMAGENES) return new Response("Almacenamiento no configurado", { status: 500 });

  const obj = await env.IMAGENES.get(key);
  if (!obj) return new Response("No encontrado", { status: 404 });

  const headers = new Headers();
  obj.writeHttpMetadata(headers);
  headers.set("etag", obj.httpEtag);
  headers.set("cache-control", "public, max-age=31536000, immutable");
  return new Response(metodo === "HEAD" ? null : obj.body, { headers });
}
