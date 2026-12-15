<?php
// Propiedad de Taller Creativo EK · diciembre de 2026
// Desarrollado por Luis Alan Álvarez Ramírez
// ============================================================================
//  TALLER CREATIVO EK · Utilidades del backend PHP (SQLite)
//  · .env · JWT HS256 · contraseñas PBKDF2/bcrypt · puente REST sobre PDO
// ============================================================================

$GLOBALS['__env'] = null;

function cargar_env() {
  if ($GLOBALS['__env'] !== null) return $GLOBALS['__env'];
  $mapa = [];
  foreach ([__DIR__ . '/.env', __DIR__ . '/../.env'] as $archivo) {
    if (!is_file($archivo)) continue;
    foreach (file($archivo, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $linea) {
      if (preg_match('/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$/', $linea, $m)) {
        $mapa[$m[1]] = trim($m[2], " \t\"'");
      }
    }
  }
  $GLOBALS['__env'] = $mapa;
  return $mapa;
}

function env($k, $def = null) {
  $v = getenv($k);
  if ($v !== false && $v !== '') return $v;
  $m = cargar_env();
  return (isset($m[$k]) && $m[$k] !== '') ? $m[$k] : $def;
}

function json_resp($data, $status = 200) {
  http_response_code($status);
  header('Content-Type: application/json; charset=utf-8');
  header('Access-Control-Allow-Origin: *');
  header('Access-Control-Allow-Headers: authorization, content-type');
  header('Access-Control-Allow-Methods: GET, POST, PATCH, DELETE, OPTIONS');
  echo json_encode($data);
  exit;
}

function leer_json() {
  $raw = file_get_contents('php://input');
  $d = json_decode($raw, true);
  return is_array($d) ? $d : [];
}

function b64url($s) { return rtrim(strtr(base64_encode($s), '+/', '-_'), '='); }
function b64url_decode($s) { return base64_decode(strtr($s, '-_', '+/')); }

function sign_jwt($payload, $secret, $exp = 28800) {
  $header = ['alg' => 'HS256', 'typ' => 'JWT'];
  $p = array_merge($payload, ['iat' => time(), 'exp' => time() + $exp]);
  $h = b64url(json_encode($header));
  $b = b64url(json_encode($p));
  $sig = hash_hmac('sha256', "$h.$b", $secret, true);
  return "$h.$b." . b64url($sig);
}

function verify_jwt($token, $secret) {
  $parts = explode('.', (string)$token);
  if (count($parts) !== 3) return null;
  list($h, $b, $s) = $parts;
  $expected = hash_hmac('sha256', "$h.$b", $secret, true);
  if (!hash_equals($expected, b64url_decode($s))) return null;
  $p = json_decode(b64url_decode($b), true);
  if (!is_array($p) || (isset($p['exp']) && time() >= $p['exp'])) return null;
  return $p;
}

function token_de() {
  $auth = isset($_SERVER['HTTP_AUTHORIZATION']) ? $_SERVER['HTTP_AUTHORIZATION'] : '';
  return (strpos($auth, 'Bearer ') === 0) ? substr($auth, 7) : '';
}

function uuidv4() {
  $d = random_bytes(16);
  $d[6] = chr((ord($d[6]) & 0x0f) | 0x40);
  $d[8] = chr((ord($d[8]) & 0x3f) | 0x80);
  return vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex($d), 4));
}

// ------------------------------ Contraseñas ------------------------------
function hash_password($password, $iter = 10000) {
  $salt = random_bytes(16);
  $hash = hash_pbkdf2('sha256', (string)$password, $salt, $iter, 32, true);
  return 'pbkdf2$' . $iter . '$' . bin2hex($salt) . '$' . bin2hex($hash);
}

function verify_password($password, $stored) {
  if (!$stored) return false;
  if (strpos($stored, 'pbkdf2$') === 0) {
    $partes = explode('$', $stored);
    if (count($partes) !== 4) return false;
    $iter = (int)$partes[1];
    $salt = hex2bin($partes[2]);
    $esperado = hex2bin($partes[3]);
    $hash = hash_pbkdf2('sha256', (string)$password, $salt, $iter, 32, true);
    return hash_equals($esperado, $hash);
  }
  return password_verify((string)$password, $stored); // bcrypt de la base original
}

