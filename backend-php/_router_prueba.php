<?php
// Propiedad de Taller Creativo EK · diciembre de 2026
// Desarrollado por Luis Alan Álvarez Ramírez
// Router solo para probar el backend PHP con `php -S` (en producción lo hace .htaccess).
$uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
if (strpos($uri, '/api/') === 0) {
    require __DIR__ . '/api/index.php';
    return true;
}
return false;
