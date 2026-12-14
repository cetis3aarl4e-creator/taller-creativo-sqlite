# Backend Node.js con SQLite

Servidor HTTP propio (sin Express) que reutiliza los mismos handlers de `functions/api/` y la base `db/taller.db`.

## Requisitos

- Node 22.5 o superior (por `node:sqlite`). Probado con Node 26.
- Opcional: `npm install` en la raíz para instalar `bcryptjs` (solo hace falta para los 3 usuarios que conservan contraseña bcrypt; el administrador usa PBKDF2).

## Configuración

Copia `backend-node/.env.example` a `backend-node/.env` y rellena:

```
PORT=3000
DB_PATH=db/taller.db
SITE_DIR=site
PUBLIC_URL=https://tu-dominio.com
JWT_SECRET=un-texto-largo-y-aleatorio
STRIPE_SECRET_KEY=
STRIPE_WEBHOOK_SECRET=
MERCADO_PAGO_ACCESS_TOKEN=
RESEND_API_KEY=
EMAIL_FROM=Taller Creativo EK <onboarding@resend.dev>
DEPLOY_HOOK_URL=
```

`DB_PATH` y `SITE_DIR` se resuelven desde la raíz del proyecto (la carpeta que contiene `site/` y `db/`).

## Arrancar

```bash
node backend-node/server.js
```

Abre `http://localhost:3000` y el panel en `http://localhost:3000/admin`.

- Las imágenes subidas se guardan en `site/img/uploads/<carpeta>/...`.
- **Publicar cambios** regenera `site/assets/ek-*.js` al instante desde SQLite.
- Prueba de humo: `node build/prueba-node.mjs`.

## En un VPS

```bash
npm install
node backend-node/server.js   # o con pm2 / systemd
```

Detrás de Nginx con HTTPS, pon `PUBLIC_URL` con tu dominio público y configura los webhooks:

- Stripe: `https://<dominio>/api/webhook`
- Mercado Pago: `https://<dominio>/api/webhook-mp` (se arma con `PUBLIC_URL`)

Asegura que `site/img/uploads` y `site/assets` tengan permiso de escritura para el usuario del proceso.