// ------------------------------ Base de datos ------------------------------
function ruta_db() {
  if (env('DB_PATH')) return env('DB_PATH');
  if (is_file(__DIR__ . '/../../db/taller.db')) return __DIR__ . '/../../db/taller.db';
  if (is_file(__DIR__ . '/../db/taller.db')) return __DIR__ . '/../db/taller.db';
  return __DIR__ . '/../../db/taller.db';
}
function ruta_sitio() {
  if (env('SITE_DIR')) return rtrim(env('SITE_DIR'), '/');
  if (is_dir(__DIR__ . '/../../site')) return __DIR__ . '/../../site';
  if (is_dir(__DIR__ . '/../site')) return __DIR__ . '/../site';
  return __DIR__ . '/..';
}
function ruta_uploads() {
  if (env('UPLOAD_DIR')) return rtrim(env('UPLOAD_DIR'), '/');
  return ruta_sitio() . '/img/uploads';
}

function db() {
  static $pdo = null;
  if ($pdo === null) {
    $pdo = new PDO('sqlite:' . ruta_db());
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
    $pdo->exec('PRAGMA foreign_keys = ON');
  }
  return $pdo;
}

// ------------------------------ Metadatos ------------------------------
function tablas_meta() {
  static $t = null;
  if ($t !== null) return $t;
  $t = [
    'Usuario' => ['id','nombre','email','contrasena','rol','telefono','activo','creadoEn'],
    'Categoria' => ['id','nombre','slug','descripcion','imagen','orden','activo','esPrincipal','grupo','emoji','enNav','enSidebar','keywords','epoca'],
    'Subcategoria' => ['id','nombre','slug','icono','iconoImagen','orden','activo','padreId'],
    'Producto' => ['id','nombre','slug','descripcion','numeroArticulo','colores','tallas','caracteristicas','keywords','destacado','activo','nuevo','liquidacion','precioMinorista','precioDistribuidor','precioAnterior','stock','vendidos','calificacion','imagen','imagenes','imagenes_mini','imagen_personalizacion','imagenes_personalizacion','print_area','print_areas','personalizacion_campos','personalizable','creadoEn'],
    'Variante' => ['id','productoId','talla','color','stock','extra','precio','precioDistribuidor','imagen','imagen_personalizacion','print_area','areas_campos'],
    'Resena' => ['id','productoId','usuarioId','autor','ciudad','estrellas','comentario','fecha','aprobada','creadoEn'],
    'Pedido' => ['id','usuarioId','cliente','telefono','codigo','estado','subtotal','impuesto','envio','total','direccionEnvio','metodoPago','creadoEn'],
    'DetallePedido' => ['id','pedidoId','productoId','nombreProducto','cantidad','precioUnitario','tipoPrecio','talla','personalizacion'],
    'Factura' => ['id','numero','pedidoId','pdfUrl','creadoEn'],
    'Cotizacion' => ['id','nombre','telefono','email','producto','descripcion','cantidad','materiales','medidas','fecha','imagen','estado','creadoEn'],
    'Articulo' => ['id','titulo','slug','resumen','contenido','bloques','imagen','publicado','autor','categoria','keywords','minutos','fecha','creadoEn','actualizadoEn'],
    'Banner' => ['id','titulo','subtitulo','imagen','enlace','boton','keywords','etiqueta','chip','chipMostrar','off','offMostrar','trust','trustMostrar','fuente','tema','orden','activo','creadoEn'],
    'Cupon' => ['id','codigo','tipo','valor','minimo','texto','activo','usos','creadoEn'],
    'Pagina' => ['id','slug','nombre','bloques','actualizadoEn'],
    'Configuracion' => ['id','clave','valor'],
    'Auditoria' => ['id','adminId','accion','detalle','creadoEn'],
    '_CategoriaToProducto' => ['A','B'],
    '_ProductoToSubcategoria' => ['A','B'],
    '_CategoriaToSubcategoria' => ['A','B'],
  ];
  return $t;
}
function json_cols() {
  return [
    'Producto' => ['colores','tallas','caracteristicas','imagenes','imagenes_personalizacion','print_areas','imagenes_mini','print_area','personalizacion_campos'],
    'Variante' => ['print_area','areas_campos'],
    'Banner' => ['trust'], 'Articulo' => ['bloques'], 'Pagina' => ['bloques'], 'DetallePedido' => ['personalizacion'],
  ];
}
function bool_cols() {
  return [
    'Usuario' => ['activo'], 'Categoria' => ['activo','esPrincipal','enNav','enSidebar'], 'Subcategoria' => ['activo'],
    'Producto' => ['destacado','activo','nuevo','liquidacion','personalizable'], 'Resena' => ['aprobada'],
    'Banner' => ['chipMostrar','offMostrar','trustMostrar','activo'], 'Cupon' => ['activo'],
  ];
}
function existe_tabla($t) { $m = tablas_meta(); return isset($m[$t]); }
function existe_columna($t, $c) { $m = tablas_meta(); return isset($m[$t]) && in_array($c, $m[$t], true); }

