# Despliegue en Cloudflare Pages con SQLite (D1 + R2)

Guía paso a paso para publicar la tienda **Taller Creativo EK (versión SQLite)** en Cloudflare.

- Repositorio: `https://github.com/cetis3aarl4e-creator/taller-creativo-sqlite`
- Carpeta local: `Reporte_Final\hosting_alternativo\sqlite`
- Cómo funciona: la tienda y sus archivos son estáticos; el panel habla con **D1** (base SQLite de Cloudflare) y las imágenes se guardan en **R2**. Los archivos de datos (`site/assets/ek-*.js`) se regeneran en cada build a partir de D1.

## Antes de empezar

- Cuenta de Cloudflare.
- Node 20 o superior (recomendado 22) para `npx wrangler`.
- El repositorio en GitHub (cuenta `cetis3aarl4e-creator`) conectado a tu Cloudflare.
- Si no quieres usar la terminal ni Node, ve a la sección [Alternativa sin comandos ni Node](#alternativa-sin-comandos-ni-node-solo-panel-de-cloudflare) al final.

## Paso 0. Preparar la terminal y entrar a Cloudflare

```powershell
cd "C:\Users\luisa\Music\tec\Reporte_Final\hosting_alternativo\sqlite"
npx wrangler login
```

`wrangler login` abre el navegador para autorizar tu cuenta de Cloudflare. Se hace una sola vez.

### Verificar la cuenta (si tienes varias)

```powershell
npx wrangler whoami
```

Muestra el correo conectado y la tabla de cuentas con su **Account ID**. Ese es el Account ID que usará Wrangler para `d1 create`, `d1 execute` y `r2 bucket create`.

- Compara ese ID con el que aparece en la URL del panel de cada navegador: `https://dash.cloudflare.com/<Account ID>/...`.
- Si no es la cuenta correcta: `npx wrangler logout`, luego `npx wrangler login` y elige la cuenta en el navegador. Si el login se abre en el navegador equivocado, copia la URL de autorización al navegador correcto.
- Alternativa con dos cuentas (más segura): crea un API Token en la cuenta correcta (**Account → D1 → Edit**) y, en la misma terminal, define:

  ```powershell
  $env:CLOUDFLARE_API_TOKEN = "tu_token"
  $env:CLOUDFLARE_ACCOUNT_ID = "el_account_id_correcto"
  npx wrangler whoami
  ```

- También puedes fijar la cuenta en `wrangler.toml` con `account_id = "..."` (al mismo nivel de `name`).

> La base D1, el bucket R2, el proyecto de Pages y el token del build deben estar en **la misma cuenta**. Si creas D1 en una cuenta y Pages en la otra, el binding `DB` no aparecerá.

## Paso 1. Crear la base D1

```powershell
npx wrangler d1 create taller-creativo-sqlite
```

Te devuelve un `database_id` (un UUID). Cópialo y reemplaza en `wrangler.toml`:

```toml
database_id = "REEMPLAZA_CON_TU_DATABASE_ID"
```

Si pierdes el ID: `npx wrangler d1 list`. Si Wrangler te ofrece actualizar `wrangler.toml` automáticamente, acepta.

## Paso 2. Cargar el esquema y los datos

**Atajo: todo en un solo archivo SQL** (esquema de las 19 tablas + datos de la tienda):

```powershell
npx wrangler d1 execute DB --remote --file=db/d1_import.sql --yes
```

- `DB` es el binding de `wrangler.toml` (también sirve `taller-creativo-sqlite`).
- `db/d1_import.sql` es la unión de `migrations/0001_schema.sql` y `migrations/0002_seed.sql`. Si regeneras la base, créalo con `node build/crear-import-d1.mjs`.
- Cloudflare D1 no importa un archivo `.sqlite3` directo; por eso se usa el SQL.

**Alternativa con migraciones:**

```powershell
npx wrangler d1 migrations apply taller-creativo-sqlite --remote
```

**Si el archivo grande falla, carga por partes:**

```powershell
npx wrangler d1 execute taller-creativo-sqlite --remote --file=migrations/0001_schema.sql --yes
npx wrangler d1 execute taller-creativo-sqlite --remote --file=migrations/0002_seed.sql --yes
```

**Si la base ya tiene datos (por ejemplo, un intento anterior en la consola):** usa el import idempotente:

```powershell
npx wrangler d1 execute DB --remote --file=db/d1_import_idempotente.sql --yes
```

Crea las tablas que falten (`IF NOT EXISTS`) e inserta solo lo que no exista (`INSERT OR IGNORE`), sin duplicar.

**Verificar:**

```powershell
npx wrangler d1 execute DB --remote --command "SELECT COUNT(*) AS n FROM Producto" --yes
```

Debe responder **101**.

## Paso 3. Crear el bucket R2 para las imágenes

```powershell
npx wrangler r2 bucket create taller-creativo-imagenes
```

El binding se llama `IMAGENES` en `wrangler.toml`. Las imágenes subidas se sirven en `/img/uploads/...` con la función `functions/img/uploads/[[path]].js`.

## Paso 4. Crear el proyecto en Pages

1. Entra a Cloudflare → **Workers & Pages** → **Create** → **Pages** → **Connect to Git**.
2. Autoriza GitHub y elige el repositorio **`taller-creativo-sqlite`**.
3. Configuración del build:
   - **Framework preset:** None
   - **Build command:** `npm install && node build/build-d1.mjs`
   - **Build output directory:** `site`
   - **Root directory:** `/` (la raíz del repo)
4. Guarda y deja que haga el primer despliegue.

## Paso 5. Variables de entorno

En el proyecto → **Settings → Environment variables** agrega (al menos en **Production**):

| Variable | Valor / para qué sirve |
|---|---|
| `CLOUDFLARE_ACCOUNT_ID` | El ID de tu cuenta (lo ves en la URL del panel de Cloudflare) |
| `D1_DATABASE_ID` | El `database_id` del paso 1 |
| `CLOUDFLARE_API_TOKEN` | Token con permiso **Account → D1 → Edit** (para que el build lea D1) |
| `JWT_SECRET` | Texto largo y aleatorio que firma las sesiones |
| `PUBLIC_URL` | `https://taller-creativo-sqlite.pages.dev` (o tu dominio) |
| `STRIPE_SECRET_KEY` | Si usarás pagos con tarjeta |
| `STRIPE_WEBHOOK_SECRET` | Secreto del webhook de Stripe |
| `MERCADO_PAGO_ACCESS_TOKEN` | Si usarás Mercado Pago |
| `RESEND_API_KEY` | Para enviar facturas por correo |
| `EMAIL_FROM` | `Taller Creativo EK <onboarding@resend.dev>` |
| `DEPLOY_HOOK_URL` | Para el botón “Publicar cambios” (paso 8) |

Marca como **secret** las claves sensibles.

**Cómo crear el token (`CLOUDFLARE_API_TOKEN`):** en Cloudflare, tu perfil → **API Tokens** → **Create Token** → **Custom token** → permiso **Account → D1 → Edit** → recurso tu cuenta. Cópialo. Solo lo usa el build para leer D1.

Para generar el `JWT_SECRET`:

```powershell
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

## Paso 6. Verificar los bindings

En **Settings → Bindings** deben aparecer:

- `DB` → D1 → base `taller-creativo-sqlite`
- `IMAGENES` → R2 → bucket `taller-creativo-imagenes`

Vienen declarados en `wrangler.toml`, pero si no aparecen, agrégalos a mano.

> Si el build no encuentra las variables de D1, `build-d1.mjs` no falla: conserva los archivos estáticos que ya vienen en `site/assets`. Cuando sí las encuentra, regenera esos archivos desde D1 en cada despliegue.

## Paso 7. Re-desplegar y verificar

En **Deployments** pulsa **Retry deployment** (o haz un push). En el log del build debe verse:

```text
Generando estáticos desde D1…
Listo: 101 productos, 22 categorías...
```

Luego abre `https://taller-creativo-sqlite.pages.dev`.

## Paso 8. Deploy Hook (botón “Publicar cambios”)

1. En el proyecto Pages → **Settings → Builds & deployments → Deploy hooks** → **Add deploy hook**.
2. Nombre: `publicar`; rama: `main`.
3. Copia la URL y pégala en la variable **`DEPLOY_HOOK_URL`**.
4. Vuelve a desplegar una vez para que la función lea la variable.

Así, cuando cambies algo en el panel y pulses **Publicar cambios**, se vuelve a generar el sitio desde D1.

## Paso 9. Primeros ajustes en el panel

- Abre `https://taller-creativo-sqlite.pages.dev/admin`
- Entra con **admin@ek.com / admin123**.
- **Cambia la contraseña del administrador.**
- Vuelve a subir las imágenes: las 9 que estaban en Supabase se vaciaron. Súbelas desde Productos, Variantes, Banners, Blog y Categorías.
- Si quieres habilitar cuentas y pagos en línea: **Configuración** → desactiva los interruptores de **modo catálogo** y **usuarios** → **Publicar cambios**. Al inicio vienen activados, como en la configuración original.

## Paso 10. Webhooks de pago

- **Stripe:** Developers → Webhooks → Add endpoint → `https://taller-creativo-sqlite.pages.dev/api/webhook` → evento `checkout.session.completed`. Copia el signing secret en `STRIPE_WEBHOOK_SECRET` y vuelve a desplegar.
- **Mercado Pago:** la URL de notificación se arma con `PUBLIC_URL` (`/api/webhook-mp`). Asegúrate de que `PUBLIC_URL` sea tu dominio final.

Si después pones dominio propio: agrégalo en **Custom domains**, cambia `PUBLIC_URL` y actualiza la URL del webhook de Stripe.

## Si algo falla

| Síntoma | Causa probable |
|---|---|
| El build dice “Sin CLOUDFLARE_ACCOUNT_ID…” | Faltan las variables del paso 5 en el entorno del build |
| El panel dice “Base de datos no configurada” | Falta el binding `DB` (D1) |
| No suben imágenes | Falta el bucket R2 o el binding `IMAGENES` |
| Los cambios del panel no se ven en la tienda | No pulsaste **Publicar cambios** o falta `DEPLOY_HOOK_URL` |
| `migrations apply` falla | Revisa el `database_id` en `wrangler.toml` o usa los comandos `d1 execute --file` del paso 2 |
| Al pegar las reseñas dice «FOREIGN KEY constraint failed» | Faltan productos en D1 (un bloque no se aplicó). Vuelve a pegar 01, 02 y 03 en orden; los bloques usan `INSERT OR IGNORE` y no duplican. |

## Notas

- **Modo catálogo:** al inicio `suspension: true` y `loginDeshabilitado: true`. Al desactivarlos desde el panel y publicar, vuelven los pagos y las cuentas.
- **Imágenes:** las 9 que apuntaban a Supabase se vaciaron; súbelas de nuevo desde el panel.
- **Usuarios:** `admin@ek.com` usa PBKDF2 (`admin123`). Los otros 3 conservan bcrypt; si en Cloudflare algún login de esos usuarios tarda o falla por límite de CPU, asígnales una contraseña nueva desde el panel (se guarda con PBKDF2).
- **Base local:** `db/taller.db` es la misma base que se subió a D1; sirve para probar en Node/PHP o para volver a generar el seed.
- **Repositorio público:** incluye la base con datos de los 4 usuarios y 5 pedidos (contraseñas cifradas). Si no quieres exponerlos, cambia el repositorio a privado.

## Alternativa sin comandos ni Node (solo panel de Cloudflare)

Si no quieres usar la terminal ni instalar Node en tu PC, se puede hacer todo desde el navegador. Lo único que no tiene botón de “subir archivo” es cargar los datos en D1; para eso se usa la pestaña **Console** de la base.

1. **Crear la base D1:** en Cloudflare → **Workers & Pages → D1 → Create database** → nombre `taller-creativo-sqlite`.
2. **Cargar esquema y datos:** abre la base → pestaña **Console**. En la carpeta `db/d1_console/` están los bloques `01.sql` a `06.sql`. Abre cada uno en orden, copia todo su contenido, pégalo en la consola y pulsa **Execute**.
   - Al terminar, en la misma consola ejecuta `SELECT COUNT(*) FROM Producto;` → debe dar **101**.
   - D1 no tiene botón para subir un `.db` ni un `.sql`; por eso se pega en la Console. Los bloques están validados (101 productos, 4 usuarios) y cada uno pesa ~50 KB.
   - Si algún bloque falla por tamaño, divídelo en dos: pega la primera mitad, Execute, y luego la segunda.
   - Los bloques usan `INSERT OR IGNORE`: si ya pegaste algo, puedes volver a pegar 01 a 06 en orden sin duplicar. Si al llegar a las reseñas sale «FOREIGN KEY constraint failed», faltan productos: pega 01 y 02 completos, verifica `SELECT COUNT(*) FROM Producto;` (debe dar 101) y después sigue con 03, 04, 05 y 06.
3. **Crear el bucket R2:** Cloudflare → **R2 → Create bucket** → `taller-creativo-imagenes`.
4. **Crear el proyecto Pages:** **Workers & Pages → Create → Pages → Connect to Git** → elige el repo `taller-creativo-sqlite`.
   - Build command: `npm install && node build/build-d1.mjs`
   - Build output directory: `site`
   - Root directory: `/`
5. **Variables y bindings:** en el proyecto Pages → **Settings → Environment variables**, agrega las del Paso 5 (incluidos `CLOUDFLARE_ACCOUNT_ID`, `D1_DATABASE_ID`, `CLOUDFLARE_API_TOKEN`, `JWT_SECRET`, `PUBLIC_URL` y las de pagos). En **Settings → Bindings**, verifica `DB` (D1 `taller-creativo-sqlite`) e `IMAGENES` (R2 `taller-creativo-imagenes`).
6. **Deploy Hook y webhooks:** igual que en los Pasos 8 y 10.

**¿Y Node?** No lo necesitas en tu PC para desplegar por el panel: Cloudflare ejecuta `npm install && node build/build-d1.mjs` en sus propios servidores. Node solo hace falta si usas Wrangler desde tu computadora (la guía principal) o si quieres correr el backend Node en local.

**Lo único manual** es pegar los 6 bloques en la Console de D1. La creación de la base, R2, Pages, variables, bindings, Deploy Hook y webhooks se hacen con clics en el panel.
