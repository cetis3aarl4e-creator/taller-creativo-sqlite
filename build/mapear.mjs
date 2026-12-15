/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// ============================================================================
//  TALLER CREATIVO EK · Mapeo de filas (SQLite/D1) → archivos estáticos
//  Recibe los datos ya normalizados y devuelve el contenido de:
//    ek-data.js · ek-config.js · ek-subcategorias.js · ek-blog-data.js
//  Es la misma lógica de build/sincronizar-supabase.mjs, pero sin Supabase.
// ============================================================================

const CFG_JSON = new Set(["pagos", "hotlink", "colores", "talleres", "cinta", "impuestos", "heroTrust", "beneficios", "homeSecciones", "seleccionHome", "stats"]);
const CFG_NUM = new Set(["iva", "envio", "envioGratisDesde", "porPagina", "particulasMax"]);
const CFG_BOOL = new Set(["particulas", "aos", "animaciones", "suspension", "loginDeshabilitado", "envioGratisActivo", "msiActivo", "mantenimiento", "beneficiosMostrar"]);

export function tipificar(clave, valor) {
  if (CFG_JSON.has(clave)) { try { return JSON.parse(valor); } catch (e) { return valor; } }
  if (CFG_NUM.has(clave)) return Number(valor);
  if (CFG_BOOL.has(clave)) return valor === "true";
  return valor;
}

function mapaPorId(filas, campoSlug = "slug") {
  const m = {};
  filas.forEach((f) => (m[f.id] = f[campoSlug]));
  return m;
}

function badge(p) {
  if (p.nuevo) return "nuevo";
  if (p.liquidacion) return "promo";
  if (p.destacado) return "top";
  return "";
}

