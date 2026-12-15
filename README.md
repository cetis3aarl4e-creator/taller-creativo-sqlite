# Taller Creativo EK · adaptación a SQLite (sin Supabase)

Copia aislada de la tienda **Taller Creativo EK** para funcionar con **SQLite** en lugar de Supabase.
Mantiene **todas las funciones** (tienda, personalizador, carrito, cotizaciones, cuentas, panel administrativo, pagos con Stripe y Mercado Pago, correo con Resend) y conserva los interruptores de **modo catálogo** y **usuarios** desde el panel.

Se puede desplegar en tres entornos con el mismo código y la misma base:

| Entorno | Base de datos | Imágenes | Backend |
|---|---|---|---|
| **Cloudflare Pages** | D1 (SQLite de Cloudflare) | R2 | Pages Functions (`functions/`) |
| **Node.js** (local, VPS) | archivo `db/taller.db` | carpeta `site/img/uploads` | `backend-node/server.js` |
| **PHP** (cPanel, Hostinger) | archivo `db/taller.db` | carpeta `img/uploads` | `backend-php/api/index.php` |

## Estado inicial

- **Modo catálogo activado** (`suspension: true`) y **cuentas de cliente desactivadas** (`loginDeshabilitado: true`), tal como venía la configuración original. Se cambian en **Panel → Configuración** y se aplican con **Publicar cambios**.
- Administrador: **admin@ek.com / admin123** (se guarda con PBKDF2).
- Los otros 3 usuarios conservan su contraseña original (hash bcrypt). El panel puede asignarles una nueva; esa nueva se guarda con PBKDF2.
- Las 9 imágenes que apuntaban a Supabase Storage se vaciaron a propósito: se vuelven a subir desde el panel (**Productos, Variantes, Banners, Blog, Categorías**).

## Datos incluidos

101 productos · 22 categorías · 56 subcategorías · 10 banners · 10 reseñas · 8 artículos de blog · 47 claves de configuración · 4 cupones · 4 usuarios · 5 pedidos históricos. La base pesa ~1 MB.

## Estructura

```
site/                 Tienda y panel (HTML, CSS, JS, imágenes). Sin Supabase.
  assets/             ek-data.js, ek-config.js, ek-subcategorias.js, ek-blog-data.js (generados)
  admin/              Panel administrativo
functions/            API (Pages Functions). Los mismos handlers los usa Node.
  _lib/               auth (JWT/PBKDF2), db (puente REST sobre SQLite/D1), storage, columns
  api/                14 endpoints: login, registro, me, perfil, mis-pedidos, admin, publish,
                      upload, subir-personalizacion, cotizaciones, checkout, checkout-mp, webhook, webhook-mp
  img/uploads/[[path]].js   Sirve imágenes desde R2 en Cloudflare
db/
  schema.sqlite.sql   Esquema de las 19 tablas
  seed.sqlite.sql     Datos (INSERT)
  taller.db           Base SQLite lista para Node/PHP
build/
  mapear.mjs          Filas → archivos ek-*.js
  build-sqlite.mjs    SQLite → assets (Node/PHP-local)
  build-d1.mjs        D1 (API REST) → assets (Cloudflare Pages)
  exportar-supabase.mjs  Exportó los datos actuales de Supabase (solo referencia)
  generar-seed.mjs    Genera seed.sql y migraciones D1
  prueba-node.mjs     Prueba de humo del backend Node
migrations/           Migraciones D1 (0001_schema.sql, 0002_seed.sql)
backend-node/         Servidor Node con node:http + node:sqlite (sin dependencias obligatorias)
backend-php/          Backend PHP (PDO SQLite, curl)
wrangler.toml         Cloudflare Pages + D1 + R2
```

## Comandos útiles

```bash
npm install                 # instala bcryptjs (para verificar hashes bcrypt antiguos)
node build/build-sqlite.mjs # regenera site/assets desde db/taller.db
node build/build-d1.mjs     # regenera site/assets desde D1 (requiere variables de Cloudflare)
node build/crear-import-d1.mjs # genera db/d1_import.sql (esquema + datos en un archivo)
node build/crear-consola-d1.mjs # parte el SQL en bloques para la Console de D1 (db/d1_console/)
node backend-node/server.js # levanta la tienda en http://localhost:3000
node build/prueba-node.mjs  # prueba de humo (login, panel, imágenes, publicar)
python build/prueba-visual.py # prueba visual de la tienda (requiere Python + Playwright + Edge)
python build/prueba-panel.py  # prueba visual del login y panel
```

Para probar el backend PHP en local: `php -S 127.0.0.1:8001 -t site backend-php/_router_prueba.php` (ver `backend-php/README.md`).

## Despliegue

- **Cloudflare Pages (D1 + R2):** ver [DEPLOY_CLOUDFLARE.md](DEPLOY_CLOUDFLARE.md).
- **Node:** ver [backend-node/README.md](backend-node/README.md).
- **PHP:** ver [backend-php/README.md](backend-php/README.md).

## Nota sobre datos y seguridad

Este repositorio público incluye `db/taller.db`, `db/seed.sqlite.sql` y `migrations/0002_seed.sql`, que contienen el catálogo y datos reales de la tienda: correos y teléfonos de los 4 usuarios (contraseñas cifradas) y 5 pedidos históricos. Si no quieres exponer esa información, cambia el repositorio a **privado** o borra esos registros antes de publicar. La contraseña inicial del administrador es `admin123`; cámbiala en **Panel → Configuración → Usuarios** en cuanto despliegues.

## Notas

- El botón **Publicar cambios** del panel: en Node/PHP regenera los archivos estáticos al instante; en Cloudflare dispara el Deploy Hook y el build vuelve a generar los archivos desde D1.
- Los webhooks deben apuntar al dominio final:
  - Stripe: `https://<dominio>/api/webhook`
  - Mercado Pago: `https://<dominio>/api/webhook-mp`
- Las claves (JWT, Stripe, Mercado Pago, Resend) van en variables de entorno; `.env` está en `.gitignore`.
- No se usa Supabase en tiempo de ejecución: ni URL, ni claves, ni Storage.

## Propiedad y créditos

Propiedad de Taller Creativo EK · diciembre de 2026. Todos los derechos reservados.

Desarrollado por Luis Alan Álvarez Ramírez.