function normalizar_fila($tabla, $row) {
  $j = json_cols(); $b = bool_cols();
  $js = isset($j[$tabla]) ? $j[$tabla] : [];
  $bs = isset($b[$tabla]) ? $b[$tabla] : [];
  foreach ($row as $col => $v) {
    if (in_array($col, $bs, true) && $v !== null) $row[$col] = ($v == 1 || $v === true || $v === '1' || $v === 'true');
    elseif (in_array($col, $js, true) && is_string($v)) {
      $dec = json_decode($v, true);
      if ($dec !== null) $row[$col] = $dec;
    }
  }
  return $row;
}

function serializar_fila($tabla, $body) {
  $j = json_cols(); $b = bool_cols();
  $js = isset($j[$tabla]) ? $j[$tabla] : [];
  $bs = isset($b[$tabla]) ? $b[$tabla] : [];
  $out = [];
  foreach ($body as $col => $v) {
    if (!existe_columna($tabla, $col)) continue;
    if (in_array($col, $bs, true)) $v = ($v === true || $v === 1 || $v === '1' || $v === 'true') ? 1 : 0;
    elseif (in_array($col, $js, true)) $v = ($v === null || $v === '') ? null : (is_string($v) ? $v : json_encode($v, JSON_UNESCAPED_UNICODE));
    $out[$col] = $v;
  }
  return $out;
}

// ------------------------------ Puente REST ------------------------------
function parsear_query($qs) {
  $pares = [];
  if ($qs === '') return $pares;
  foreach (explode('&', $qs) as $par) {
    if ($par === '') continue;
    $i = strpos($par, '=');
    if ($i === false) $pares[] = [urldecode($par), ''];
    else $pares[] = [urldecode(substr($par, 0, $i)), urldecode(substr($par, $i + 1))];
  }
  return $pares;
}
function dividir_comas($texto) {
  $out = []; $nivel = 0; $actual = '';
  for ($i = 0; $i < strlen($texto); $i++) {
    $ch = $texto[$i];
    if ($ch === '(') $nivel++;
    if ($ch === ')') $nivel--;
    if ($ch === ',' && $nivel === 0) { $out[] = trim($actual); $actual = ''; }
    else $actual .= $ch;
  }
  if (trim($actual) !== '') $out[] = trim($actual);
  return $out;
}