export function mapear(d) {
  const categorias = d.categorias || [];
  const subcategorias = d.subcategorias || [];
  const productos = d.productos || [];
  const banners = (d.banners || []).slice().sort((a, b) => (Number(a.orden) || 0) - (Number(b.orden) || 0));
  const articulos = d.articulos || [];
  const resenas = d.resenas || [];
  const config = d.config || [];
  const cupones = d.cupones || [];
  const variantes = d.variantes || [];
  const relPC = d.relPC || [];
  const relPS = d.relPS || [];
  const relCS = d.relCS || [];
  const pagina = d.pagina || [];

  const catSlug = mapaPorId(categorias);
  const subSlug = mapaPorId(subcategorias);
  const prodSlug = mapaPorId(productos);

  const prodCats = {}, prodSubs = {}, catSubs = {};
  productos.forEach((p) => { prodCats[p.slug] = []; prodSubs[p.slug] = []; });
  categorias.forEach((c) => { catSubs[c.slug] = []; });

  relPC.forEach((r) => { const c = catSlug[r.A], p = prodSlug[r.B]; if (c && p && prodCats[p]) prodCats[p].push(c); });
  relPS.forEach((r) => { const p = prodSlug[r.A], s = subSlug[r.B]; if (p && s && prodSubs[p]) prodSubs[p].push(s); });
  relCS.forEach((r) => { const c = catSlug[r.A], s = subSlug[r.B]; if (c && s && catSubs[c]) catSubs[c].push(s); });

  const categoriasJS = categorias.map((c) => ({
    s: c.slug, n: c.nombre, g: c.grupo || "producto", e: c.emoji || "🎁",
    orden: c.orden, nav: c.enNav !== false, sidebar: c.enSidebar !== false,
    kw: c.keywords || "", d: c.descripcion || "", img: c.imagen || null,
    epoca: c.epoca || undefined,
  }));

  const bannersJS = banners.map((b) => ({
    n: b.titulo, sub: b.subtitulo || "", cta: b.boton || "Ver más", link: b.enlace || "#",
    kw: b.keywords || "", et: b.etiqueta || "", tema: b.tema || "rojo", img: b.imagen || null,
    chip: b.chip || null, chipMostrar: b.chipMostrar !== false,
    off: b.off || null, offMostrar: b.offMostrar !== false,
    trust: b.trust || [], trustMostrar: b.trustMostrar !== false,
    fuente: b.fuente || null,
  }));

  const prodVariantes = {};
  productos.forEach((p) => { prodVariantes[p.slug] = []; });
  variantes.forEach((v) => {
    const s = prodSlug[v.productoId];
    if (s && prodVariantes[s]) prodVariantes[s].push({
      talla: v.talla || null, color: v.color || null, stock: v.stock || 0, precio: v.precio || null,
      precioDistribuidor: v.precioDistribuidor || null, imagen: v.imagen || null,
      imagen_personalizacion: v.imagen_personalizacion || null, print_area: v.print_area || null,
      areas_campos: v.areas_campos || null,
    });
  });

  const productosJS = productos.map((p) => ({
    n: p.nombre, s: p.slug, p: p.precioMinorista, a: p.precioAnterior || 0,
    pd: p.precioDistribuidor || null,
    imagen: p.imagen || null,
    imagenes: p.imagenes || [],
    imagenes_mini: p.imagenes_mini || null,
    imagen_personalizacion: p.imagen_personalizacion || null,
    imagenes_personalizacion: p.imagenes_personalizacion || [],
    personalizable: !!p.personalizable,
    print_area: p.print_area || null,
    print_areas: p.print_areas || [],
    personalizacion_campos: p.personalizacion_campos || [],
    c: prodCats[p.slug] || [], col: p.colores || [], t: p.tallas || [],
    st: p.stock, v: p.vendidos, r: p.calificacion, b: badge(p),
    d: p.descripcion || "", f: p.caracteristicas || [], kw: p.keywords || "",
    variantes: prodVariantes[p.slug] || [],
  }));

  const resenasJS = resenas.map((r) => ({
    n: r.autor, c: r.ciudad || "", e: r.estrellas, f: r.fecha || "",
    p: prodSlug[r.productoId] || "", t: r.comentario,
  }));

  const cuponesJS = {};
  cupones.forEach((c) => {
    if (c.activo !== false && c.activo !== 0) cuponesJS[c.codigo] = { tipo: c.tipo, val: c.valor, min: c.minimo, txt: c.texto || "" };
  });

  const confMap = {};
  config.forEach((c) => (confMap[c.clave] = c.valor));
  let faq = [];
  try { faq = JSON.parse(confMap.faq || "[]"); } catch (e) { faq = []; }

  const bloquesPagina = (pagina[0] && pagina[0].bloques) || [];

  const ekData = "/* GENERADO por build/build-sqlite.mjs — NO editar a mano\n   Propiedad de Taller Creativo EK · diciembre de 2026\n   Desarrollado por Luis Alan Álvarez Ramírez */\nwindow.EK_DATA = " +
    JSON.stringify({ categorias: categoriasJS, banners: bannersJS, productos: productosJS, resenas: resenasJS, faq }, null, 1) +
    ";\n\nwindow.EK_CUPONES = " + JSON.stringify(cuponesJS, null, 1) +
    ";\n\nwindow.EK_PAGINA = " + JSON.stringify({ bloques: bloquesPagina }, null, 1) + ";\n";

  const EK_CONFIG = {};
  Object.keys(confMap).forEach((k) => {
    if (k === "faq") return;
    EK_CONFIG[k] = tipificar(k, confMap[k]);
  });
  const ekConfig = "/* GENERADO por build/build-sqlite.mjs — NO editar a mano\n   Propiedad de Taller Creativo EK · diciembre de 2026\n   Desarrollado por Luis Alan Álvarez Ramírez */\nwindow.EK_CONFIG = " +
    JSON.stringify(EK_CONFIG, null, 2) + ";\n";

  const conteo = {};
  Object.keys(prodSubs).forEach((p) => (prodSubs[p] || []).forEach((s) => (conteo[s] = (conteo[s] || 0) + 1)));
  const catSubs2List = (subSlug) => Object.keys(catSubs).filter((c) => (catSubs[c] || []).includes(subSlug));
  const listaSub = subcategorias.map((s) => ({
    s: s.slug, n: s.nombre, i: s.icono || "bi-tag", ii: s.iconoImagen || null,
    cats: catSubs2List(s.slug), c: conteo[s.slug] || 0,
  }));
  const ekSubcats = "/* GENERADO por build/build-sqlite.mjs — NO editar a mano\n   Propiedad de Taller Creativo EK · diciembre de 2026\n   Desarrollado por Luis Alan Álvarez Ramírez */\nwindow.EK_SUBCATS = " +
    JSON.stringify({ lista: listaSub, mapa: prodSubs, porCat: catSubs }, null, 1) + ";\n";

  const posts = articulos.filter((a) => a.publicado).map((a) => ({
    s: a.slug, t: a.titulo, r: a.resumen || "", f: a.fecha || "", a: a.autor || "",
    c: a.categoria || "", kw: a.keywords || "", min: a.minutos || 4, h: a.contenido || "",
  }));
  const ekBlog = "/* GENERADO por build/build-sqlite.mjs — NO editar a mano\n   Propiedad de Taller Creativo EK · diciembre de 2026\n   Desarrollado por Luis Alan Álvarez Ramírez */\nwindow.EK_BLOG_POSTS = " +
    JSON.stringify(posts, null, 1) + ";\n";

  return {
    "ek-data.js": ekData,
    "ek-config.js": ekConfig,
    "ek-subcategorias.js": ekSubcats,
    "ek-blog-data.js": ekBlog,
  };
}

export function leerTablasSqlite(db) {
  const q = (t) => db.prepare(`SELECT * FROM "${t}"`).all();
  return {
    usuarios: q("Usuario"),
    categorias: q("Categoria"),
    subcategorias: q("Subcategoria"),
    productos: q("Producto"),
    variantes: q("Variante"),
    resenas: q("Resena"),
    articulos: q("Articulo"),
    banners: q("Banner"),
    cupones: q("Cupon"),
    config: q("Configuracion"),
    pagina: q("Pagina"),
    relPC: q("_CategoriaToProducto"),
    relPS: q("_ProductoToSubcategoria"),
    relCS: q("_CategoriaToSubcategoria"),
  };
}
