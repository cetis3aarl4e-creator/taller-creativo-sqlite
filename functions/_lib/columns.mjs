/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// ============================================================================
//  TALLER CREATIVO EK · Metadatos de tablas para SQLite/D1
//  Lista de columnas, columnas JSON (arrays/objetos) y columnas booleanas.
//  Se usa para validar consultas, convertir 0/1 <-> true/false y JSON <-> texto.
// ============================================================================

export const TABLAS = {
  Usuario: ["id", "nombre", "email", "contrasena", "rol", "telefono", "activo", "creadoEn"],
  Categoria: ["id", "nombre", "slug", "descripcion", "imagen", "orden", "activo", "esPrincipal", "grupo", "emoji", "enNav", "enSidebar", "keywords", "epoca"],
  Subcategoria: ["id", "nombre", "slug", "icono", "iconoImagen", "orden", "activo", "padreId"],
  Producto: ["id", "nombre", "slug", "descripcion", "numeroArticulo", "colores", "tallas", "caracteristicas", "keywords", "destacado", "activo", "nuevo", "liquidacion", "precioMinorista", "precioDistribuidor", "precioAnterior", "stock", "vendidos", "calificacion", "imagen", "imagenes", "imagenes_mini", "imagen_personalizacion", "imagenes_personalizacion", "print_area", "print_areas", "personalizacion_campos", "personalizable", "creadoEn"],
  Variante: ["id", "productoId", "talla", "color", "stock", "extra", "precio", "precioDistribuidor", "imagen", "imagen_personalizacion", "print_area", "areas_campos"],
  Resena: ["id", "productoId", "usuarioId", "autor", "ciudad", "estrellas", "comentario", "fecha", "aprobada", "creadoEn"],
  Pedido: ["id", "usuarioId", "cliente", "telefono", "codigo", "estado", "subtotal", "impuesto", "envio", "total", "direccionEnvio", "metodoPago", "creadoEn"],
  DetallePedido: ["id", "pedidoId", "productoId", "nombreProducto", "cantidad", "precioUnitario", "tipoPrecio", "talla", "personalizacion"],
  Factura: ["id", "numero", "pedidoId", "pdfUrl", "creadoEn"],
  Cotizacion: ["id", "nombre", "telefono", "email", "producto", "descripcion", "cantidad", "materiales", "medidas", "fecha", "imagen", "estado", "creadoEn"],
  Articulo: ["id", "titulo", "slug", "resumen", "contenido", "bloques", "imagen", "publicado", "autor", "categoria", "keywords", "minutos", "fecha", "creadoEn", "actualizadoEn"],
  Banner: ["id", "titulo", "subtitulo", "imagen", "enlace", "boton", "keywords", "etiqueta", "chip", "chipMostrar", "off", "offMostrar", "trust", "trustMostrar", "fuente", "tema", "orden", "activo", "creadoEn"],
  Cupon: ["id", "codigo", "tipo", "valor", "minimo", "texto", "activo", "usos", "creadoEn"],
  Pagina: ["id", "slug", "nombre", "bloques", "actualizadoEn"],
  Configuracion: ["id", "clave", "valor"],
  Auditoria: ["id", "adminId", "accion", "detalle", "creadoEn"],
  _CategoriaToProducto: ["A", "B"],
  _ProductoToSubcategoria: ["A", "B"],
  _CategoriaToSubcategoria: ["A", "B"],
};

export const JSON_COLS = {
  Producto: ["colores", "tallas", "caracteristicas", "imagenes", "imagenes_personalizacion", "print_areas", "imagenes_mini", "print_area", "personalizacion_campos"],
  Variante: ["print_area", "areas_campos"],
  Banner: ["trust"],
  Articulo: ["bloques"],
  Pagina: ["bloques"],
  DetallePedido: ["personalizacion"],
};

export const BOOL_COLS = {
  Usuario: ["activo"],
  Categoria: ["activo", "esPrincipal", "enNav", "enSidebar"],
  Subcategoria: ["activo"],
  Producto: ["destacado", "activo", "nuevo", "liquidacion", "personalizable"],
  Resena: ["aprobada"],
  Banner: ["chipMostrar", "offMostrar", "trustMostrar", "activo"],
  Cupon: ["activo"],
};

// Relaciones embebidas que usa el panel: Resena?select=*,Producto(nombre)
export const EMBEBIDOS = {
  Resena: { Producto: { fk: "productoId", pk: "id" } },
};

const jsonSet = (t) => new Set(JSON_COLS[t] || []);
const boolSet = (t) => new Set(BOOL_COLS[t] || []);

/** Convierte una fila de SQLite/D1 (0/1 y text) al formato que espera la app. */
export function normalizarFila(tabla, row) {
  if (!row) return row;
  const out = {};
  const js = jsonSet(tabla), bs = boolSet(tabla);
  for (const col of Object.keys(row)) {
    let v = row[col];
    if (bs.has(col) && v !== null && v !== undefined) v = v === 1 || v === true || v === "1" || v === "true";
    else if (js.has(col) && typeof v === "string") {
      try { v = JSON.parse(v); } catch (e) { /* se deja el texto */ }
    }
    out[col] = v;
  }
  return out;
}

/** Convierte un cuerpo (POST/PATCH) al formato de SQLite (0/1 y JSON texto). */
export function serializarFila(tabla, body) {
  const out = {};
  const js = jsonSet(tabla), bs = boolSet(tabla);
  for (const col of Object.keys(body)) {
    let v = body[col];
    if (v === undefined) continue;
    if (bs.has(col)) v = (v === true || v === 1 || v === "1" || v === "true") ? 1 : 0;
    else if (js.has(col)) v = (v === null || v === undefined) ? null : (typeof v === "string" ? v : JSON.stringify(v));
    out[col] = v;
  }
  return out;
}

export function tablaExiste(t) {
  return Object.prototype.hasOwnProperty.call(TABLAS, t);
}

export function columnaExiste(t, c) {
  return tablaExiste(t) && TABLAS[t].includes(c);
}