function rest_call($path, $opts = []) {
  $method = strtoupper(isset($opts['method']) ? $opts['method'] : 'GET');
  $body = isset($opts['body']) ? $opts['body'] : null;
  $qpos = strpos($path, '?');
  $ruta = $qpos === false ? $path : substr($path, 0, $qpos);
  $qs = $qpos === false ? '' : substr($path, $qpos + 1);

  if (strpos($ruta, '/rest/v1/rpc/') === 0) {
    $nombre = substr($ruta, strlen('/rest/v1/rpc/'));
    try {
      return ['ok' => true, 'status' => 200, 'data' => rpc_call($nombre, is_array($body) ? $body : [])];
    } catch (Exception $e) {
      return ['ok' => false, 'status' => 400, 'data' => ['message' => $e->getMessage()]];
    }
  }
  if (strpos($ruta, '/rest/v1/') !== 0) return ['ok' => false, 'status' => 400, 'data' => ['message' => 'Ruta inválida']];
  $tabla = explode('/', substr($ruta, strlen('/rest/v1/')))[0];
  if (!existe_tabla($tabla)) return ['ok' => false, 'status' => 404, 'data' => ['message' => 'Tabla no permitida: ' . $tabla]];

  try {
    $pares = parsear_query($qs);
    $params = [];
    $reservados = ['select' => null, 'order' => null, 'limit' => null, 'offset' => null];
    $filtros = [];
    foreach ($pares as $par) {
      list($k, $v) = $par;
      if (array_key_exists($k, $reservados)) { $reservados[$k] = $v; continue; }
      if (!existe_columna($tabla, $k)) throw new Exception('column ' . $k . ' does not exist');
      if ($v === 'is.null') $filtros[] = [$k, 'IS NULL', null];
      elseif (strpos($v, 'eq.') === 0) $filtros[] = [$k, '=', substr($v, 3)];
      elseif (strpos($v, 'neq.') === 0) $filtros[] = [$k, '!=', substr($v, 4)];
      elseif (strpos($v, 'in.(') === 0 && substr($v, -1) === ')') {
        $vals = array_values(array_filter(array_map('trim', explode(',', substr($v, 4, -1))), fn($x) => $x !== ''));
        $filtros[] = [$k, 'IN', $vals];
      } else throw new Exception('operador no soportado: ' . $v);
    }

    // Columnas del select
    $cols = []; $embebidos = [];
    $sel = $reservados['select'];
    if ($sel === null || trim($sel) === '' || trim($sel) === '*') $cols = tablas_meta()[$tabla];
    else {
      foreach (dividir_comas($sel) as $tok) {
        if (preg_match('/^([A-Za-z_][A-Za-z0-9_]*)\((.+)\)$/', $tok, $m)) $embebidos[] = [$m[1], array_map('trim', explode(',', $m[2]))];
        elseif ($tok === '*') $cols = array_merge($cols, tablas_meta()[$tabla]);
        else {
          if (!existe_columna($tabla, $tok)) throw new Exception('column ' . $tok . ' does not exist');
          $cols[] = $tok;
        }
      }
      $cols = array_values(array_unique($cols));
      if (!$cols) $cols = tablas_meta()[$tabla];
    }

    $where = ''; $wparams = [];
    if ($filtros) {
      $partes = [];
      foreach ($filtros as $f) {
        list($col, $op, $val) = $f;
        if ($op === 'IS NULL') { $partes[] = '"' . $col . '" IS NULL'; continue; }
        if ($op === 'IN') {
          if (!$val) { $partes[] = '0'; continue; }
          $partes[] = '"' . $col . '" IN (' . implode(',', array_fill(0, count($val), '?')) . ')';
          foreach ($val as $x) $wparams[] = filtro_valor($tabla, $col, $x);
          continue;
        }
        $partes[] = '"' . $col . '" ' . $op . ' ?';
        $wparams[] = filtro_valor($tabla, $col, $val);
      }
      if ($partes) $where = ' WHERE ' . implode(' AND ', $partes);
    }

    $order = '';
    if ($reservados['order']) {
      $ord = [];
      foreach (explode(',', $reservados['order']) as $p) {
        $p = trim($p);
        if ($p === '') continue;
        $seg = explode('.', $p);
        $col = $seg[0]; $dir = isset($seg[1]) ? strtolower($seg[1]) : 'asc';
        if (!existe_columna($tabla, $col)) throw new Exception('column ' . $col . ' does not exist');
        $ord[] = '"' . $col . '" ' . ($dir === 'desc' ? 'DESC' : 'ASC');
      }
      if ($ord) $order = ' ORDER BY ' . implode(',', $ord);
    }
    $limit = '';
    if ($reservados['limit'] !== null && preg_match('/^\d+$/', $reservados['limit'])) $limit = ' LIMIT ' . $reservados['limit'];

    $pdo = db();
    if ($method === 'GET') {
      $sql = 'SELECT ' . implode(',', array_map(fn($c) => '"' . $c . '"', $cols)) . ' FROM "' . $tabla . '"' . $where . $order . $limit;
      $st = $pdo->prepare($sql); $st->execute($wparams);
      $filas = array_map(fn($r) => normalizar_fila($tabla, $r), $st->fetchAll());
      $filas = embeber_filas($tabla, $filas, $embebidos);
      return ['ok' => true, 'status' => 200, 'data' => $filas];
    }

    if ($method === 'POST') {
      $cuerpos = isset($opts['body']) && es_lista($body) ? $body : [$body ?: []];
      $creados = [];
      foreach ($cuerpos as $c) $creados[] = insertar_fila($tabla, is_array($c) ? $c : []);
      return ['ok' => true, 'status' => 201, 'data' => $creados];
    }

    if ($method === 'PATCH') {
      $fila = serializar_fila($tabla, is_array($body) ? $body : []);
      $meta = tablas_meta();
      if (in_array('actualizadoEn', $meta[$tabla], true) && !isset($fila['actualizadoEn'])) $fila['actualizadoEn'] = gmdate('Y-m-d\TH:i:s\Z');
      $upd = [];
      $sets = [];
      foreach ($fila as $c => $v) {
        if ($c === 'id') continue;
        $sets[] = '"' . $c . '" = ?';
        $upd[] = $v;
      }
      if (!$sets) return ['ok' => true, 'status' => 200, 'data' => []];
      $sql = 'UPDATE "' . $tabla . '" SET ' . implode(', ', $sets) . $where;
      $st = $pdo->prepare($sql); $st->execute(array_merge($upd, $wparams));
      $st2 = $pdo->prepare('SELECT ' . implode(',', array_map(fn($c) => '"' . $c . '"', $cols)) . ' FROM "' . $tabla . '"' . $where . $order . $limit);
      $st2->execute($wparams);
      $filas = array_map(fn($r) => normalizar_fila($tabla, $r), $st2->fetchAll());
      $filas = embeber_filas($tabla, $filas, $embebidos);
      return ['ok' => true, 'status' => 200, 'data' => $filas];
    }

    if ($method === 'DELETE') {
      $stsel = $pdo->prepare('SELECT ' . implode(',', array_map(fn($c) => '"' . $c . '"', $cols)) . ' FROM "' . $tabla . '"' . $where . $order . $limit);
      $stsel->execute($wparams);
      $previas = array_map(fn($r) => normalizar_fila($tabla, $r), $stsel->fetchAll());
      $stdel = $pdo->prepare('DELETE FROM "' . $tabla . '"' . $where);
      $stdel->execute($wparams);
      return ['ok' => true, 'status' => 200, 'data' => $previas];
    }
    return ['ok' => false, 'status' => 405, 'data' => ['message' => 'Método no soportado']];
  } catch (Exception $e) {
    return ['ok' => false, 'status' => 400, 'data' => ['message' => $e->getMessage()]];
  }
}

