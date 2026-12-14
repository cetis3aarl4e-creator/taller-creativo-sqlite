-- Taller Creativo EK · esquema + datos para importar a Cloudflare D1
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
-- Datos exportados de la base original (SQLite).
INSERT OR IGNORE INTO "Usuario" ("id","nombre","email","contrasena","rol","telefono","activo","creadoEn") VALUES ('05af8aa0-7893-4073-bf64-6cccbcdf13b9','Administrador','admin@ek.com','pbkdf2$10000$c9305db825dffe1b5499be4b36a5b745$fff5f113f7c48f26baa721a76d328d8a8ee9d3038ff064d5df4a7713ccf0b27b','ADMINISTRADOR',NULL,1,'2026-11-10T16:21:05.427');
INSERT OR IGNORE INTO "Usuario" ("id","nombre","email","contrasena","rol","telefono","activo","creadoEn") VALUES ('16a134d4-c0fd-4a89-a226-fd9b5ebc6c3f','Alfredo Hernandez','alfredo123@gmail.com','$2a$10$UTy7j.WFYGtGSO8bShBJSuq/sozEh.8aL1ZCFrYJJyTYuTg3ggnx2','DISTRIBUIDOR','5656788765',1,'2026-11-12T18:58:36.851');
INSERT OR IGNORE INTO "Usuario" ("id","nombre","email","contrasena","rol","telefono","activo","creadoEn") VALUES ('4f8218d9-5c31-4cdc-9ed4-8c0e9712ada6','Memo Aponte','mem12@gmail.com','$2a$10$M9k2nbVdJnHVE.6ZjoweyOL08kl5fdaz.jGY54G67c2znH81QvO5i','CLIENTE','5612344321',1,'2026-11-10T22:11:31.04');
INSERT OR IGNORE INTO "Usuario" ("id","nombre","email","contrasena","rol","telefono","activo","creadoEn") VALUES ('8c4c5199-1d5f-4459-ad24-eb120150d775','Luis Alan','luisalan12.aa@gmail.com','$2a$10$G04ZMOikRlkcdPwnHInGXeGeGUBXd1tchOg5c7J4C0C9ywq8Enq9S','DISTRIBUIDOR','5632333323',1,'2026-11-24T21:19:46.082');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','Año Nuevo','ano-nuevo','Porta uvas personalizados, copas y todo para recibir el año con estilo.',NULL,2,1,1,'temporada','🍇',1,1,'newyear','Dic · Ene');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','Amor y Amistad','amor-amistad','Paquetes, gnomos enamorados, cajas corazón y arreglos para San Valentín.',NULL,3,1,1,'temporada','💘',1,1,'valentine','Ene · Feb');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','Día de Muertos','dia-muertos','Calaveritas, catrinas, ofrendas y papel picado en MDF.',NULL,4,1,1,'temporada','💀',0,1,'dayofthedead','Oct · Nov');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','Graduación','graduacion','Osos para firmar, pines, birretes y recuerdos para grupos escolares.',NULL,5,1,1,'temporada','🎓',1,1,'graduation','Jun · Jul');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('668207e0-b9b8-fa02-5a30-764efce4fdd8','Día de las Madres','dia-madres','Tazas, letreros y detalles personalizados para mamá.',NULL,6,1,1,'temporada','💐',0,1,'mothersday','Mayo');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('ddf42a21-19ab-1b2d-f52d-553c1a960ea5','Día del Padre','dia-padres','Regalos útiles y personalizados para papá.',NULL,7,1,1,'temporada','🎁',0,1,'fathersday','Junio');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('a0a0691f-e938-1c1f-c5f0-9ea46d76d87b','Día del Niño','dia-nino','Juguetes didácticos, alcancías y detalles para los peques.',NULL,8,1,1,'temporada','🧸',0,1,'kids,toys','Abril');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('2cdc3efe-cbb4-5aff-9f95-67e193d5c658','Halloween','halloween','Decoración de terror, calabazas y fantasmas con luz.',NULL,9,1,1,'temporada','🎃',0,1,'halloween','Octubre');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('6c364c0c-2fa8-6cf8-3316-c9ec0d866ce2','Primavera','primavera','Arreglos florales que nunca se marchitan.',NULL,10,1,1,'temporada','🌸',0,1,'spring,flowers','Mar · May');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','Decoración MDF','mdf','Corte y grabado láser en MDF: letreros, figuras, charolas y más.',NULL,11,1,1,'producto','🪵',1,1,'wood,laser',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','DTF UV y Maquila','dtf-uv','Impresión DTF UV profesional desde 38x100 cm y maquila para tu marca.',NULL,12,1,1,'producto','🖨️',1,1,'printing,uv',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','Personalizados','personalizados','Tazas, termos, botellas, fundas, etiquetas y todo lo que imagines.',NULL,13,1,1,'producto','✨',1,1,'custom,personalized',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('cd6fb560-09bf-b82d-f703-0b2eca559f12','Playeras y Textil','playeras','Playeras, sudaderas y bodies de temporada estampados con DTF UV.',NULL,14,1,1,'producto','👕',1,1,'tshirt,apparel',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','Tazas y Termos','tazas-termos','Cerámica, tazas mágicas, termos de acero y vasos personalizados.',NULL,15,1,1,'producto','☕',1,1,'mug,tumbler',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','Llaveros y Pines','llaveros-pines','El recuerdo perfecto para eventos, escuelas y empresas. Precio por pieza.',NULL,16,1,1,'producto','🔑',0,1,'keychain,pin',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('b492ac8b-1d40-7704-21ae-a707b14aef56','Lámparas LED','lamparas','Lámparas y cuadros de luz con grabado personalizado.',NULL,17,1,1,'producto','💡',1,1,'led,lamp',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','Hogar y Cocina','hogar-cocina','Charolas, relojes, organizadores y piezas útiles para tu casa.',NULL,18,1,1,'producto','🏠',0,1,'home,kitchen,decor',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','Bodas y Eventos','bodas-eventos','Cilindros con iniciales, recuerdos, números de mesa y toppers.',NULL,19,1,1,'producto','💍',1,1,'wedding,event',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('a23bb349-251c-0bf4-813f-1e6aaf7bf434','Arreglos Florales','flores','Arreglos florales eternos, hechos a mano y a tu medida.',NULL,20,1,1,'producto','🌷',0,1,'flowers,arrangement',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','Regalos y Recuerdos','regalos','Detalles listos para regalar en cualquier ocasión.',NULL,21,1,1,'producto','🎀',0,1,'gift,present',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','Decoración y Letreros','decoracion','Letreros, coronas y piezas decorativas para tu hogar o negocio.',NULL,22,1,1,'producto','🖼️',0,1,'decoration,sign',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','Navidad','navidad','Nacimientos, rampas, esferas, gnomos, coronas y letreros navideños.','',1,1,1,'temporada','🎄',1,1,'christmas','Nov · Dic');
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('94b80df0-f154-5131-0b1a-d3784cdfe2a7','Nacimientos','nacimientos','bi-house-heart',NULL,0,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('218d9cd3-ea7e-2561-24dc-8f68910c9988','Esferas','esferas','bi-circle',NULL,1,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('17e3f4e6-bef2-2697-bd20-770ad43af520','Coronas y rampas','coronas-rampas','bi-flower1',NULL,2,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('7e08da3b-fe69-b8d5-f797-af62fc2b9d7d','Letreros','letreros','bi-card-heading',NULL,3,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('54dd44b6-3665-78e4-0d3a-ea7e4eb9dcd1','Gnomos','gnomos','bi-person-arms-up',NULL,4,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('91c72131-d5b0-b2c0-9eb7-2c84f5e8d561','Santa, venados y trineo','santa-venados','bi-snow2',NULL,5,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('533bda81-43f0-2845-cedd-ff447f0bbfd9','Botas y dulceros','botas-dulceros','bi-gift',NULL,6,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('10a07a61-1383-b3db-12ea-e5ef91a15d37','Árboles y figuras','arboles-figuras','bi-tree',NULL,7,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('fd807707-2867-3aff-af3e-7097dcb56f05','Cuadros navideños','cuadros-navidenos','bi-image',NULL,8,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('ed41025a-89c9-dfcf-bc3e-1910a77dff27','Mantelería','camino-mesa','bi-border-width',NULL,9,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('b506caf1-5b38-0baf-eb5a-24e064b6c27e','Playeras navideñas','playeras-navidenas','bi-bag-heart',NULL,10,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('fa4d23bd-ad53-5d52-78e1-b717775b2640','Packs familiares','packs-familia','bi-people',NULL,11,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('ef4c09a1-00b2-e4bd-d6df-a8618a122fc5','Porta uvas','porta-uvas','bi-circle-square',NULL,12,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('68d02ced-f842-aee2-8040-63c7d815cfef','Copas y brindis','copas-brindis','bi-cup-straw',NULL,13,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('901a0135-2d5f-c221-c6a8-f63e71474881','Letreros de Año Nuevo','letreros-ano-nuevo','bi-stars',NULL,14,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('094058d3-a350-417b-36e3-34c9d9b40e1f','Paquetes de regalo','paquetes-regalo','bi-box-seam',NULL,15,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('f7a7d524-0cb8-d03b-8792-d48f87157977','Cajas y corazones','cajas-corazon','bi-heart',NULL,16,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('4d565b40-79d1-23c9-57ab-ea6f2f732140','Globos y sorpresas','globos','bi-balloon',NULL,17,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('fa3862c4-6c65-fdfb-108a-125828d96931','Para pareja','para-pareja','bi-people-fill',NULL,18,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('d7cee28b-1f26-19ad-03f6-9af3bb2f37b9','Osos para firmar','osos-firmar','bi-emoji-smile',NULL,19,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('e79df465-2cb4-2dc8-927e-dcbca1083c4d','Pines','pines','bi-pin-angle',NULL,20,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('34839835-4264-c0cf-82e6-cf5472147fa9','Birretes y coronas','birretes-coronas','bi-mortarboard',NULL,21,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('17b58f46-421f-3570-89e7-909329a6ca8f','Marcos de foto','marcos','bi-card-image',NULL,22,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('24ca06b1-4efd-445b-18f3-794d7df45f92','Maquila y transfer','maquila','bi-printer',NULL,23,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('21190117-1230-77d2-f2ef-543a0953a0fb','Etiquetas','etiquetas','bi-tags',NULL,24,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('cb07e78f-654c-181d-bfdd-abffc1845ff4','Invitaciones','invitaciones','bi-envelope-heart',NULL,25,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('199a4cfe-cd54-d33a-db0c-d29e2a06749c','Fundas de celular','fundas','bi-phone',NULL,26,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('4e28e9ac-96e9-013a-99cc-c48a738d904b','Placas y reconocimientos','placas','bi-award',NULL,27,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('e13c9d78-c38e-3579-9358-db98ee5adbeb','Tazas personalizadas','tazas','bi-cup-hot',NULL,28,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('1ac2f5f9-bf54-521e-61c0-2a2155c10b62','Termos','termos','bi-cup',NULL,29,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('c0a6717e-1d74-9c84-3bda-0cde01284957','Vasos y cerveceros','vasos','bi-cup-straw',NULL,30,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('f5fdd03c-6d78-7e68-c92c-f7084693bb63','Llaveros','llaveros','bi-key',NULL,31,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('4c5af31a-9fe1-b548-db8f-3ac77ed7bfe6','Botellas y cilindros','botellas-cilindros','bi-bottle',NULL,32,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('baf2bb75-23ed-1bdc-e49c-ff20b4701426','Lámparas LED','lamparas','bi-lightbulb',NULL,33,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('3b3b6eb8-59ea-d3b5-0573-66be826a87dc','Cuadros de luz','cuadros-luz','bi-brightness-high',NULL,34,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('227102b8-6b59-a28f-0043-c05f05b257eb','Charolas','charolas','bi-basket',NULL,35,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('57f1822e-b3c6-10b3-e006-8faf40e48e3b','Relojes','relojes','bi-clock',NULL,36,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('bbb84f79-bd02-f60f-fac5-f4df05378783','Portarretratos','portarretratos','bi-image-alt',NULL,37,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('9722cea8-06df-6236-21ad-18d48e46a7cb','Organizadores','organizadores','bi-grid-3x3-gap',NULL,38,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('da275ed6-4513-3c9e-8410-1af1774ff531','Portavasos','portavasos','bi-circle-half',NULL,39,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('c7654cf2-ac3d-6b2f-2ca3-93fb0bedef53','Separadores de libros','separadores','bi-bookmark',NULL,40,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('be9b9fa6-7ea9-c97c-6080-bd2402b264a2','Imanes','imanes','bi-magnet',NULL,41,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('5034efd6-448d-0fac-6c54-d5207a1365b8','Cajas de regalo','cajas-regalo','bi-box2-heart',NULL,42,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('828655b1-7680-dc93-3d0f-bc9988a2566b','Recuerdos de boda','recuerdos-boda','bi-gem',NULL,43,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('578fd70b-e5ec-20cf-2876-f9b56a888386','Números de mesa','numeros-mesa','bi-123',NULL,44,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('bffcff69-a2c0-ae5c-24f0-230f733ee91e','Libro de firmas','libro-firmas','bi-journal-bookmark',NULL,45,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('c7c2d275-b9ef-d9a5-872d-10b79513d702','Toppers de pastel','toppers','bi-cake2',NULL,46,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('0c9ededc-dba3-3539-f9e0-aedc634e3ec8','Arreglos florales','arreglos-florales','bi-flower2',NULL,47,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('2614105d-27ad-97fa-da53-194179df4a95','Calaveritas','calaveritas','bi-emoji-dizzy',NULL,48,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('8230de28-ca14-43f4-6458-3c7acba50b56','Catrinas','catrinas','bi-person-standing-dress',NULL,49,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('b2a874c3-7f8b-2abb-6cd7-6106899e5c0b','Ofrendas','ofrendas','bi-fire',NULL,50,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('aeda8487-ace9-d37a-8930-56330d482920','Para mamá','mama','bi-suit-heart',NULL,51,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('56f09e86-e0b7-7511-fdcb-00e314dc4d7b','Para papá','papa','bi-person-badge',NULL,52,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('48b0cbc1-ef25-73fd-8bfc-ef66de743ba4','Para niños','ninos','bi-balloon-heart',NULL,53,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('46e35d59-5919-e08f-23b1-1b491eaf77c6','Halloween','halloween','bi-moon-stars',NULL,54,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('c76a33c4-58ba-7ff3-45ae-fef5b3ca2999','Grupos y escuelas','grupos','bi-people-fill',NULL,55,1,NULL);
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('5b3b6614-382a-6669-3138-cef00ec26d39','Letrero de Bienvenida con Santa 40x35','letrero-bienvenida-santa-40x35','Letrero navideño con Santa Claus en MDF, ideal para puerta, recibidor o negocio.',NULL,'["Rojo","Blanco","Verde","Dorado"]','["30x25 cm","40x35 cm","50x45 cm"]','["MDF 3 mm corte láser","Impresión UV full color","Cuerda para colgar incluida","Acabado resistente a interiores"]','santa,christmas,sign',1,1,0,0,380,NULL,450,14,96,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('68b79d97-b3da-e770-b768-3b7caf2f8362','Nacimiento Impresión UV 22x22','nacimiento-impresion-uv','Nacimiento impreso en UV sobre MDF con detalles a todo color y base para mesa.',NULL,'["Natural","Dorado","Azul"]','["15x15 cm","22x22 cm","30x30 cm","40x40 cm"]','["Impresión UV alta definición","Base incluida","4 tamaños disponibles","Listo para regalar"]','nativity,christmas,manger',0,1,0,1,150,NULL,190,42,318,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('09c049ce-2019-2b2b-439f-89518bd22306','Rampa Navideña MDF','rampa-navidad-mdf','Rampa navideña de MDF para lucir tu nacimiento o tus figuras favoritas.',NULL,'["Natural","Rojo","Blanco"]','["Chica","Mediana","Grande","XL"]','["Corte y grabado láser","Se arma sin herramientas","Varios niveles","Pintura horneada"]','christmas,wood,stairs',0,1,0,0,260,NULL,320,18,74,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('c6a5829e-2497-993a-329a-397ce96bdcb3','Familia de Venados MDF','familia-venados-mdf','Set de 3 venados de MDF para decorar mesa, repisa o jardín interior.',NULL,'["Natural","Dorado","Blanco","Rojo"]','["15 cm","25 cm","35 cm","45 cm"]','["Set de 3 piezas","Corte láser de precisión","Pintura base incluida","Resistente a interiores"]','reindeer,christmas,deer',1,1,0,0,290,NULL,360,22,128,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('d49c99fa-c1a6-9607-1baf-a203ef386ce2','Esferas Navideñas M1 a M4','esferas-navidenas-m1-m4','Esferas navideñas personalizadas. Elige tamaño, color y diseño.',NULL,'["Rojo","Azul","Dorado","Plateado","Blanco","Verde"]','["M1","M2","M3","M4"]','["Precio por pieza","4 tamaños (M1 a M4)","Impresión UV o vinil","Listón incluido"]','christmas,bauble,ornament',1,1,0,0,35,NULL,NULL,320,1480,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('46fe854f-b50a-f722-3fe9-4f767060a6b4','Esferas Navideñas Set 12 Piezas','esferas-navidenas-set-12','Set de esferas decoradas a juego para dejar tu árbol espectacular.',NULL,'["Multicolor","Rojo","Dorado"]','["12 piezas","24 piezas","36 piezas"]','["Diseños combinados","Precio por set","Empaque de regalo","Personalizables con nombres"]','christmas,ornaments,set',0,1,0,1,360,NULL,420,40,210,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('fe487476-c499-7326-f518-8a2eec9cbdbd','Santa Claus MDF 30 cm','santa-claus-mdf','Figura de Santa Claus en MDF con acabado a todo color y base incluida.',NULL,'["Rojo","Blanco","Natural"]','["20 cm","30 cm","40 cm","50 cm"]','["Pintura a mano","MDF 3 mm","Base incluida","4 tamaños"]','santa,claus,christmas',0,1,0,0,220,NULL,NULL,26,88,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('9c6441f3-8b73-5fa1-54bf-6952d66a28a5','Gnomos Navideños 10 cm','gnomos-navidenos-10cm','Gnomos de MDF para decorar rincones, mesas y detalles de regalo.',NULL,'["Rojo","Gris","Blanco","Rosa"]','["10 cm","15 cm","20 cm"]','["Precio por pieza","Ideal para souvenirs","Tres tamaños","Combinables en set"]','gnome,christmas,nordic',1,1,0,0,45,NULL,NULL,180,620,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('b6abf705-cd2b-e3fc-fb6d-4f130ed802d0','Arreglo Floral Navideño 25x20','arreglo-floral-navideno','Arreglo floral navideño con base decorada y toques dorados.',NULL,'["Rojo","Verde","Dorado"]','["25x20 cm","30x25 cm","35x30 cm"]','["Flor artificial premium","Base decorada","Hecho a mano","Ideal para negocio"]','christmas,flowers,arrangement',0,1,0,0,160,NULL,NULL,20,64,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('17fbec42-a1d2-d452-dc2c-abd45c1cdaa8','Corona Navideña MDF','corona-navidad-mdf','Corona navideña rígida de MDF para puerta o pared, se reutiliza cada año.',NULL,'["Verde","Rojo","Dorado"]','["25 cm","30 cm","40 cm"]','["No se maltrata","Reutilizable por años","Moño incluido","Personalizable"]','christmas,wreath,door',0,1,0,1,250,NULL,300,24,140,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('2880686a-5cec-5542-016c-8663ce29b49f','Trineo Decorativo MDF','trineo-decorativo-mdf','Trineo de MDF armado en 3D para colocar dulces, regalos o figuras.',NULL,'["Natural","Rojo","Blanco"]','["Chico","Mediano","Grande"]','["Armado 3D","Espacio para dulces","Corte y grabado láser","Pintura sellada"]','sled,christmas,wood',0,1,0,0,280,NULL,NULL,16,52,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('7796ecb1-b7e0-93d6-2e3a-46b5f0dc2721','Camino de Mesa Navideño DTF UV','camino-mesa-navideno-dtf','Camino de mesa con estampado DTF UV que resiste el lavado sin despintarse.',NULL,'["Rojo","Verde","Blanco"]','["1.20 m","1.80 m","2.40 m"]','["DTF UV de alta duración","No se despinta","Lavable en máquina","Diseño exclusivo"]','table,runner,christmas',0,1,0,0,190,NULL,NULL,30,58,4.6,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('e614a2e4-692b-e428-6a78-e6aab442df43','Set 4 Cuadros Navideños UV','set-4-cuadros-navidenos-uv','Cuatro cuadros navideños impresos en UV para vestir cualquier pared.',NULL,'["Natural","Rojo","Verde"]','["20x20 cm","25x25 cm","30x30 cm"]','["Set de 4 piezas","Impresión UV","Cinta doble cara incluida","Diseños a juego"]','christmas,wall,art',0,1,0,1,340,NULL,420,18,46,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('ffded28d-2ce7-a7d1-7dc2-1eebfadd1153','Bota Navideña DTF UV Personalizada','bota-navidad-dtf-personalizada','Bota navideña personalizada con nombre y estampado DTF UV.',NULL,'["Rojo","Verde","Blanco"]','["Chica","Mediana","Grande"]','["Nombre incluido","DTF UV duradero","Tela resistente","Lista para colgar"]','christmas,stocking,personalized',1,1,0,0,130,NULL,NULL,60,180,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('d95a196b-4a4f-1514-dab0-4dd451823ffb','Botita Navideña para Dulces','botita-navidad-dulces','Botita de MDF para dulces, ideal para recuerditos escolares y posadas.',NULL,'["Rojo","Verde","Blanco"]','["Chica","Mediana","Grande"]','["Se arma fácil","Ideal mayoreo","Personalizable con nombre","Precio por pieza"]','christmas,stocking,candy',0,1,0,0,60,NULL,NULL,120,340,4.6,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('5162bcd7-60e6-3b14-aa18-30095576c3c7','Guirnalda de Estrellas MDF','guirnalda-estrellas-mdf','Guirnalda de estrellas de MDF para decorar pared, ventana o escaleras.',NULL,'["Natural","Dorado","Blanco"]','["1.5 m","2 m","3 m"]','["Ligera","Reutilizable","Cordón incluido","Pintura mate"]','garland,stars,christmas',0,1,0,0,170,NULL,NULL,44,96,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('16516242-1080-7d41-1337-6408750c619d','Vela LED Navideña Decorada','vela-led-navidad-decorada','Vela LED con luz cálida: decoración segura, sin flama ni riesgo.',NULL,'["Blanco","Dorado","Rojo"]','["15 cm","20 cm","25 cm"]','["Luz LED cálida","Funciona con pila","Segura con niños","Base decorada"]','led,candle,christmas',0,1,0,0,120,NULL,NULL,70,150,4.6,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('8cb4b793-87b5-9a5e-64a4-c5aba438999e','Topper para Pastel Navideño','topper-pastel-navideno','Topper navideño para pastel: el detalle final de tu mesa.',NULL,'["Rojo","Dorado","Verde"]','["12 cm","15 cm","20 cm"]','["Palillo incluido","Impresión UV doble cara","Reutilizable","Varios diseños"]','cake,topper,christmas',0,1,0,0,110,NULL,NULL,85,190,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('66c75943-477c-fde5-a3a7-428cd5facba0','Playera Navideña Grinch Merry Christmas','playera-grinch-merry-christmas','Playera de temporada Grinch Merry Christmas con estampado DTF UV.',NULL,'["Negro","Blanco","Rojo","Verde","Azul marino"]','["CH","M","G","XG","2XG"]','["DTF UV que no se despinta","Algodón peinado","5 tallas","Diseño de temporada"]','christmas,tshirt,grinch',1,1,0,0,320,NULL,380,48,210,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('7dc867f8-972e-3c59-3cc6-53356f864bdf','Playera Copo de Nieve','playera-copo-de-nieve','Playera navideña con diseño de copo de nieve: elegante y discreta.',NULL,'["Blanco","Azul","Negro","Gris"]','["CH","M","G","XG","2XG"]','["Estampado DTF UV","Tela suave","Corte unisex","Lavable en máquina"]','snowflake,tshirt,winter',0,1,0,0,320,NULL,380,40,168,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('fe23cda9-4af5-4de7-de60-22db01ebe1b3','Playera Merry Grinch más','playera-merry-grinch-mas','Playera Merry Grinch más, la favorita de la temporada navideña.',NULL,'["Verde","Negro","Blanco","Rojo"]','["CH","M","G","XG","2XG"]','["Diseño exclusivo","DTF UV premium","Corte unisex","Tallas CH a 2XG"]','grinch,christmas,tshirt',0,1,0,0,320,NULL,NULL,36,152,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
