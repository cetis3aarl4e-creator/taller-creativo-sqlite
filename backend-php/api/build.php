<?php
// Propiedad de Taller Creativo EK · diciembre de 2026
// Desarrollado por Luis Alan Álvarez Ramírez
// ============================================================================
//  TALLER CREATIVO EK · Genera los archivos estáticos del sitio desde SQLite
//  (equivalente PHP de build/build-sqlite.mjs). Lo usa "Publicar cambios".
// ============================================================================

function _cfg_tipificar($clave, $valor) {
  $json = ['pagos','hotlink','colores','talleres','cinta','impuestos','heroTrust','beneficios','homeSecciones','seleccionHome','stats'];
  $num = ['iva','envio','envioGratisDesde','porPagina','particulasMax'];
  $bool = ['particulas','aos','animaciones','suspension','loginDeshabilitado','envioGratisActivo','msiActivo','mantenimiento','beneficiosMostrar'];
  if (in_array($clave, $json, true)) { $d = json_decode($valor, true); return $d === null ? $valor : $d; }
  if (in_array($clave, $num, true)) return (float)$valor;
  if (in_array($clave, $bool, true)) return $valor === 'true';
  return $valor;
}

function _js_json($v, $bonito = false) {
  $flags = JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES;
  if ($bonito) $flags |= JSON_PRETTY_PRINT;
  return json_encode($v, $flags);
}

function _mapa_por_id($filas, $campo = 'slug') {
  $m = [];
  foreach ($filas as $f) $m[$f['id']] = $f[$campo];
  return $m;
}

function _badge($p) {
  if (!empty($p['nuevo'])) return 'nuevo';
  if (!empty($p['liquidacion'])) return 'promo';
  if (!empty($p['destacado'])) return 'top';
  return '';
}