function es_lista($arr) {
  if (!is_array($arr)) return false;
  return array_keys($arr) === range(0, count($arr) - 1);
}

function filtro_valor($tabla, $col, $v) {
  $b = bool_cols();
  $bs = isset($b[$tabla]) ? $b[$tabla] : [];
  if (in_array($col, $bs, true)) {
    if ($v === 'true') return 1;
    if ($v === 'false') return 0;
  }
  return $v;
}

function insertar_fila($tabla, $obj) {
  $pdo = db();
  $fila = serializar_fila($tabla, $obj);
  $meta = tablas_meta();
  if (in_array('id', $meta[$tabla], true) && empty($fila['id'])) $fila['id'] = uuidv4();
  if (in_array('creadoEn', $meta[$tabla], true) && empty($fila['creadoEn'])) $fila['creadoEn'] = gmdate('Y-m-d\TH:i:s\Z');
  if (in_array('actualizadoEn', $meta[$tabla], true) && empty($fila['actualizadoEn'])) $fila['actualizadoEn'] = gmdate('Y-m-d\TH:i:s\Z');
  if (!$fila) throw new Exception('Sin columnas válidas para insertar');
  $cols = array_keys($fila);
  $sql = 'INSERT INTO "' . $tabla . '" (' . implode(',', array_map(fn($c) => '"' . $c . '"', $cols)) . ') VALUES (' . implode(',', array_fill(0, count($cols), '?')) . ')';
  $st = $pdo->prepare($sql);
  $st->execute(array_values($fila));
  if (!empty($fila['id'])) {
    $st2 = $pdo->prepare('SELECT * FROM "' . $tabla . '" WHERE "id" = ? LIMIT 1');
    $st2->execute([$fila['id']]);
    $r = $st2->fetch();
    return normalizar_fila($tabla, $r ?: $fila);
  }
  return normalizar_fila($tabla, $fila);
}

