<?php
// ============================================================================
//  TALLER CREATIVO EK · Backend PHP con SQLite (todas las funciones)
//  Propiedad de Taller Creativo EK · diciembre de 2026
//  Desarrollado por Luis Alan Álvarez Ramírez
//  Expone las mismas rutas /api/* que Cloudflare/Node.
// ============================================================================
require __DIR__ . '/lib.php';
require __DIR__ . '/build.php';

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(204); exit; }

$path = rtrim(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH), '/');
$metodo = $_SERVER['REQUEST_METHOD'];

function auth_actual() { return verify_jwt(token_de(), env('JWT_SECRET')); }
function es_admin() {
  $p = auth_actual();
  return ($p && isset($p['rol']) && $p['rol'] === 'ADMINISTRADOR') ? $p : null;
}
function ext_de_mime($mime) {
  $map = ['image/png' => 'png', 'image/jpeg' => 'jpg', 'image/webp' => 'webp', 'image/gif' => 'gif', 'image/avif' => 'avif'];
  return $map[$mime] ?? null;
}
function bytes_de_base64($base64) {
  $limpio = preg_replace('/^data:[^;]+;base64,/', '', $base64);
  $bytes = base64_decode($limpio, true);
  return $bytes === false ? null : $bytes;
}

switch ($path) {

  case '/api/login': {
    $b = leer_json();
    $email = strtolower(trim($b['email'] ?? ''));
    $password = $b['password'] ?? '';
    if (!$email || !$password) json_resp(['ok' => false, 'error' => 'Escribe correo y contraseña'], 400);
    $r = rest_call('/rest/v1/rpc/ek_login', ['method' => 'POST', 'body' => ['p_email' => $email, 'p_password' => $password]]);
    $data = $r['data'] ?? null;
    if (is_array($data) && isset($data[0])) $data = $data[0];
    if (!$r['ok'] || !is_array($data) || ($data['ok'] ?? false) !== true) json_resp(['ok' => false, 'error' => 'Correo o contraseña incorrectos'], 401);
    if (conf_valor('loginDeshabilitado') === 'true' && $data['rol'] !== 'ADMINISTRADOR') json_resp(['ok' => false, 'error' => 'El acceso a cuentas está deshabilitado por ahora'], 403);
    $token = sign_jwt(['sub' => $data['id'], 'email' => $data['email'], 'nombre' => $data['nombre'], 'rol' => $data['rol']], env('JWT_SECRET'));
    json_resp(['ok' => true, 'token' => $token, 'usuario' => ['id' => $data['id'], 'nombre' => $data['nombre'], 'email' => $data['email'], 'rol' => $data['rol'], 'telefono' => $data['telefono'] ?? null]]);
  }

  case '/api/registro': {
    $b = leer_json();
    $nombre = trim($b['nombre'] ?? '');
    $email = strtolower(trim($b['email'] ?? ''));
    $telefono = trim($b['telefono'] ?? '') ?: null;
    $password = $b['password'] ?? '';
    if (!empty($b['website'])) json_resp(['ok' => false, 'error' => 'Solicitud rechazada'], 400);
    if (conf_valor('loginDeshabilitado') === 'true') json_resp(['ok' => false, 'error' => 'El registro está deshabilitado por ahora'], 403);
    if (!$nombre) json_resp(['ok' => false, 'error' => 'Escribe tu nombre'], 400);
    if (!preg_match('/^[^@\s]+@[^@\s]+\.[^@\s]+$/', $email)) json_resp(['ok' => false, 'error' => 'Correo inválido'], 400);
    if (strlen($password) < 6) json_resp(['ok' => false, 'error' => 'La contraseña debe tener al menos 6 caracteres'], 400);
    $r = rest_call('/rest/v1/rpc/ek_registrar_cliente', ['method' => 'POST', 'body' => ['p_nombre' => $nombre, 'p_email' => $email, 'p_telefono' => $telefono, 'p_password' => $password]]);
    $data = $r['data'] ?? null;
    if (is_array($data) && isset($data[0])) $data = $data[0];
    if (!$r['ok'] || !is_array($data) || ($data['ok'] ?? false) !== true) json_resp(['ok' => false, 'error' => $data['error'] ?? 'No se pudo crear la cuenta'], 400);
    $token = sign_jwt(['sub' => $data['id'], 'email' => $data['email'], 'nombre' => $data['nombre'], 'rol' => $data['rol']], env('JWT_SECRET'));
    json_resp(['ok' => true, 'token' => $token, 'usuario' => ['id' => $data['id'], 'nombre' => $data['nombre'], 'email' => $data['email'], 'rol' => $data['rol'], 'telefono' => $data['telefono'] ?? null]]);
  }

  case '/api/me': {
    $p = auth_actual();
    if (!$p) json_resp(['ok' => false, 'error' => 'No autorizado'], 401);
    json_resp(['ok' => true, 'usuario' => ['id' => $p['sub'], 'email' => $p['email'], 'nombre' => $p['nombre'], 'rol' => $p['rol']]]);
  }

  case '/api/mis-pedidos': {
    $p = auth_actual();
    if (!$p) json_resp(['ok' => false, 'error' => 'No autorizado'], 401);
    $uid = $p['sub'];
    $peds = rest_call('/rest/v1/Pedido?select=id,codigo,estado,total,creadoEn,direccionEnvio,metodoPago&usuarioId=eq.' . $uid . '&order=creadoEn.desc');
    $dets = rest_call('/rest/v1/DetallePedido?select=pedidoId,productoId,nombreProducto,cantidad,precioUnitario,talla');
    $prods = rest_call('/rest/v1/Producto?select=id,slug');
    $slugPorId = [];
    foreach (($prods['data'] ?? []) as $pr) $slugPorId[$pr['id']] = $pr['slug'];
    $lista = [];
    foreach (($peds['data'] ?? []) as $pe) {
      $items = [];
      foreach (($dets['data'] ?? []) as $d) {
        if (($d['pedidoId'] ?? '') !== $pe['id']) continue;
        $items[] = ['slug' => $slugPorId[$d['productoId'] ?? ''] ?? '', 'nombre' => $d['nombreProducto'], 'cantidad' => $d['cantidad'], 'precio' => $d['precioUnitario'], 'talla' => $d['talla'] ?? ''];
      }
      $lista[] = ['id' => $pe['id'], 'codigo' => $pe['codigo'], 'estado' => $pe['estado'], 'total' => $pe['total'], 'creadoEn' => $pe['creadoEn'], 'direccionEnvio' => $pe['direccionEnvio'], 'metodoPago' => $pe['metodoPago'], 'items' => $items];
    }
    json_resp(['ok' => true, 'pedidos' => $lista]);
  }

  case '/api/perfil': {
    $p = auth_actual();
    if (!$p) json_resp(['ok' => false, 'error' => 'No autorizado'], 401);
    $b = leer_json();
    $nombre = trim($b['nombre'] ?? '');
    $telefono = trim($b['telefono'] ?? '') ?: null;
    $password = $b['password'] ?? '';
    if (!$nombre) json_resp(['ok' => false, 'error' => 'Escribe tu nombre'], 400);
    if ($password && strlen($password) < 6) json_resp(['ok' => false, 'error' => 'La nueva contraseña debe tener al menos 6 caracteres'], 400);
    $r = rest_call('/rest/v1/rpc/ek_actualizar_perfil', ['method' => 'POST', 'body' => ['p_id' => $p['sub'], 'p_nombre' => $nombre, 'p_telefono' => $telefono, 'p_password' => $password]]);
    $data = $r['data'] ?? null;
    if (is_array($data) && isset($data[0])) $data = $data[0];
    if (!$r['ok'] || !is_array($data) || ($data['ok'] ?? false) !== true) json_resp(['ok' => false, 'error' => $data['error'] ?? 'No se pudo actualizar el perfil'], 400);
    json_resp(['ok' => true, 'nombre' => $data['nombre'], 'telefono' => $data['telefono']]);
  }

  case '/api/admin': {
    $p = es_admin();
    if (!$p) json_resp(['ok' => false, 'error' => 'No autorizado'], 401);
    $b = leer_json();
    $method = strtoupper($b['method'] ?? 'GET');
    $url = $b['url'] ?? '';
    $body = $b['body'] ?? null;
    $permitidas = ['Usuario','Categoria','Subcategoria','Producto','Variante','Resena','Pedido','DetallePedido','Factura','Cotizacion','Articulo','Banner','Cupon','Pagina','Configuracion','Auditoria','_CategoriaToProducto','_ProductoToSubcategoria','_CategoriaToSubcategoria'];
    if (preg_match('#^/rpc/([A-Za-z_][A-Za-z0-9_]*)#', $url, $m)) {
      if ($m[1] !== 'ek_upsert_usuario') json_resp(['ok' => false, 'error' => 'Función no permitida: ' . $m[1]], 403);
      $r = rest_call('/rest/v1/rpc/' . $m[1], ['method' => 'POST', 'body' => $body ?: []]);
      if (!$r['ok']) json_resp(['ok' => false, 'error' => ($r['data']['message'] ?? 'Error en RPC')], $r['status']);
      rest_call('/rest/v1/Auditoria', ['method' => 'POST', 'body' => ['adminId' => $p['sub'], 'accion' => 'RPC ' . $m[1], 'detalle' => json_encode($body ?: [])]]);
      json_resp(['ok' => true, 'data' => $r['data']]);
    }
    if (!preg_match('#^/rest/v1/[A-Za-z_]#', $url)) json_resp(['ok' => false, 'error' => 'Ruta inválida'], 400);
    $tabla = explode('/', str_replace('/rest/v1/', '', explode('?', $url)[0]))[0];
    if (!in_array($tabla, $permitidas, true)) json_resp(['ok' => false, 'error' => 'Tabla no permitida: ' . $tabla], 403);
    $r = rest_call($url, ['method' => $method, 'body' => (in_array($method, ['POST','PATCH']) && $body !== null) ? $body : null]);
    if (!$r['ok']) json_resp(['ok' => false, 'error' => ($r['data']['message'] ?? 'Error de la base de datos'), 'detalle' => $r['data']], $r['status']);
    if (in_array($method, ['POST','PATCH','DELETE'], true)) {
      rest_call('/rest/v1/Auditoria', ['method' => 'POST', 'body' => ['adminId' => $p['sub'], 'accion' => $method . ' ' . $tabla, 'detalle' => $url]]);
    }
    json_resp(['ok' => true, 'data' => $r['data']]);
  }

  case '/api/publish': {
    if (!es_admin()) json_resp(['ok' => false, 'error' => 'No autorizado'], 401);
    try {
      $r = build_site();
    } catch (Exception $e) {
      json_resp(['ok' => false, 'error' => 'No se pudo regenerar: ' . $e->getMessage()], 500);
    }
    $deploy = null;
    if (env('DEPLOY_HOOK_URL')) {
      $d = http(env('DEPLOY_HOOK_URL'), ['method' => 'POST', 'headers' => ['Content-Type' => 'application/json'], 'body' => '{}']);
      $deploy = $d['ok'] ? 'despliegue iniciado' : 'deploy hook respondió ' . $d['status'];
    }
    json_resp(['ok' => true, 'mensaje' => 'Catálogo regenerado', 'escritos' => $r['escritos'], 'conteos' => $r['conteos'], 'deploy' => $deploy]);
  }

  case '/api/upload': {
    if (!es_admin()) json_resp(['ok' => false, 'error' => 'No autorizado'], 401);
    $b = leer_json();
    $base64 = $b['base64'] ?? '';
    $nombre = $b['nombre'] ?? 'imagen.jpg';
    $tipo = preg_replace('/[^a-zA-Z0-9_-]/', '', $b['tipo'] ?? 'productos');
    if (!$base64) json_resp(['ok' => false, 'error' => 'Falta la imagen (base64)'], 400);
    $mime = preg_match('/^data:([^;]+);base64,/', $base64, $m) ? $m[1] : 'image/png';
    $ext = ext_de_mime($mime);
    if (!$ext) {
      if ($mime === 'image/heic' || $mime === 'image/heif') json_resp(['ok' => false, 'error' => 'Las fotos de iPhone vienen en formato HEIC y el navegador no las muestra. Conviértela a JPG o PNG (o en el iPhone activa Ajustes > Cámara > Formato > Más compatible).'], 400);
      json_resp(['ok' => false, 'error' => 'Tipo de imagen no permitido (solo PNG, JPG, WebP, GIF o AVIF)'], 400);
    }
    $bytes = bytes_de_base64($base64);
    if (!$bytes) json_resp(['ok' => false, 'error' => 'Imagen vacía'], 400);
    if (strlen($bytes) > 5 * 1024 * 1024) json_resp(['ok' => false, 'error' => 'Imagen demasiado grande (máx. 5 MB)'], 400);
    $base = preg_replace('/[^a-zA-Z0-9._-]/', '-', preg_replace('/\.[^.]+$/', '', $nombre));
    $ruta = $tipo . '/' . time() . '-' . $base . '.' . $ext;
    try { $url = guardar_imagen($ruta, $bytes, $mime); } catch (Exception $e) { json_resp(['ok' => false, 'error' => 'Error al subir: ' . $e->getMessage()], 500); }
    json_resp(['ok' => true, 'url' => $url]);
  }

  case '/api/subir-personalizacion': {
    $b = leer_json();
    $base64 = $b['base64'] ?? '';
    $nombre = $b['nombre'] ?? 'personalizacion.png';
    if (!$base64) json_resp(['ok' => false, 'error' => 'Falta la imagen'], 400);
    $mime = preg_match('/^data:([^;]+);base64,/', $base64, $m) ? $m[1] : 'image/png';
    $ext = ['image/png' => 'png', 'image/jpeg' => 'jpg', 'image/webp' => 'webp'][$mime] ?? 'png';
    $bytes = bytes_de_base64($base64);
    if (!$bytes) json_resp(['ok' => false, 'error' => 'Imagen vacía'], 400);
    if (strlen($bytes) > 20 * 1024 * 1024) json_resp(['ok' => false, 'error' => 'Imagen demasiado grande (máx. 20 MB)'], 400);
    $base = preg_replace('/[^a-zA-Z0-9._-]/', '-', preg_replace('/\.[^.]+$/', '', $nombre));
    $ruta = 'pedidos/' . time() . '-' . $base . '.' . $ext;
    try { $url = guardar_imagen($ruta, $bytes, $mime); } catch (Exception $e) { json_resp(['ok' => false, 'error' => 'Error al subir: ' . $e->getMessage()], 500); }
    json_resp(['ok' => true, 'url' => $url]);
  }

  case '/api/cotizaciones': {
    $b = leer_json();
    if (!empty($b['website'])) json_resp(['ok' => false, 'error' => 'Solicitud rechazada'], 400);
    $nombre = trim($b['nombre'] ?? '');
    $descripcion = trim($b['descripcion'] ?? '');
    $email = strtolower(trim($b['email'] ?? '')) ?: null;
    if (!$nombre) json_resp(['ok' => false, 'error' => 'Escribe tu nombre'], 400);
    if (strlen($descripcion) < 5) json_resp(['ok' => false, 'error' => 'Describe brevemente qué necesitas'], 400);
    if ($email && !preg_match('/^[^@\s]+@[^@\s]+\.[^@\s]+$/', $email)) json_resp(['ok' => false, 'error' => 'Correo inválido'], 400);
    $imagen = null;
    if (!empty($b['imagen'])) {
      $mime = preg_match('/^data:([^;]+);base64,/', $b['imagen'], $m) ? $m[1] : null;
      if ($mime && in_array($mime, ['image/png','image/jpeg','image/webp','image/gif'], true)) {
        $bytes = bytes_de_base64($b['imagen']);
        if ($bytes && strlen($bytes) <= 4 * 1024 * 1024) {
          try { $imagen = guardar_imagen('cotizaciones/' . time() . '.' . ['image/png'=>'png','image/jpeg'=>'jpg','image/webp'=>'webp','image/gif'=>'gif'][$mime], $bytes, $mime); } catch (Exception $e) { $imagen = null; }
        }
      }
    }
    $r = rest_call('/rest/v1/Cotizacion', ['method' => 'POST', 'body' => [
      'nombre' => $nombre, 'telefono' => trim($b['telefono'] ?? '') ?: null, 'email' => $email,
      'producto' => trim($b['producto'] ?? '') ?: null, 'descripcion' => $descripcion,
      'cantidad' => trim($b['cantidad'] ?? '') ?: null, 'materiales' => trim($b['materiales'] ?? '') ?: null,
      'medidas' => trim($b['medidas'] ?? '') ?: null, 'fecha' => trim($b['fecha'] ?? '') ?: null,
      'imagen' => $imagen, 'estado' => 'PENDIENTE',
    ]]);
    if (!$r['ok']) json_resp(['ok' => false, 'error' => ($r['data']['message'] ?? 'No se pudo guardar la cotización')], $r['status']);
    $id = (is_array($r['data']) && isset($r['data'][0])) ? $r['data'][0]['id'] : null;
    json_resp(['ok' => true, 'id' => $id]);
  }

  case '/api/checkout':
  case '/api/checkout-mp': {
    $b = leer_json();
    $items = isset($b['items']) && is_array($b['items']) ? $b['items'] : [];
    if (!$items) json_resp(['ok' => false, 'error' => 'Carrito vacío'], 400);
    $esMp = ($path === '/api/checkout-mp');
    $secret = $esMp ? env('MERCADO_PAGO_ACCESS_TOKEN') : env('STRIPE_SECRET_KEY');
    if (!$secret) json_resp(['ok' => false, 'error' => ($esMp ? 'MERCADO_PAGO_ACCESS_TOKEN' : 'STRIPE_SECRET_KEY') . ' no configurada'], 500);

    $lineas = [];
    foreach ($items as $it) {
      $slug = trim($it['slug'] ?? '');
      $cantidad = max(1, (int)round((float)($it['cantidad'] ?? 1)));
      if ($slug === '') json_resp(['ok' => false, 'error' => 'Artículo sin slug'], 400);
      $pr = rest_call('/rest/v1/Producto?slug=eq.' . rawurlencode($slug) . '&select=id,slug,nombre,precioMinorista&limit=1');
      $prod = ($pr['ok'] && !empty($pr['data'][0])) ? $pr['data'][0] : null;
      if (!$prod) json_resp(['ok' => false, 'error' => 'Producto no encontrado: ' . $slug], 400);
      $precio = (float)$prod['precioMinorista'];
      if (!empty($it['talla']) || !empty($it['color'])) {
        $vr = rest_call('/rest/v1/Variante?productoId=eq.' . $prod['id'] . '&talla=eq.' . rawurlencode($it['talla'] ?? '') . '&color=eq.' . rawurlencode($it['color'] ?? '') . '&select=precio&limit=1');
        if ($vr['ok'] && !empty($vr['data'][0]) && $vr['data'][0]['precio'] != null) $precio = (float)$vr['data'][0]['precio'];
      }
      if (!($precio > 0)) json_resp(['ok' => false, 'error' => 'Producto sin precio configurado: ' . $slug], 400);
      $lineas[] = ['slug' => $prod['slug'], 'nombre' => $prod['nombre'], 'cantidad' => $cantidad, 'precio' => $precio, 'talla' => $it['talla'] ?? null, 'color' => $it['color'] ?? null, 'personalizacion' => $it['personalizacion'] ?? null];
    }

    $cuponCodigo = strtoupper(trim($b['cupon'] ?? ''));
    $subtotal = 0; foreach ($lineas as $l) $subtotal += $l['precio'] * $l['cantidad'];
    $descuento = 0; $envioGratis = false;
    if ($cuponCodigo !== '') {
      $cr = rest_call('/rest/v1/Cupon?codigo=eq.' . rawurlencode($cuponCodigo) . '&select=*&limit=1');
      $cupon = ($cr['ok'] && !empty($cr['data'][0])) ? $cr['data'][0] : null;
      if ($cupon && $cupon['activo'] !== false) {
        if (empty($cupon['minimo']) || $subtotal >= (float)$cupon['minimo']) {
          if ($cupon['tipo'] === 'pct') $descuento = $subtotal * (float)$cupon['valor'] / 100;
          elseif ($cupon['tipo'] === 'monto') $descuento = (float)$cupon['valor'];
          elseif ($cupon['tipo'] === 'envio') $envioGratis = true;
        }
      }
    }
    if ($descuento > $subtotal) $descuento = $subtotal;
    $conf = [];
    foreach ((rest_call('/rest/v1/Configuracion?select=clave,valor')['data'] ?? []) as $c) $conf[$c['clave']] = $c['valor'];
    $envioFinal = (float)($conf['envio'] ?? 0);
    $envioGratisDesde = (float)($conf['envioGratisDesde'] ?? PHP_INT_MAX);
    $envioGratisActivo = ($conf['envioGratisActivo'] ?? 'true') !== 'false';
    $impuestos = []; try { $impuestos = json_decode($conf['impuestos'] ?? '[]', true) ?: []; } catch (Exception $e) {}
    $baseImponible = $subtotal - $descuento;
    if ($envioGratis || ($envioGratisActivo && $baseImponible >= $envioGratisDesde)) $envioFinal = 0;
    $impuestosMonto = [];
    foreach ($impuestos as $t) {
      $tasa = (float)($t['tasa'] ?? 0);
      $monto = $baseImponible * $tasa / 100;
      if ($monto > 0) $impuestosMonto[] = ['nombre' => $t['nombre'] ?? 'Impuesto', 'tasa' => $tasa, 'monto' => $monto];
    }
    $factor = $subtotal > 0 ? ($subtotal - $descuento) / $subtotal : 1;

    if (!$esMp) {
      $params = ['mode' => 'payment', 'payment_method_types[0]' => 'card', 'phone_number_collection[enabled]' => 'true'];
      if (!empty($b['success_url'])) $params['success_url'] = $b['success_url'];
      if (!empty($b['cancel_url'])) $params['cancel_url'] = $b['cancel_url'];
      if (!empty($b['email'])) $params['customer_email'] = $b['email'];
      if (!empty($b['usuarioId'])) $params['client_reference_id'] = $b['usuarioId'];
      $idx = 0;
      foreach ($lineas as $l) {
        $params["line_items[$idx][quantity]"] = $l['cantidad'];
        $params["line_items[$idx][price_data][currency]"] = 'mxn';
        $params["line_items[$idx][price_data][unit_amount]"] = (string)max(0, (int)round($l['precio'] * $factor * 100));
        $params["line_items[$idx][price_data][product_data][name]"] = mb_substr($l['nombre'], 0, 200);
        if ($l['talla'] || $l['color']) $params["line_items[$idx][price_data][product_data][metadata][variante]"] = mb_substr(($l['talla'] ?? '') . ' / ' . ($l['color'] ?? ''), 0, 200);
        if ($l['personalizacion']) $params["line_items[$idx][price_data][product_data][metadata][personalizacion]"] = mb_substr(json_encode($l['personalizacion']), 0, 490);
        $params["line_items[$idx][price_data][product_data][metadata][slug]"] = mb_substr($l['slug'], 0, 100);
        $idx++;
      }
      if ($envioFinal > 0) {
        $params["line_items[$idx][quantity]"] = 1;
        $params["line_items[$idx][price_data][currency]"] = 'mxn';
        $params["line_items[$idx][price_data][unit_amount]"] = (string)round($envioFinal * 100);
        $params["line_items[$idx][price_data][product_data][name]"] = 'Envío';
        $idx++;
      }
      foreach ($impuestosMonto as $im) {
        $params["line_items[$idx][quantity]"] = 1;
        $params["line_items[$idx][price_data][currency]"] = 'mxn';
        $params["line_items[$idx][price_data][unit_amount]"] = (string)round($im['monto'] * 100);
        $params["line_items[$idx][price_data][product_data][name]"] = 'Impuesto ' . $im['nombre'] . ' (' . $im['tasa'] . '%)';
        $idx++;
      }
      $r = http('https://api.stripe.com/v1/checkout/sessions', ['method' => 'POST', 'headers' => ['Authorization' => 'Bearer ' . $secret, 'Content-Type' => 'application/x-www-form-urlencoded'], 'body' => http_build_query($params)]);
      if (!$r['ok']) json_resp(['ok' => false, 'error' => ($r['data']['error']['message'] ?? 'Error de Stripe')], $r['status']);
      json_resp(['ok' => true, 'url' => $r['data']['url'] ?? '', 'id' => $r['data']['id'] ?? null]);
    }

    // Mercado Pago
    $mpItems = [];
    foreach ($lineas as $i => $l) {
      $item = ['id' => (string)($i + 1), 'title' => mb_substr($l['nombre'], 0, 256), 'quantity' => $l['cantidad'], 'unit_price' => max(0, round($l['precio'] * $factor, 2)), 'currency_id' => 'MXN'];
      if ($l['talla'] || $l['color']) $item['description'] = mb_substr(($l['talla'] ?? '') . ' / ' . ($l['color'] ?? ''), 0, 256);
      $mpItems[] = $item;
    }
    if ($envioFinal > 0) $mpItems[] = ['id' => (string)(count($lineas) + 1), 'title' => 'Envío', 'quantity' => 1, 'unit_price' => round($envioFinal, 2), 'currency_id' => 'MXN'];
    foreach ($impuestosMonto as $im) $mpItems[] = ['id' => (string)(count($mpItems) + 1), 'title' => 'Impuesto ' . $im['nombre'] . ' (' . $im['tasa'] . '%)', 'quantity' => 1, 'unit_price' => round($im['monto'], 2), 'currency_id' => 'MXN'];
    $codigo = 'EK-' . strtoupper(base_convert((string)time(), 10, 36)) . strtoupper(substr(bin2hex(random_bytes(2)), 0, 4));
    $publica = env('PUBLIC_URL');
    if ($publica) $origin = rtrim($publica, '/');
    else $origin = ((!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http') . '://' . ($_SERVER['HTTP_HOST'] ?? 'localhost');
    $baseUrl = $b['base'] ?? 'carrito.html';
    $pref = [
      'items' => $mpItems,
      'external_reference' => $codigo,
      'back_urls' => ['success' => $baseUrl . '?pago=ok', 'failure' => $baseUrl . '?pago=cancelado', 'pending' => $baseUrl . '?pago=pendiente'],
      'auto_return' => 'approved',
      'notification_url' => $origin . '/api/webhook-mp',
    ];
    if (!empty($b['usuarioId'])) $pref['metadata'] = ['usuarioId' => (string)$b['usuarioId']];
    $r = http('https://api.mercadopago.com/checkout/preferences', ['method' => 'POST', 'headers' => ['Authorization' => 'Bearer ' . $secret, 'Content-Type' => 'application/json'], 'body' => json_encode($pref)]);
    if (!$r['ok']) json_resp(['ok' => false, 'error' => ($r['data']['message'] ?? 'Error de Mercado Pago')], $r['status']);
    json_resp(['ok' => true, 'url' => $r['data']['init_point'] ?? ($r['data']['sandbox_init_point'] ?? ''), 'id' => $r['data']['id'] ?? null]);
  }

  case '/api/webhook': {
    $raw = file_get_contents('php://input');
    $firma = $_SERVER['HTTP_STRIPE_SIGNATURE'] ?? '';
    $secreto = env('STRIPE_WEBHOOK_SECRET');
    $valida = false;
    if ($secreto && $firma) {
      $t = ''; $v1 = '';
      foreach (explode(',', $firma) as $p) {
        $i = strpos($p, '=');
        if ($i === false) continue;
        $k = trim(substr($p, 0, $i)); $v = trim(substr($p, $i + 1));
        if ($k === 't') $t = $v;
        if ($k === 'v1') $v1 = $v;
      }
      if ($t && $v1 && abs(time() - (int)$t) <= 300) {
        $esperado = hash_hmac('sha256', $t . '.' . $raw, $secreto);
        $valida = hash_equals($esperado, $v1);
      }
    }
    if (!$valida) { http_response_code(400); echo 'Firma inválida'; exit; }
    $event = json_decode($raw, true);
    if (is_array($event) && ($event['type'] ?? '') === 'checkout.session.completed') {
      $session = $event['data']['object'];
      $secret = env('STRIPE_SECRET_KEY');
      $li = http('https://api.stripe.com/v1/checkout/sessions/' . $session['id'] . '/line_items?expand[]=data.price.product', ['headers' => ['Authorization' => 'Bearer ' . $secret]]);
      $items = [];
      foreach (($li['data']['data'] ?? []) as $it) {
        $unit = (isset($it['price']['unit_amount']) ? $it['price']['unit_amount'] / 100 : (($it['amount_total'] ?? 0) / max(1, $it['quantity'] ?? 1)) / 100);
        $pers = null;
        $prod = $it['price']['product'] ?? null;
        $rawPers = $prod['metadata']['personalizacion'] ?? ($it['price']['metadata']['personalizacion'] ?? null);
        if ($rawPers) { $pers = json_decode($rawPers, true); }
        $items[] = ['nombre' => $it['description'] ?? ($prod['name'] ?? 'Artículo'), 'cantidad' => $it['quantity'] ?? 1, 'precio' => $unit, 'personalizacion' => $pers];
      }
      $total = (float)($session['amount_total'] ?? 0) / 100;
      $cliente = $session['customer_details']['name'] ?? ($session['customer_details']['email'] ?? 'Cliente');
      $email = $session['customer_details']['email'] ?? ($session['customer_email'] ?? '');
      $telefono = $session['customer_details']['phone'] ?? null;
      $dir = null;
      if (!empty($session['customer_details']['address'])) {
        $a = $session['customer_details']['address'];
        $dir = implode(', ', array_filter([$a['line1'] ?? null, $a['city'] ?? null, $a['postal_code'] ?? null]));
      }
      $usuarioId = $session['client_reference_id'] ?? null;
      if (!$usuarioId && $email) {
        $u = rest_call('/rest/v1/Usuario?email=eq.' . rawurlencode(strtolower(trim($email))) . '&select=id');
        if (!empty($u['data'][0]['id'])) $usuarioId = $u['data'][0]['id'];
      }
      $codigo = 'EK-' . strtoupper(base_convert((string)time(), 10, 36)) . strtoupper(substr(bin2hex(random_bytes(2)), 0, 4));
      $ped = rest_call('/rest/v1/Pedido', ['method' => 'POST', 'body' => ['cliente' => $cliente, 'estado' => 'PAGADO', 'subtotal' => $total, 'impuesto' => 0, 'envio' => 0, 'total' => $total, 'metodoPago' => 'Tarjeta (Stripe)', 'direccionEnvio' => $dir, 'usuarioId' => $usuarioId, 'telefono' => $telefono, 'codigo' => $codigo]]);
      $pedidoId = $ped['data'][0]['id'] ?? null;
      foreach ($items as $it) {
        rest_call('/rest/v1/DetallePedido', ['method' => 'POST', 'body' => ['pedidoId' => $pedidoId, 'nombreProducto' => $it['nombre'], 'cantidad' => $it['cantidad'], 'precioUnitario' => $it['precio'], 'tipoPrecio' => 'minorista', 'personalizacion' => $it['personalizacion']]]);
      }
      $num = 'EK-' . strtoupper(substr(($session['payment_intent'] ?? $session['id']), -10));
      rest_call('/rest/v1/Factura', ['method' => 'POST', 'body' => ['numero' => $num, 'pedidoId' => $pedidoId]]);
      if (env('RESEND_API_KEY') && $email) {
        $conf = [];
        foreach ((rest_call('/rest/v1/Configuracion?select=clave,valor')['data'] ?? []) as $c) $conf[$c['clave']] = $c['valor'];
        $html = factura_html($conf, $num, date('d/m/Y H:i'), $items, $total, $cliente, '#DA1D2A');
        http('https://api.resend.com/emails', ['method' => 'POST', 'headers' => ['Authorization' => 'Bearer ' . env('RESEND_API_KEY'), 'Content-Type' => 'application/json'], 'body' => json_encode(['from' => env('EMAIL_FROM', 'Taller Creativo EK <onboarding@resend.dev>'), 'to' => [$email], 'subject' => 'Tu factura · ' . ($conf['marca'] ?? 'Taller Creativo EK'), 'html' => $html])]);
      }
    }
    json_resp(['received' => true]);
  }

  case '/api/webhook-mp': {
    $b = leer_json();
    if (($b['type'] ?? '') !== 'payment') json_resp(['received' => true]);
    $id = $b['data']['id'] ?? ($b['id'] ?? '');
    $token = env('MERCADO_PAGO_ACCESS_TOKEN');
    if (!$id || !$token) json_resp(['received' => true]);
    $pr = http('https://api.mercadopago.com/v1/payments/' . rawurlencode((string)$id), ['headers' => ['Authorization' => 'Bearer ' . $token]]);
    if (!$pr['ok']) { http_response_code(400); echo 'No autorizado'; exit; }
    $pago = $pr['data'];
    if (!is_array($pago) || ($pago['status'] ?? '') !== 'approved') json_resp(['received' => true]);
    $codigo = $pago['external_reference'] ?? ('EK-' . strtoupper(substr((string)($pago['id'] ?? ''), -10)));
    $total = (float)($pago['transaction_amount'] ?? 0);
    $email = $pago['payer']['email'] ?? '';
    $cliente = trim(($pago['payer']['first_name'] ?? '') . ' ' . ($pago['payer']['last_name'] ?? '')) ?: ($email ?: 'Cliente');
    $usuarioId = $pago['metadata']['usuarioId'] ?? null;
    $items = $pago['additional_info']['items'] ?? [];
    $detalles = [];
    if (is_array($items) && $items) {
      foreach ($items as $it) $detalles[] = ['nombreProducto' => $it['title'] ?? 'Artículo', 'cantidad' => max(1, (int)($it['quantity'] ?? 1)), 'precioUnitario' => (float)($it['unit_price'] ?? 0), 'tipoPrecio' => 'minorista'];
    } else {
      $detalles[] = ['nombreProducto' => $pago['description'] ?? 'Pedido', 'cantidad' => 1, 'precioUnitario' => $total, 'tipoPrecio' => 'minorista'];
    }
    $ya = rest_call('/rest/v1/Pedido?codigo=eq.' . rawurlencode($codigo) . '&select=id');
    if (!empty($ya['data'][0])) json_resp(['received' => true]);
    $ped = rest_call('/rest/v1/Pedido', ['method' => 'POST', 'body' => ['cliente' => $cliente, 'estado' => 'PAGADO', 'subtotal' => $total, 'impuesto' => 0, 'envio' => 0, 'total' => $total, 'metodoPago' => 'Mercado Pago', 'direccionEnvio' => null, 'usuarioId' => $usuarioId, 'codigo' => $codigo]]);
    $pedidoId = $ped['data'][0]['id'] ?? null;
    foreach ($detalles as $d) rest_call('/rest/v1/DetallePedido', ['method' => 'POST', 'body' => ['pedidoId' => $pedidoId, 'nombreProducto' => $d['nombreProducto'], 'cantidad' => $d['cantidad'], 'precioUnitario' => $d['precioUnitario'], 'tipoPrecio' => $d['tipoPrecio']]]);
    $num = 'EK-' . strtoupper(substr((string)($pago['id'] ?? ''), -10));
    rest_call('/rest/v1/Factura', ['method' => 'POST', 'body' => ['numero' => $num, 'pedidoId' => $pedidoId]]);
    if (env('RESEND_API_KEY') && $email) {
      $conf = [];
      foreach ((rest_call('/rest/v1/Configuracion?select=clave,valor')['data'] ?? []) as $c) $conf[$c['clave']] = $c['valor'];
      $html = factura_html($conf, $num, date('d/m/Y H:i'), array_map(fn($d) => ['nombre' => $d['nombreProducto'], 'cantidad' => $d['cantidad'], 'precio' => $d['precioUnitario']], $detalles), $total, $cliente, '#009EE3');
      http('https://api.resend.com/emails', ['method' => 'POST', 'headers' => ['Authorization' => 'Bearer ' . env('RESEND_API_KEY'), 'Content-Type' => 'application/json'], 'body' => json_encode(['from' => env('EMAIL_FROM', 'Taller Creativo EK <onboarding@resend.dev>'), 'to' => [$email], 'subject' => 'Tu factura · ' . ($conf['marca'] ?? 'Taller Creativo EK'), 'html' => $html])]);
    }
    json_resp(['received' => true]);
  }

  default:
    json_resp(['ok' => false, 'error' => 'Ruta no encontrada'], 404);
}

function factura_html($conf, $num, $fecha, $items, $total, $cliente, $color) {
  $filas = '';
  foreach ($items as $it) {
    $filas .= '<tr><td>' . esc($it['nombre']) . '</td><td style="text-align:center">' . $it['cantidad'] . '</td><td style="text-align:right">' . money($it['precio']) . '</td><td style="text-align:right">' . money($it['precio'] * $it['cantidad']) . '</td></tr>';
  }
  return '<!doctype html><html><body style="margin:0;background:#f4f5f9;font-family:Arial,sans-serif;color:#1c2333"><div style="max-width:600px;margin:0 auto;padding:24px"><div style="background:' . $color . ';color:#fff;padding:22px 24px;border-radius:12px 12px 0 0"><h1 style="margin:0;font-size:20px">' . esc($conf['marca'] ?? 'Taller Creativo EK') . '</h1><div style="opacity:.9;font-size:13px">Factura de compra</div></div><div style="background:#fff;padding:24px;border-radius:0 0 12px 12px"><p>Hola <b>' . esc($cliente) . '</b>,</p><p>¡Gracias por tu compra! Tu pago fue <b>confirmado</b>.</p><p style="font-size:13px;color:#6b7280">Factura <b>' . esc($num) . '</b> · ' . esc($fecha) . '</p><table style="width:100%;border-collapse:collapse;font-size:14px"><thead><tr style="background:#f3f4f6"><th style="text-align:left;padding:8px">Artículo</th><th style="padding:8px">Cant.</th><th style="text-align:right;padding:8px">Precio</th><th style="text-align:right;padding:8px">Importe</th></tr></thead><tbody>' . $filas . '</tbody></table><div style="margin-top:18px;text-align:right;font-size:18px">Total: <b style="color:' . $color . '">' . money($total) . '</b></div><p style="font-size:12px;color:#6b7280;margin-top:22px;border-top:1px solid #e5e7eb;padding-top:14px">' . esc($conf['marca'] ?? '') . ' · ' . esc($conf['email'] ?? '') . '<br>Gracias por comprar en ' . esc($conf['marca'] ?? 'nuestra tienda') . '. Cualquier duda, responde este correo o escríbenos por WhatsApp.</p></div></div></body></html>';
}