function build_site() {
  $pdo = db();
  $q = function ($t) use ($pdo) {
    return array_map(function ($r) use ($t) { return normalizar_fila($t, $r); }, $pdo->query('SELECT * FROM "' . $t . '"')->fetchAll());
  };

  $categorias = $q('Categoria');
  $subcategorias = $q('Subcategoria');
  $productos = $q('Producto');
  $banners = $q('Banner');
  $articulos = $q('Articulo');
  $resenas = $q('Resena');
  $config = $q('Configuracion');
  $cupones = $q('Cupon');
  $variantes = $q('Variante');
  $relPC = $q('_CategoriaToProducto');
  $relPS = $q('_ProductoToSubcategoria');
  $relCS = $q('_CategoriaToSubcategoria');
  $pagina = $q('Pagina');

  $catSlug = _mapa_por_id($categorias);
  $subSlug = _mapa_por_id($subcategorias);
  $prodSlug = _mapa_por_id($productos);

  $prodCats = []; $prodSubs = []; $catSubs = [];
  foreach ($productos as $p) { $prodCats[$p['slug']] = []; $prodSubs[$p['slug']] = []; }
  foreach ($categorias as $c) { $catSubs[$c['slug']] = []; }
  foreach ($relPC as $r) { $c = $catSlug[$r['A']] ?? null; $p = $prodSlug[$r['B']] ?? null; if ($c && $p && isset($prodCats[$p])) $prodCats[$p][] = $c; }
  foreach ($relPS as $r) { $p = $prodSlug[$r['A']] ?? null; $s = $subSlug[$r['B']] ?? null; if ($p && $s && isset($prodSubs[$p])) $prodSubs[$p][] = $s; }
  foreach ($relCS as $r) { $c = $catSlug[$r['A']] ?? null; $s = $subSlug[$r['B']] ?? null; if ($c && $s && isset($catSubs[$c])) $catSubs[$c][] = $s; }

  $categoriasJS = [];
  foreach ($categorias as $c) {
    $categoriasJS[] = [
      's' => $c['slug'], 'n' => $c['nombre'], 'g' => $c['grupo'] ?: 'producto', 'e' => $c['emoji'] ?: '🎁',
      'orden' => (int)$c['orden'], 'nav' => ($c['enNav'] !== false), 'sidebar' => ($c['enSidebar'] !== false),
      'kw' => $c['keywords'] ?: '', 'd' => $c['descripcion'] ?: '', 'img' => $c['imagen'] ?: null,
      'epoca' => $c['epoca'] ?: null,
    ];
  }

  $bannersJS = [];
  foreach ($banners as $b) {
    $bannersJS[] = [
      'n' => $b['titulo'], 'sub' => $b['subtitulo'] ?: '', 'cta' => $b['boton'] ?: 'Ver más', 'link' => $b['enlace'] ?: '#',
      'kw' => $b['keywords'] ?: '', 'et' => $b['etiqueta'] ?: '', 'tema' => $b['tema'] ?: 'rojo', 'img' => $b['imagen'] ?: null,
      'chip' => $b['chip'] ?: null, 'chipMostrar' => ($b['chipMostrar'] !== false),
      'off' => $b['off'] ?: null, 'offMostrar' => ($b['offMostrar'] !== false),
      'trust' => $b['trust'] ?: [], 'trustMostrar' => ($b['trustMostrar'] !== false),
      'fuente' => $b['fuente'] ?: null,
    ];
  }

  $prodVariantes = [];
  foreach ($productos as $p) $prodVariantes[$p['slug']] = [];
  foreach ($variantes as $v) {
    $s = $prodSlug[$v['productoId']] ?? null;
    if ($s && isset($prodVariantes[$s])) {
      $prodVariantes[$s][] = [
        'talla' => $v['talla'] ?: null, 'color' => $v['color'] ?: null, 'stock' => (int)$v['stock'],
        'precio' => $v['precio'] ? (float)$v['precio'] : null, 'precioDistribuidor' => $v['precioDistribuidor'] ? (float)$v['precioDistribuidor'] : null,
        'imagen' => $v['imagen'] ?: null, 'imagen_personalizacion' => $v['imagen_personalizacion'] ?: null,
        'print_area' => $v['print_area'] ?: null, 'areas_campos' => $v['areas_campos'] ?: null,
      ];
    }
  }

  $productosJS = [];
  foreach ($productos as $p) {
    $productosJS[] = [
      'n' => $p['nombre'], 's' => $p['slug'], 'p' => (float)$p['precioMinorista'], 'a' => (float)($p['precioAnterior'] ?: 0),
      'pd' => $p['precioDistribuidor'] ? (float)$p['precioDistribuidor'] : null,
      'imagen' => $p['imagen'] ?: null,
      'imagenes' => $p['imagenes'] ?: [],
      'imagenes_mini' => $p['imagenes_mini'] ?: null,
      'imagen_personalizacion' => $p['imagen_personalizacion'] ?: null,
      'imagenes_personalizacion' => $p['imagenes_personalizacion'] ?: [],
      'personalizable' => (bool)$p['personalizable'],
      'print_area' => $p['print_area'] ?: null,
      'print_areas' => $p['print_areas'] ?: [],
      'personalizacion_campos' => $p['personalizacion_campos'] ?: [],
      'c' => $prodCats[$p['slug']] ?? [], 'col' => $p['colores'] ?: [], 't' => $p['tallas'] ?: [],
      'st' => (int)$p['stock'], 'v' => (int)$p['vendidos'], 'r' => (float)$p['calificacion'], 'b' => _badge($p),
      'd' => $p['descripcion'] ?: '', 'f' => $p['caracteristicas'] ?: [], 'kw' => $p['keywords'] ?: '',
      'variantes' => $prodVariantes[$p['slug']] ?? [],
    ];
  }

  $resenasJS = [];
  foreach ($resenas as $r) {
    $resenasJS[] = ['n' => $r['autor'], 'c' => $r['ciudad'] ?: '', 'e' => (int)$r['estrellas'], 'f' => $r['fecha'] ?: '', 'p' => $prodSlug[$r['productoId']] ?? '', 't' => $r['comentario']];
  }

  $cuponesJS = [];
  foreach ($cupones as $c) {
    if ($c['activo'] !== false && $c['activo'] !== 0) $cuponesJS[$c['codigo']] = ['tipo' => $c['tipo'], 'val' => (float)$c['valor'], 'min' => (float)$c['minimo'], 'txt' => $c['texto'] ?: ''];
  }

  $confMap = [];
  foreach ($config as $c) $confMap[$c['clave']] = $c['valor'];
  $faq = [];
  if (isset($confMap['faq'])) { $d = json_decode($confMap['faq'], true); if (is_array($d)) $faq = $d; }
  $bloques = (!empty($pagina[0]['bloques']) && is_array($pagina[0]['bloques'])) ? $pagina[0]['bloques'] : [];

  $cab = "/* GENERADO por backend-php/api/build.php — NO editar a mano\n   Propiedad de Taller Creativo EK · diciembre de 2026\n   Desarrollado por Luis Alan Álvarez Ramírez */\n";
  $ekData = $cab . "window.EK_DATA = " . _js_json(['categorias' => $categoriasJS, 'banners' => $bannersJS, 'productos' => $productosJS, 'resenas' => $resenasJS, 'faq' => $faq]) .
    ";\n\nwindow.EK_CUPONES = " . _js_json($cuponesJS) . ";\n\nwindow.EK_PAGINA = " . _js_json(['bloques' => $bloques]) . ";\n";

  $EK_CONFIG = [];
  foreach ($confMap as $k => $v) { if ($k === 'faq') continue; $EK_CONFIG[$k] = _cfg_tipificar($k, $v); }
  $ekConfig = $cab . "window.EK_CONFIG = " . _js_json($EK_CONFIG, true) . ";\n";

  $conteo = [];
  foreach ($prodSubs as $p => $subs) foreach ($subs as $s) $conteo[$s] = ($conteo[$s] ?? 0) + 1;
  $listaSub = [];
  foreach ($subcategorias as $s) {
    $cats = [];
    foreach ($catSubs as $c => $subs) if (in_array($s['slug'], $subs, true)) $cats[] = $c;
    $listaSub[] = ['s' => $s['slug'], 'n' => $s['nombre'], 'i' => $s['icono'] ?: 'bi-tag', 'ii' => $s['iconoImagen'] ?: null, 'cats' => $cats, 'c' => $conteo[$s['slug']] ?? 0];
  }
  $ekSubcats = $cab . "window.EK_SUBCATS = " . _js_json(['lista' => $listaSub, 'mapa' => $prodSubs, 'porCat' => $catSubs]) . ";\n";

  $posts = [];
  foreach ($articulos as $a) {
    if (!$a['publicado']) continue;
    $posts[] = ['s' => $a['slug'], 't' => $a['titulo'], 'r' => $a['resumen'] ?: '', 'f' => $a['fecha'] ?: '', 'a' => $a['autor'] ?: '', 'c' => $a['categoria'] ?: '', 'kw' => $a['keywords'] ?: '', 'min' => $a['minutos'] ?: 4, 'h' => $a['contenido'] ?: ''];
  }
  $ekBlog = $cab . "window.EK_BLOG_POSTS = " . _js_json($posts) . ";\n";

  $dir = ruta_sitio() . '/assets';
  if (!is_dir($dir)) @mkdir($dir, 0775, true);
  $escritos = [];
  foreach (['ek-data.js' => $ekData, 'ek-config.js' => $ekConfig, 'ek-subcategorias.js' => $ekSubcats, 'ek-blog-data.js' => $ekBlog] as $nombre => $contenido) {
    if (file_put_contents($dir . '/' . $nombre, $contenido) === false) throw new Exception('No se pudo escribir ' . $nombre);
    $escritos[] = $nombre;
  }
  return ['ok' => true, 'escritos' => $escritos, 'conteos' => ['productos' => count($productos), 'categorias' => count($categorias), 'subcategorias' => count($subcategorias), 'banners' => count($banners), 'resenas' => count($resenas), 'articulos' => count($posts)]];
}