function embeber_filas($tabla, $filas, $embebidos) {
  $relaciones = ['Resena' => ['Producto' => ['fk' => 'productoId', 'pk' => 'id']]];
  foreach ($embebidos as $emb) {
    list($otra, $cols) = $emb;
    if (!isset($relaciones[$tabla][$otra])) continue;
    $rel = $relaciones[$tabla][$otra];
    $ids = [];
    foreach ($filas as $f) if (!empty($f[$rel['fk']])) $ids[$f[$rel['fk']]] = true;
    $mapa = [];
    if ($ids) {
      $ph = implode(',', array_fill(0, count($ids), '?'));
      $st = db()->prepare('SELECT ' . implode(',', array_map(fn($c) => '"' . $c . '"', $cols)) . ', "' . $rel['pk'] . '" AS __pk FROM "' . $otra . '" WHERE "' . $rel['pk'] . '" IN (' . $ph . ')');
      $st->execute(array_keys($ids));
      foreach ($st->fetchAll() as $r) {
        $pk = $r['__pk']; unset($r['__pk']);
        $mapa[$pk] = normalizar_fila($otra, $r);
      }
    }
    foreach ($filas as &$f) $f[$otra] = isset($mapa[$f[$rel['fk']]]) ? $mapa[$f[$rel['fk']]] : null;
    unset($f);
  }
  return $filas;
}

// ------------------------------ RPC ------------------------------
function rpc_call($nombre, $b) {
  $pdo = db();
  if ($nombre === 'ek_login') {
    $email = strtolower(trim(isset($b['p_email']) ? $b['p_email'] : ''));
    $st = $pdo->prepare('SELECT * FROM "Usuario" WHERE lower("email") = lower(?) LIMIT 1');
    $st->execute([$email]);
    $u = $st->fetch();
    if (!$u || !$u['activo']) return ['ok' => false];
    if (!verify_password(isset($b['p_password']) ? $b['p_password'] : '', $u['contrasena'])) return ['ok' => false];
    return ['ok' => true, 'id' => $u['id'], 'nombre' => $u['nombre'], 'email' => $u['email'], 'rol' => $u['rol'], 'telefono' => $u['telefono']];
  }
  if ($nombre === 'ek_registrar_cliente') {
    $email = strtolower(trim(isset($b['p_email']) ? $b['p_email'] : ''));
    $st = $pdo->prepare('SELECT "id" FROM "Usuario" WHERE lower("email") = lower(?) LIMIT 1');
    $st->execute([$email]);
    if ($st->fetch()) return ['ok' => false, 'error' => 'Ya existe una cuenta con ese correo'];
    $id = uuidv4();
    $hash = hash_password(isset($b['p_password']) ? $b['p_password'] : '');
    $st = $pdo->prepare('INSERT INTO "Usuario" ("id","nombre","email","contrasena","rol","telefono","activo","creadoEn") VALUES (?,?,?,?,?,?,?,?)');
    $st->execute([$id, isset($b['p_nombre']) ? $b['p_nombre'] : '', $email, $hash, 'CLIENTE', isset($b['p_telefono']) ? $b['p_telefono'] : null, 1, gmdate('Y-m-d\TH:i:s\Z')]);
    return ['ok' => true, 'id' => $id, 'nombre' => isset($b['p_nombre']) ? $b['p_nombre'] : '', 'email' => $email, 'rol' => 'CLIENTE', 'telefono' => isset($b['p_telefono']) ? $b['p_telefono'] : null];
  }
  if ($nombre === 'ek_actualizar_perfil') {
    $st = $pdo->prepare('SELECT * FROM "Usuario" WHERE "id" = ? LIMIT 1');
    $st->execute([isset($b['p_id']) ? $b['p_id'] : '']);
    $u = $st->fetch();
    if (!$u) return ['ok' => false, 'error' => 'Usuario no encontrado'];
    $nombre = (isset($b['p_nombre']) && $b['p_nombre'] !== '') ? $b['p_nombre'] : $u['nombre'];
    $telefono = array_key_exists('p_telefono', $b) ? ($b['p_telefono'] ?: null) : $u['telefono'];
    $hash = !empty($b['p_password']) ? hash_password($b['p_password']) : $u['contrasena'];
    $st = $pdo->prepare('UPDATE "Usuario" SET "nombre" = ?, "telefono" = ?, "contrasena" = ? WHERE "id" = ?');
    $st->execute([$nombre, $telefono, $hash, $u['id']]);
    return ['ok' => true, 'nombre' => $nombre, 'telefono' => $telefono];
  }
  if ($nombre === 'ek_upsert_usuario') {
    $email = strtolower(trim(isset($b['p_email']) ? $b['p_email'] : ''));
    if ($email === '') throw new Exception('Correo inválido');
    $st = $pdo->prepare('SELECT * FROM "Usuario" WHERE lower("email") = lower(?) LIMIT 1');
    $st->execute([$email]);
    $u = $st->fetch();
    $rol = isset($b['p_rol']) ? $b['p_rol'] : 'CLIENTE';
    $activo = (!empty($b['p_activo']) && $b['p_activo'] !== 'false' && $b['p_activo'] !== '0') ? 1 : 0;
    if ($u) {
      $hash = !empty($b['p_password']) ? hash_password($b['p_password']) : $u['contrasena'];
      $st = $pdo->prepare('UPDATE "Usuario" SET "nombre" = ?, "rol" = ?, "telefono" = ?, "activo" = ?, "contrasena" = ? WHERE "id" = ?');
      $st->execute([isset($b['p_nombre']) ? $b['p_nombre'] : $u['nombre'], $rol, isset($b['p_telefono']) ? $b['p_telefono'] : null, $activo, $hash, $u['id']]);
      return ['ok' => true, 'id' => $u['id']];
    }
    $id = !empty($b['p_id']) ? $b['p_id'] : uuidv4();
    $hash = !empty($b['p_password']) ? hash_password($b['p_password']) : '';
    $st = $pdo->prepare('INSERT INTO "Usuario" ("id","nombre","email","contrasena","rol","telefono","activo","creadoEn") VALUES (?,?,?,?,?,?,?,?)');
    $st->execute([$id, isset($b['p_nombre']) ? $b['p_nombre'] : '', $email, $hash, $rol, isset($b['p_telefono']) ? $b['p_telefono'] : null, $activo, gmdate('Y-m-d\TH:i:s\Z')]);
    return ['ok' => true, 'id' => $id];
  }
  throw new Exception('Función no permitida: ' . $nombre);
}

