# Despliegue en Cloudflare Pages (D1 + R2)

Requisitos: cuenta de Cloudflare, Node 22.5 o superior (para `node:sqlite` y `npx wrangler`) y el repositorio en GitHub.

## 1. Crear la base D1

```bash
npx wrangler d1 create taller-creativo-sqlite
```

Copia el `database_id` que imprime y pégalo en `wrangler.toml`, en el campo `database_id`. El binding ya se llama `DB` y apunta a `migrations/`.

## 2. Cargar el esquema y los datos

La forma más corta es importar todo en un solo archivo SQL (esquema + datos):

```bash
npx wrangler d1 execute DB --remote --file=db/d1_import.sql --yes
```

`DB` es el binding de `wrangler.toml` (también sirve el nombre `taller-creativo-sqlite`). `db/d1_import.sql` es la unión de `migrations/0001_schema.sql` y `migrations/0002_seed.sql`; si regeneras la base, créalo con `node build/crear-import-d1.mjs`.

Alternativa con el sistema de migraciones:

```bash
npx wrangler d1 migrations apply taller-creativo-sqlite --remote
```

Comprueba:

```bash
npx wrangler d1 execute DB --remote --command "SELECT COUNT(*) AS n FROM Producto" --yes
```

Debe responder `101`.

## 3. Crear el bucket R2 para imágenes

```bash
npx wrangler r2 bucket create taller-creativo-imagenes
```

El binding `IMAGENES` ya está declarado en `wrangler.toml`. Las imágenes subidas se sirven con la función `functions/img/uploads/[[path]].js` en la ruta `/img/uploads/...`.

## 4. Crear el proyecto de Pages

1. En Cloudflare → **Workers & Pages** → **Create** → **Pages** → **Connect to Git** y elige el repositorio `taller-creativo-sqlite`.
2. Configuración de build:
   - **Framework preset:** None
   - **Build command:** `npm install && node build/build-d1.mjs`
   - **Build output directory:** `site`
   - **Root directory:** `/` (la raíz del repo)
3. En **Settings → Environment variables** (Production y Preview) agrega:

   | Variable | Para qué sirve |
   |---|---|
   | `CLOUDFLARE_ACCOUNT_ID` | El ID de tu cuenta (aparece en la URL del panel) |
   | `D1_DATABASE_ID` | El `database_id` del paso 1 |
   | `CLOUDFLARE_API_TOKEN` | Token con permiso **Account > D1 > Edit** (para que el build lea D1) |
   | `JWT_SECRET` | Firma de las sesiones (texto largo y aleatorio) |
   | `PUBLIC_URL` | Dominio final, p. ej. `https://taller-creativo-sqlite.pages.dev` |
   | `STRIPE_SECRET_KEY` | Pagos con tarjeta |
   | `STRIPE_WEBHOOK_SECRET` | Verificación del webhook de Stripe |
   | `MERCADO_PAGO_ACCESS_TOKEN` | Pagos con Mercado Pago |
   | `RESEND_API_KEY` | Correo de facturas |
   | `EMAIL_FROM` | Remitente, p. ej. `Taller Creativo EK <onboarding@resend.dev>` |
   | `DEPLOY_HOOK_URL` | Para el botón "Publicar cambios" del panel (paso 6) |

   El token se crea en **My Profile → API Tokens → Create Token → Custom token**: permiso **Account / D1 / Edit** y recurso *tu cuenta*. No hace falta dar permisos de Pages.

4. En **Settings → Bindings** verifica que aparezcan `DB` (D1, base `taller-creativo-sqlite`) y `IMAGENES` (R2, bucket `taller-creativo-imagenes`). Si no aparecen, agrégalos a mano (son los mismos de `wrangler.toml`).

> Si el build no encuentra las variables de D1, `build-d1.mjs` **no falla**: conserva los archivos estáticos que ya vienen en `site/assets`. Cuando sí las encuentra, regenera esos archivos desde D1 en cada despliegue.

## 5. Primer despliegue

Haz push a `main` o pulsa **Retry deployment**. Al terminar, abre la URL `*.pages.dev`.

- Entra al panel: `/admin` → `admin@ek.com` / `admin123`.
- Sube las imágenes que quieras (Productos, Variantes, Banners, Blog, Categorías). Se guardan en R2.
- Configuración → activa o desactiva **modo catálogo** y **usuarios**.

## 6. Publicar cambios

El panel guarda los cambios en D1 en el momento. La tienda pública usa archivos estáticos (`site/assets/ek-*.js`), así que hay que regenerarlos:

1. En Pages → **Settings → Builds & deployments → Deploy hooks** → crea uno y copia la URL.
2. Pégala en la variable `DEPLOY_HOOK_URL`.
3. En el panel, pulsa **Publicar cambios**. Se dispara un nuevo despliegue y el build regenera los estáticos desde D1.

## 7. Webhooks de pago

En Stripe: endpoint `https://<tu-dominio>/api/webhook` (evento `checkout.session.completed`), y el secreto va en `STRIPE_WEBHOOK_SECRET`.

En Mercado Pago la URL de notificación se arma sola con `PUBLIC_URL`: `https://<tu-dominio>/api/webhook-mp`. Verifica que `PUBLIC_URL` sea el dominio público.

## 8. Notas

- **Modo catálogo**: al inicio `suspension: true` y `loginDeshabilitado: true`. Al desactivarlos desde el panel y publicar, vuelven los pagos y las cuentas.
- **Imágenes**: las 9 que apuntaban a Supabase se vaciaron; súbelas de nuevo desde el panel.
- **Usuarios**: `admin@ek.com` usa PBKDF2 (admin123). Los otros 3 conservan bcrypt; si en Cloudflare algún login de esos usuarios tarda o falla por límite de CPU, asígnales una contraseña nueva desde el panel (se guarda con PBKDF2).
- **Base local**: `db/taller.db` es la misma base que se subió a D1; sirve para probar en Node/PHP o para volver a generar el seed.
