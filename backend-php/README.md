# Backend PHP con SQLite

Implementa las mismas 14 rutas `/api/*` con PDO (SQLite) y `curl`, para hosting compartido (cPanel, Hostinger, Apache).

## Requisitos

- PHP 7.4 o superior (recomendado 8.x).
- Extensiones: `pdo_sqlite`, `curl`, `mbstring`.
- Apache con `mod_rewrite` (para la regla de `/api/`).

## Estructura ideal en el hosting

```
public_html/                 <- contenido de site/ (HTML, assets, admin, img)
  api/
    index.php
    lib.php
    build.php
    .env                     <- tu configuración (no debe ser público)
  .htaccess                  <- el de site/, ya trae la regla de /api/ y bloquea *.db
  ...
db/
  taller.db                  <- una carpeta arriba de public_html (recomendado)
```

1. Sube el contenido de `site/` a `public_html/`.
2. Sube `backend-php/api/index.php`, `lib.php` y `build.php` a `public_html/api/`.
3. Sube `db/taller.db` a `db/` (un nivel arriba de `public_html/`). Si tu hosting solo permite `public_html/`, ponlo dentro (`public_html/db/taller.db`) y define `DB_PATH` en `.env`; el `.htaccess` bloquea `*.db`.
4. Copia `backend-php/.env.example` a `public_html/api/.env` y rellena `JWT_SECRET`, `PUBLIC_URL` y las claves que uses.
5. Permisos de escritura (755/775) para `public_html/img/uploads` y `public_html/assets`.

## Cómo deduce las rutas

- `SITE_DIR`: si existe `backend-php/../site` (repo), usa esa; si no, `public_html/` (un nivel arriba de `api/`).
- `DB_PATH`: si existe `backend-php/../db/taller.db` (repo), usa esa; si no, `../../db/taller.db` respecto a `api/`.
- `UPLOAD_DIR`: `SITE_DIR/img/uploads`.
- Se pueden fijar explícitamente en `.env`.

## Publicar cambios

El panel guarda en SQLite al instante. **Publicar cambios** ejecuta `build_site()` en PHP y reescribe `assets/ek-data.js`, `ek-config.js`, `ek-subcategorias.js` y `ek-blog-data.js` con los datos actuales. Si defines `DEPLOY_HOOK_URL`, además lo dispara.

## Webhooks

- Stripe: `https://<dominio>/api/webhook` (secreto en `STRIPE_WEBHOOK_SECRET`).
- Mercado Pago: `https://<dominio>/api/webhook-mp`; la URL de notificación se arma con `PUBLIC_URL`.

## Nginx (si no usas Apache)

```
location /api/ {
    try_files $uri /api/index.php?$query_string;
}
location ~ \.(db|sqlite|sqlite3|sql)$ { deny all; }
```

## Prueba local (opcional)

Con PHP instalado, desde la raíz del proyecto:

```bash
php -S 127.0.0.1:8001 -t site backend-php/_router_prueba.php
```

Abre `http://127.0.0.1:8001` (panel en `/admin`). El router de prueba manda `/api/*` a `api/index.php`; en producción esa regla la hace el `.htaccess`.

## Notas

- Las contraseñas nuevas se guardan con PBKDF2; las antiguas (bcrypt) se verifican con `password_verify`.
- `admin@ek.com` / `admin123`.
- Las imágenes subidas van a `img/uploads/`.