// ------------------------------ Imágenes ------------------------------
function guardar_imagen($ruta, $bytes, $mime) {
  $base = ruta_uploads();
  $destino = $base . '/' . ltrim($ruta, '/');
  $dir = dirname($destino);
  if (!is_dir($dir)) @mkdir($dir, 0775, true);
  if (file_put_contents($destino, $bytes) === false) throw new Exception('No se pudo guardar la imagen');
  return '/img/uploads/' . ltrim($ruta, '/');
}

// ------------------------------ Conf ------------------------------
function conf_valor($clave) {
  $r = rest_call('/rest/v1/Configuracion?clave=eq.' . rawurlencode($clave) . '&select=valor');
  return ($r['ok'] && !empty($r['data'][0])) ? $r['data'][0]['valor'] : null;
}

function http($url, $opts = []) {
  $ch = curl_init($url);
  $headers = isset($opts['headers']) ? $opts['headers'] : [];
  $flat = [];
  foreach ($headers as $k => $v) $flat[] = "$k: $v";
  curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
  curl_setopt($ch, CURLOPT_HTTPHEADER, $flat);
  curl_setopt($ch, CURLOPT_TIMEOUT, 30);
  if (isset($opts['method'])) curl_setopt($ch, CURLOPT_CUSTOMREQUEST, $opts['method']);
  if (isset($opts['body'])) curl_setopt($ch, CURLOPT_POSTFIELDS, $opts['body']);
  $resp = curl_exec($ch);
  $status = curl_getinfo($ch, CURLINFO_HTTP_CODE);
  curl_close($ch);
  $data = json_decode($resp, true);
  return ['ok' => ($status >= 200 && $status < 300), 'status' => $status, 'data' => ($data === null ? $resp : $data)];
}

function esc($t) { return htmlspecialchars((string)$t, ENT_QUOTES, 'UTF-8'); }
function money($n) { return '$' . number_format((float)$n, 2, '.', ','); }
