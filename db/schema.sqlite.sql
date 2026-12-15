-- Propiedad de Taller Creativo EK · diciembre de 2026
-- Desarrollado por Luis Alan Álvarez Ramírez
-- ============================================================================
--  TALLER CREATIVO EK · ESQUEMA SQLite (sin Supabase, sin RLS)
-- ----------------------------------------------------------------------------
--  Mismo modelo que schema.sql (PostgreSQL) pero adaptado a SQLite:
--    · UUID  -> TEXT
--    · JSONB / TEXT[] -> TEXT con JSON (se serializa en el backend)
--    · boolean -> INTEGER (0/1)
--    · timestamps -> TEXT ISO
--    · sin RLS, sin pgcrypto, sin funciones SQL (la lógica vive en el backend)
-- ============================================================================

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS "Usuario" (
  "id" TEXT PRIMARY KEY,
  "nombre" TEXT NOT NULL,
  "email" TEXT NOT NULL,
  "contrasena" TEXT NOT NULL DEFAULT '',
  "rol" TEXT NOT NULL DEFAULT 'CLIENTE',
  "telefono" TEXT,
  "activo" INTEGER NOT NULL DEFAULT 1,
  "creadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX IF NOT EXISTS "Usuario_email_key" ON "Usuario"("email");

CREATE TABLE IF NOT EXISTS "Categoria" (
  "id" TEXT PRIMARY KEY,
  "nombre" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "descripcion" TEXT,
  "imagen" TEXT,
  "orden" INTEGER NOT NULL DEFAULT 0,
  "activo" INTEGER NOT NULL DEFAULT 1,
  "esPrincipal" INTEGER NOT NULL DEFAULT 1,
  "grupo" TEXT NOT NULL DEFAULT 'producto',
  "emoji" TEXT NOT NULL DEFAULT '🎁',
  "enNav" INTEGER NOT NULL DEFAULT 1,
  "enSidebar" INTEGER NOT NULL DEFAULT 1,
  "keywords" TEXT,
  "epoca" TEXT
);
CREATE UNIQUE INDEX IF NOT EXISTS "Categoria_nombre_key" ON "Categoria"("nombre");
CREATE UNIQUE INDEX IF NOT EXISTS "Categoria_slug_key" ON "Categoria"("slug");

CREATE TABLE IF NOT EXISTS "Subcategoria" (
  "id" TEXT PRIMARY KEY,
  "nombre" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "icono" TEXT,
  "iconoImagen" TEXT,
  "orden" INTEGER NOT NULL DEFAULT 0,
  "activo" INTEGER NOT NULL DEFAULT 1,
  "padreId" TEXT,
  FOREIGN KEY ("padreId") REFERENCES "Subcategoria"("id") ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE UNIQUE INDEX IF NOT EXISTS "Subcategoria_slug_key" ON "Subcategoria"("slug");

CREATE TABLE IF NOT EXISTS "Producto" (
  "id" TEXT PRIMARY KEY,
  "nombre" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "descripcion" TEXT NOT NULL DEFAULT '',
  "numeroArticulo" TEXT,
  "colores" TEXT NOT NULL DEFAULT '[]',
  "tallas" TEXT NOT NULL DEFAULT '[]',
  "caracteristicas" TEXT NOT NULL DEFAULT '[]',
  "keywords" TEXT,
  "destacado" INTEGER NOT NULL DEFAULT 0,
  "activo" INTEGER NOT NULL DEFAULT 1,
  "nuevo" INTEGER NOT NULL DEFAULT 0,
  "liquidacion" INTEGER NOT NULL DEFAULT 0,
  "precioMinorista" REAL NOT NULL DEFAULT 0,
  "precioDistribuidor" REAL,
  "precioAnterior" REAL,
  "stock" INTEGER NOT NULL DEFAULT 0,
  "vendidos" INTEGER NOT NULL DEFAULT 0,
  "calificacion" REAL NOT NULL DEFAULT 0,
  "imagen" TEXT,
  "imagenes" TEXT NOT NULL DEFAULT '[]',
  "imagenes_mini" TEXT,
  "imagen_personalizacion" TEXT,
  "imagenes_personalizacion" TEXT NOT NULL DEFAULT '[]',
  "print_area" TEXT,
  "print_areas" TEXT NOT NULL DEFAULT '[]',
  "personalizacion_campos" TEXT,
  "personalizable" INTEGER NOT NULL DEFAULT 0,
  "creadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX IF NOT EXISTS "Producto_slug_key" ON "Producto"("slug");

CREATE TABLE IF NOT EXISTS "Variante" (
  "id" TEXT PRIMARY KEY,
  "productoId" TEXT NOT NULL,
  "talla" TEXT,
  "color" TEXT,
  "stock" INTEGER NOT NULL DEFAULT 0,
  "extra" REAL NOT NULL DEFAULT 0,
  "precio" REAL,
  "precioDistribuidor" REAL,
  "imagen" TEXT,
  "imagen_personalizacion" TEXT,
  "print_area" TEXT,
  "areas_campos" TEXT,
  FOREIGN KEY ("productoId") REFERENCES "Producto"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE INDEX IF NOT EXISTS "Variante_productoId_idx" ON "Variante"("productoId");

CREATE TABLE IF NOT EXISTS "Resena" (
  "id" TEXT PRIMARY KEY,
  "productoId" TEXT NOT NULL,
  "usuarioId" TEXT,
  "autor" TEXT NOT NULL,
  "ciudad" TEXT,
  "estrellas" INTEGER NOT NULL DEFAULT 5,
  "comentario" TEXT NOT NULL DEFAULT '',
  "fecha" TEXT,
  "aprobada" INTEGER NOT NULL DEFAULT 0,
  "creadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY ("productoId") REFERENCES "Producto"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY ("usuarioId") REFERENCES "Usuario"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS "Pedido" (
  "id" TEXT PRIMARY KEY,
  "usuarioId" TEXT,
  "cliente" TEXT,
  "telefono" TEXT,
  "codigo" TEXT,
  "estado" TEXT NOT NULL DEFAULT 'PENDIENTE',
  "subtotal" REAL NOT NULL DEFAULT 0,
  "impuesto" REAL NOT NULL DEFAULT 0,
  "envio" REAL NOT NULL DEFAULT 0,
  "total" REAL NOT NULL DEFAULT 0,
  "direccionEnvio" TEXT,
  "metodoPago" TEXT,
  "creadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX IF NOT EXISTS "Pedido_codigo_key" ON "Pedido"("codigo");

CREATE TABLE IF NOT EXISTS "DetallePedido" (
  "id" TEXT PRIMARY KEY,
  "pedidoId" TEXT NOT NULL,
  "productoId" TEXT,
  "nombreProducto" TEXT,
  "cantidad" INTEGER NOT NULL DEFAULT 1,
  "precioUnitario" REAL NOT NULL DEFAULT 0,
  "tipoPrecio" TEXT,
  "talla" TEXT,
  "personalizacion" TEXT,
  FOREIGN KEY ("pedidoId") REFERENCES "Pedido"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS "Factura" (
  "id" TEXT PRIMARY KEY,
  "numero" TEXT NOT NULL,
  "pedidoId" TEXT NOT NULL,
  "pdfUrl" TEXT,
  "creadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY ("pedidoId") REFERENCES "Pedido"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE UNIQUE INDEX IF NOT EXISTS "Factura_numero_key" ON "Factura"("numero");
CREATE UNIQUE INDEX IF NOT EXISTS "Factura_pedidoId_key" ON "Factura"("pedidoId");

CREATE TABLE IF NOT EXISTS "Cotizacion" (
  "id" TEXT PRIMARY KEY,
  "nombre" TEXT NOT NULL,
  "telefono" TEXT,
  "email" TEXT,
  "producto" TEXT,
  "descripcion" TEXT NOT NULL DEFAULT '',
  "cantidad" TEXT,
  "materiales" TEXT,
  "medidas" TEXT,
  "fecha" TEXT,
  "imagen" TEXT,
  "estado" TEXT NOT NULL DEFAULT 'PENDIENTE',
  "creadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS "Articulo" (
  "id" TEXT PRIMARY KEY,
  "titulo" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "resumen" TEXT,
  "contenido" TEXT NOT NULL DEFAULT '',
  "bloques" TEXT,
  "imagen" TEXT,
  "publicado" INTEGER NOT NULL DEFAULT 0,
  "autor" TEXT,
  "categoria" TEXT,
  "keywords" TEXT,
  "minutos" INTEGER,
  "fecha" TEXT,
  "creadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "actualizadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX IF NOT EXISTS "Articulo_slug_key" ON "Articulo"("slug");

CREATE TABLE IF NOT EXISTS "Banner" (
  "id" TEXT PRIMARY KEY,
  "titulo" TEXT NOT NULL,
  "subtitulo" TEXT,
  "imagen" TEXT,
  "enlace" TEXT,
  "boton" TEXT,
  "keywords" TEXT,
  "etiqueta" TEXT,
  "chip" TEXT,
  "chipMostrar" INTEGER NOT NULL DEFAULT 1,
  "off" TEXT,
  "offMostrar" INTEGER NOT NULL DEFAULT 1,
  "trust" TEXT,
  "trustMostrar" INTEGER NOT NULL DEFAULT 1,
  "fuente" TEXT,
  "tema" TEXT NOT NULL DEFAULT 'rojo',
  "orden" INTEGER NOT NULL DEFAULT 0,
  "activo" INTEGER NOT NULL DEFAULT 1,
  "creadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS "Cupon" (
  "id" TEXT PRIMARY KEY,
  "codigo" TEXT NOT NULL,
  "tipo" TEXT NOT NULL DEFAULT 'pct',
  "valor" REAL NOT NULL DEFAULT 0,
  "minimo" REAL NOT NULL DEFAULT 0,
  "texto" TEXT,
  "activo" INTEGER NOT NULL DEFAULT 1,
  "usos" INTEGER NOT NULL DEFAULT 0,
  "creadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX IF NOT EXISTS "Cupon_codigo_key" ON "Cupon"("codigo");

CREATE TABLE IF NOT EXISTS "Pagina" (
  "id" TEXT PRIMARY KEY,
  "slug" TEXT NOT NULL,
  "nombre" TEXT NOT NULL,
  "bloques" TEXT NOT NULL DEFAULT '[]',
  "actualizadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX IF NOT EXISTS "Pagina_slug_key" ON "Pagina"("slug");

CREATE TABLE IF NOT EXISTS "Configuracion" (
  "id" TEXT PRIMARY KEY,
  "clave" TEXT NOT NULL,
  "valor" TEXT NOT NULL
);
CREATE UNIQUE INDEX IF NOT EXISTS "Configuracion_clave_key" ON "Configuracion"("clave");

CREATE TABLE IF NOT EXISTS "Auditoria" (
  "id" TEXT PRIMARY KEY,
  "adminId" TEXT,
  "accion" TEXT NOT NULL,
  "detalle" TEXT,
  "creadoEn" TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY ("adminId") REFERENCES "Usuario"("id") ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS "_CategoriaToProducto" (
  "A" TEXT NOT NULL,
  "B" TEXT NOT NULL,
  PRIMARY KEY ("A","B"),
  FOREIGN KEY ("A") REFERENCES "Categoria"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY ("B") REFERENCES "Producto"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE INDEX IF NOT EXISTS "_CategoriaToProducto_B_index" ON "_CategoriaToProducto"("B");

CREATE TABLE IF NOT EXISTS "_ProductoToSubcategoria" (
  "A" TEXT NOT NULL,
  "B" TEXT NOT NULL,
  PRIMARY KEY ("A","B"),
  FOREIGN KEY ("A") REFERENCES "Producto"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY ("B") REFERENCES "Subcategoria"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE INDEX IF NOT EXISTS "_ProductoToSubcategoria_B_index" ON "_ProductoToSubcategoria"("B");

CREATE TABLE IF NOT EXISTS "_CategoriaToSubcategoria" (
  "A" TEXT NOT NULL,
  "B" TEXT NOT NULL,
  PRIMARY KEY ("A","B"),
  FOREIGN KEY ("A") REFERENCES "Categoria"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY ("B") REFERENCES "Subcategoria"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE INDEX IF NOT EXISTS "_CategoriaToSubcategoria_B_index" ON "_CategoriaToSubcategoria"("B");
