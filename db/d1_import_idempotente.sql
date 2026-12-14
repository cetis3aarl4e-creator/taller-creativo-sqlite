-- Import idempotente (esquema + datos) para completar una base D1\n-- Taller Creativo EK Â· esquema + datos para importar a Cloudflare D1
-- ============================================================================
--  TALLER CREATIVO EK Â· ESQUEMA SQLite (sin Supabase, sin RLS)
-- ----------------------------------------------------------------------------
--  Mismo modelo que schema.sql (PostgreSQL) pero adaptado a SQLite:
--    Â· UUID  -> TEXT
--    Â· JSONB / TEXT[] -> TEXT con JSON (se serializa en el backend)
--    Â· boolean -> INTEGER (0/1)
--    Â· timestamps -> TEXT ISO
--    Â· sin RLS, sin pgcrypto, sin funciones SQL (la lÃ³gica vive en el backend)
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
  "emoji" TEXT NOT NULL DEFAULT 'ðŸŽ',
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
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','AÃ±o Nuevo','ano-nuevo','Porta uvas personalizados, copas y todo para recibir el aÃ±o con estilo.',NULL,2,1,1,'temporada','ðŸ‡',1,1,'newyear','Dic Â· Ene');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','Amor y Amistad','amor-amistad','Paquetes, gnomos enamorados, cajas corazÃ³n y arreglos para San ValentÃ­n.',NULL,3,1,1,'temporada','ðŸ’˜',1,1,'valentine','Ene Â· Feb');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','DÃ­a de Muertos','dia-muertos','Calaveritas, catrinas, ofrendas y papel picado en MDF.',NULL,4,1,1,'temporada','ðŸ’€',0,1,'dayofthedead','Oct Â· Nov');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','GraduaciÃ³n','graduacion','Osos para firmar, pines, birretes y recuerdos para grupos escolares.',NULL,5,1,1,'temporada','ðŸŽ“',1,1,'graduation','Jun Â· Jul');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('668207e0-b9b8-fa02-5a30-764efce4fdd8','DÃ­a de las Madres','dia-madres','Tazas, letreros y detalles personalizados para mamÃ¡.',NULL,6,1,1,'temporada','ðŸ’',0,1,'mothersday','Mayo');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('ddf42a21-19ab-1b2d-f52d-553c1a960ea5','DÃ­a del Padre','dia-padres','Regalos Ãºtiles y personalizados para papÃ¡.',NULL,7,1,1,'temporada','ðŸŽ',0,1,'fathersday','Junio');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('a0a0691f-e938-1c1f-c5f0-9ea46d76d87b','DÃ­a del NiÃ±o','dia-nino','Juguetes didÃ¡cticos, alcancÃ­as y detalles para los peques.',NULL,8,1,1,'temporada','ðŸ§¸',0,1,'kids,toys','Abril');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('2cdc3efe-cbb4-5aff-9f95-67e193d5c658','Halloween','halloween','DecoraciÃ³n de terror, calabazas y fantasmas con luz.',NULL,9,1,1,'temporada','ðŸŽƒ',0,1,'halloween','Octubre');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('6c364c0c-2fa8-6cf8-3316-c9ec0d866ce2','Primavera','primavera','Arreglos florales que nunca se marchitan.',NULL,10,1,1,'temporada','ðŸŒ¸',0,1,'spring,flowers','Mar Â· May');
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','DecoraciÃ³n MDF','mdf','Corte y grabado lÃ¡ser en MDF: letreros, figuras, charolas y mÃ¡s.',NULL,11,1,1,'producto','ðŸªµ',1,1,'wood,laser',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','DTF UV y Maquila','dtf-uv','ImpresiÃ³n DTF UV profesional desde 38x100 cm y maquila para tu marca.',NULL,12,1,1,'producto','ðŸ–¨ï¸',1,1,'printing,uv',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','Personalizados','personalizados','Tazas, termos, botellas, fundas, etiquetas y todo lo que imagines.',NULL,13,1,1,'producto','âœ¨',1,1,'custom,personalized',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('cd6fb560-09bf-b82d-f703-0b2eca559f12','Playeras y Textil','playeras','Playeras, sudaderas y bodies de temporada estampados con DTF UV.',NULL,14,1,1,'producto','ðŸ‘•',1,1,'tshirt,apparel',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','Tazas y Termos','tazas-termos','CerÃ¡mica, tazas mÃ¡gicas, termos de acero y vasos personalizados.',NULL,15,1,1,'producto','â˜•',1,1,'mug,tumbler',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','Llaveros y Pines','llaveros-pines','El recuerdo perfecto para eventos, escuelas y empresas. Precio por pieza.',NULL,16,1,1,'producto','ðŸ”‘',0,1,'keychain,pin',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('b492ac8b-1d40-7704-21ae-a707b14aef56','LÃ¡mparas LED','lamparas','LÃ¡mparas y cuadros de luz con grabado personalizado.',NULL,17,1,1,'producto','ðŸ’¡',1,1,'led,lamp',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','Hogar y Cocina','hogar-cocina','Charolas, relojes, organizadores y piezas Ãºtiles para tu casa.',NULL,18,1,1,'producto','ðŸ ',0,1,'home,kitchen,decor',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','Bodas y Eventos','bodas-eventos','Cilindros con iniciales, recuerdos, nÃºmeros de mesa y toppers.',NULL,19,1,1,'producto','ðŸ’',1,1,'wedding,event',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('a23bb349-251c-0bf4-813f-1e6aaf7bf434','Arreglos Florales','flores','Arreglos florales eternos, hechos a mano y a tu medida.',NULL,20,1,1,'producto','ðŸŒ·',0,1,'flowers,arrangement',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','Regalos y Recuerdos','regalos','Detalles listos para regalar en cualquier ocasiÃ³n.',NULL,21,1,1,'producto','ðŸŽ€',0,1,'gift,present',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','DecoraciÃ³n y Letreros','decoracion','Letreros, coronas y piezas decorativas para tu hogar o negocio.',NULL,22,1,1,'producto','ðŸ–¼ï¸',0,1,'decoration,sign',NULL);
INSERT OR IGNORE INTO "Categoria" ("id","nombre","slug","descripcion","imagen","orden","activo","esPrincipal","grupo","emoji","enNav","enSidebar","keywords","epoca") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','Navidad','navidad','Nacimientos, rampas, esferas, gnomos, coronas y letreros navideÃ±os.','',1,1,1,'temporada','ðŸŽ„',1,1,'christmas','Nov Â· Dic');
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('94b80df0-f154-5131-0b1a-d3784cdfe2a7','Nacimientos','nacimientos','bi-house-heart',NULL,0,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('218d9cd3-ea7e-2561-24dc-8f68910c9988','Esferas','esferas','bi-circle',NULL,1,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('17e3f4e6-bef2-2697-bd20-770ad43af520','Coronas y rampas','coronas-rampas','bi-flower1',NULL,2,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('7e08da3b-fe69-b8d5-f797-af62fc2b9d7d','Letreros','letreros','bi-card-heading',NULL,3,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('54dd44b6-3665-78e4-0d3a-ea7e4eb9dcd1','Gnomos','gnomos','bi-person-arms-up',NULL,4,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('91c72131-d5b0-b2c0-9eb7-2c84f5e8d561','Santa, venados y trineo','santa-venados','bi-snow2',NULL,5,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('533bda81-43f0-2845-cedd-ff447f0bbfd9','Botas y dulceros','botas-dulceros','bi-gift',NULL,6,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('10a07a61-1383-b3db-12ea-e5ef91a15d37','Ãrboles y figuras','arboles-figuras','bi-tree',NULL,7,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('fd807707-2867-3aff-af3e-7097dcb56f05','Cuadros navideÃ±os','cuadros-navidenos','bi-image',NULL,8,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('ed41025a-89c9-dfcf-bc3e-1910a77dff27','MantelerÃ­a','camino-mesa','bi-border-width',NULL,9,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('b506caf1-5b38-0baf-eb5a-24e064b6c27e','Playeras navideÃ±as','playeras-navidenas','bi-bag-heart',NULL,10,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('fa4d23bd-ad53-5d52-78e1-b717775b2640','Packs familiares','packs-familia','bi-people',NULL,11,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('ef4c09a1-00b2-e4bd-d6df-a8618a122fc5','Porta uvas','porta-uvas','bi-circle-square',NULL,12,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('68d02ced-f842-aee2-8040-63c7d815cfef','Copas y brindis','copas-brindis','bi-cup-straw',NULL,13,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('901a0135-2d5f-c221-c6a8-f63e71474881','Letreros de AÃ±o Nuevo','letreros-ano-nuevo','bi-stars',NULL,14,1,NULL);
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
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('baf2bb75-23ed-1bdc-e49c-ff20b4701426','LÃ¡mparas LED','lamparas','bi-lightbulb',NULL,33,1,NULL);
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
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('578fd70b-e5ec-20cf-2876-f9b56a888386','NÃºmeros de mesa','numeros-mesa','bi-123',NULL,44,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('bffcff69-a2c0-ae5c-24f0-230f733ee91e','Libro de firmas','libro-firmas','bi-journal-bookmark',NULL,45,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('c7c2d275-b9ef-d9a5-872d-10b79513d702','Toppers de pastel','toppers','bi-cake2',NULL,46,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('0c9ededc-dba3-3539-f9e0-aedc634e3ec8','Arreglos florales','arreglos-florales','bi-flower2',NULL,47,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('2614105d-27ad-97fa-da53-194179df4a95','Calaveritas','calaveritas','bi-emoji-dizzy',NULL,48,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('8230de28-ca14-43f4-6458-3c7acba50b56','Catrinas','catrinas','bi-person-standing-dress',NULL,49,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('b2a874c3-7f8b-2abb-6cd7-6106899e5c0b','Ofrendas','ofrendas','bi-fire',NULL,50,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('aeda8487-ace9-d37a-8930-56330d482920','Para mamÃ¡','mama','bi-suit-heart',NULL,51,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('56f09e86-e0b7-7511-fdcb-00e314dc4d7b','Para papÃ¡','papa','bi-person-badge',NULL,52,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('48b0cbc1-ef25-73fd-8bfc-ef66de743ba4','Para niÃ±os','ninos','bi-balloon-heart',NULL,53,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('46e35d59-5919-e08f-23b1-1b491eaf77c6','Halloween','halloween','bi-moon-stars',NULL,54,1,NULL);
INSERT OR IGNORE INTO "Subcategoria" ("id","nombre","slug","icono","iconoImagen","orden","activo","padreId") VALUES ('c76a33c4-58ba-7ff3-45ae-fef5b3ca2999','Grupos y escuelas','grupos','bi-people-fill',NULL,55,1,NULL);
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('5b3b6614-382a-6669-3138-cef00ec26d39','Letrero de Bienvenida con Santa 40x35','letrero-bienvenida-santa-40x35','Letrero navideÃ±o con Santa Claus en MDF, ideal para puerta, recibidor o negocio.',NULL,'["Rojo","Blanco","Verde","Dorado"]','["30x25 cm","40x35 cm","50x45 cm"]','["MDF 3 mm corte lÃ¡ser","ImpresiÃ³n UV full color","Cuerda para colgar incluida","Acabado resistente a interiores"]','santa,christmas,sign',1,1,0,0,380,NULL,450,14,96,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('68b79d97-b3da-e770-b768-3b7caf2f8362','Nacimiento ImpresiÃ³n UV 22x22','nacimiento-impresion-uv','Nacimiento impreso en UV sobre MDF con detalles a todo color y base para mesa.',NULL,'["Natural","Dorado","Azul"]','["15x15 cm","22x22 cm","30x30 cm","40x40 cm"]','["ImpresiÃ³n UV alta definiciÃ³n","Base incluida","4 tamaÃ±os disponibles","Listo para regalar"]','nativity,christmas,manger',0,1,0,1,150,NULL,190,42,318,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('09c049ce-2019-2b2b-439f-89518bd22306','Rampa NavideÃ±a MDF','rampa-navidad-mdf','Rampa navideÃ±a de MDF para lucir tu nacimiento o tus figuras favoritas.',NULL,'["Natural","Rojo","Blanco"]','["Chica","Mediana","Grande","XL"]','["Corte y grabado lÃ¡ser","Se arma sin herramientas","Varios niveles","Pintura horneada"]','christmas,wood,stairs',0,1,0,0,260,NULL,320,18,74,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('c6a5829e-2497-993a-329a-397ce96bdcb3','Familia de Venados MDF','familia-venados-mdf','Set de 3 venados de MDF para decorar mesa, repisa o jardÃ­n interior.',NULL,'["Natural","Dorado","Blanco","Rojo"]','["15 cm","25 cm","35 cm","45 cm"]','["Set de 3 piezas","Corte lÃ¡ser de precisiÃ³n","Pintura base incluida","Resistente a interiores"]','reindeer,christmas,deer',1,1,0,0,290,NULL,360,22,128,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('d49c99fa-c1a6-9607-1baf-a203ef386ce2','Esferas NavideÃ±as M1 a M4','esferas-navidenas-m1-m4','Esferas navideÃ±as personalizadas. Elige tamaÃ±o, color y diseÃ±o.',NULL,'["Rojo","Azul","Dorado","Plateado","Blanco","Verde"]','["M1","M2","M3","M4"]','["Precio por pieza","4 tamaÃ±os (M1 a M4)","ImpresiÃ³n UV o vinil","ListÃ³n incluido"]','christmas,bauble,ornament',1,1,0,0,35,NULL,NULL,320,1480,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('46fe854f-b50a-f722-3fe9-4f767060a6b4','Esferas NavideÃ±as Set 12 Piezas','esferas-navidenas-set-12','Set de esferas decoradas a juego para dejar tu Ã¡rbol espectacular.',NULL,'["Multicolor","Rojo","Dorado"]','["12 piezas","24 piezas","36 piezas"]','["DiseÃ±os combinados","Precio por set","Empaque de regalo","Personalizables con nombres"]','christmas,ornaments,set',0,1,0,1,360,NULL,420,40,210,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('fe487476-c499-7326-f518-8a2eec9cbdbd','Santa Claus MDF 30 cm','santa-claus-mdf','Figura de Santa Claus en MDF con acabado a todo color y base incluida.',NULL,'["Rojo","Blanco","Natural"]','["20 cm","30 cm","40 cm","50 cm"]','["Pintura a mano","MDF 3 mm","Base incluida","4 tamaÃ±os"]','santa,claus,christmas',0,1,0,0,220,NULL,NULL,26,88,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('9c6441f3-8b73-5fa1-54bf-6952d66a28a5','Gnomos NavideÃ±os 10 cm','gnomos-navidenos-10cm','Gnomos de MDF para decorar rincones, mesas y detalles de regalo.',NULL,'["Rojo","Gris","Blanco","Rosa"]','["10 cm","15 cm","20 cm"]','["Precio por pieza","Ideal para souvenirs","Tres tamaÃ±os","Combinables en set"]','gnome,christmas,nordic',1,1,0,0,45,NULL,NULL,180,620,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('b6abf705-cd2b-e3fc-fb6d-4f130ed802d0','Arreglo Floral NavideÃ±o 25x20','arreglo-floral-navideno','Arreglo floral navideÃ±o con base decorada y toques dorados.',NULL,'["Rojo","Verde","Dorado"]','["25x20 cm","30x25 cm","35x30 cm"]','["Flor artificial premium","Base decorada","Hecho a mano","Ideal para negocio"]','christmas,flowers,arrangement',0,1,0,0,160,NULL,NULL,20,64,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('17fbec42-a1d2-d452-dc2c-abd45c1cdaa8','Corona NavideÃ±a MDF','corona-navidad-mdf','Corona navideÃ±a rÃ­gida de MDF para puerta o pared, se reutiliza cada aÃ±o.',NULL,'["Verde","Rojo","Dorado"]','["25 cm","30 cm","40 cm"]','["No se maltrata","Reutilizable por aÃ±os","MoÃ±o incluido","Personalizable"]','christmas,wreath,door',0,1,0,1,250,NULL,300,24,140,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('2880686a-5cec-5542-016c-8663ce29b49f','Trineo Decorativo MDF','trineo-decorativo-mdf','Trineo de MDF armado en 3D para colocar dulces, regalos o figuras.',NULL,'["Natural","Rojo","Blanco"]','["Chico","Mediano","Grande"]','["Armado 3D","Espacio para dulces","Corte y grabado lÃ¡ser","Pintura sellada"]','sled,christmas,wood',0,1,0,0,280,NULL,NULL,16,52,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('7796ecb1-b7e0-93d6-2e3a-46b5f0dc2721','Camino de Mesa NavideÃ±o DTF UV','camino-mesa-navideno-dtf','Camino de mesa con estampado DTF UV que resiste el lavado sin despintarse.',NULL,'["Rojo","Verde","Blanco"]','["1.20 m","1.80 m","2.40 m"]','["DTF UV de alta duraciÃ³n","No se despinta","Lavable en mÃ¡quina","DiseÃ±o exclusivo"]','table,runner,christmas',0,1,0,0,190,NULL,NULL,30,58,4.6,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('e614a2e4-692b-e428-6a78-e6aab442df43','Set 4 Cuadros NavideÃ±os UV','set-4-cuadros-navidenos-uv','Cuatro cuadros navideÃ±os impresos en UV para vestir cualquier pared.',NULL,'["Natural","Rojo","Verde"]','["20x20 cm","25x25 cm","30x30 cm"]','["Set de 4 piezas","ImpresiÃ³n UV","Cinta doble cara incluida","DiseÃ±os a juego"]','christmas,wall,art',0,1,0,1,340,NULL,420,18,46,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('ffded28d-2ce7-a7d1-7dc2-1eebfadd1153','Bota NavideÃ±a DTF UV Personalizada','bota-navidad-dtf-personalizada','Bota navideÃ±a personalizada con nombre y estampado DTF UV.',NULL,'["Rojo","Verde","Blanco"]','["Chica","Mediana","Grande"]','["Nombre incluido","DTF UV duradero","Tela resistente","Lista para colgar"]','christmas,stocking,personalized',1,1,0,0,130,NULL,NULL,60,180,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('d95a196b-4a4f-1514-dab0-4dd451823ffb','Botita NavideÃ±a para Dulces','botita-navidad-dulces','Botita de MDF para dulces, ideal para recuerditos escolares y posadas.',NULL,'["Rojo","Verde","Blanco"]','["Chica","Mediana","Grande"]','["Se arma fÃ¡cil","Ideal mayoreo","Personalizable con nombre","Precio por pieza"]','christmas,stocking,candy',0,1,0,0,60,NULL,NULL,120,340,4.6,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('5162bcd7-60e6-3b14-aa18-30095576c3c7','Guirnalda de Estrellas MDF','guirnalda-estrellas-mdf','Guirnalda de estrellas de MDF para decorar pared, ventana o escaleras.',NULL,'["Natural","Dorado","Blanco"]','["1.5 m","2 m","3 m"]','["Ligera","Reutilizable","CordÃ³n incluido","Pintura mate"]','garland,stars,christmas',0,1,0,0,170,NULL,NULL,44,96,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('16516242-1080-7d41-1337-6408750c619d','Vela LED NavideÃ±a Decorada','vela-led-navidad-decorada','Vela LED con luz cÃ¡lida: decoraciÃ³n segura, sin flama ni riesgo.',NULL,'["Blanco","Dorado","Rojo"]','["15 cm","20 cm","25 cm"]','["Luz LED cÃ¡lida","Funciona con pila","Segura con niÃ±os","Base decorada"]','led,candle,christmas',0,1,0,0,120,NULL,NULL,70,150,4.6,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('8cb4b793-87b5-9a5e-64a4-c5aba438999e','Topper para Pastel NavideÃ±o','topper-pastel-navideno','Topper navideÃ±o para pastel: el detalle final de tu mesa.',NULL,'["Rojo","Dorado","Verde"]','["12 cm","15 cm","20 cm"]','["Palillo incluido","ImpresiÃ³n UV doble cara","Reutilizable","Varios diseÃ±os"]','cake,topper,christmas',0,1,0,0,110,NULL,NULL,85,190,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('66c75943-477c-fde5-a3a7-428cd5facba0','Playera NavideÃ±a Grinch Merry Christmas','playera-grinch-merry-christmas','Playera de temporada Grinch Merry Christmas con estampado DTF UV.',NULL,'["Negro","Blanco","Rojo","Verde","Azul marino"]','["CH","M","G","XG","2XG"]','["DTF UV que no se despinta","AlgodÃ³n peinado","5 tallas","DiseÃ±o de temporada"]','christmas,tshirt,grinch',1,1,0,0,320,NULL,380,48,210,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('7dc867f8-972e-3c59-3cc6-53356f864bdf','Playera Copo de Nieve','playera-copo-de-nieve','Playera navideÃ±a con diseÃ±o de copo de nieve: elegante y discreta.',NULL,'["Blanco","Azul","Negro","Gris"]','["CH","M","G","XG","2XG"]','["Estampado DTF UV","Tela suave","Corte unisex","Lavable en mÃ¡quina"]','snowflake,tshirt,winter',0,1,0,0,320,NULL,380,40,168,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('fe23cda9-4af5-4de7-de60-22db01ebe1b3','Playera Merry Grinch mÃ¡s','playera-merry-grinch-mas','Playera Merry Grinch mÃ¡s, la favorita de la temporada navideÃ±a.',NULL,'["Verde","Negro","Blanco","Rojo"]','["CH","M","G","XG","2XG"]','["DiseÃ±o exclusivo","DTF UV premium","Corte unisex","Tallas CH a 2XG"]','grinch,christmas,tshirt',0,1,0,0,320,NULL,NULL,36,152,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');

INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('2ecf298e-1ecc-ece7-4dbc-6ccb1d201d0e','Playera NavideÃ±a Familia Pack 4','playera-navidad-familia-pack4','Pack familiar de playeras navideÃ±as personalizadas con el nombre de cada quien.',NULL,'["Rojo","Verde","Negro","Blanco"]','["Pack 4 piezas","Pack 5 piezas","Pack 6 piezas"]','["Nombres incluidos","Ahorro vs. pieza suelta","DiseÃ±os combinados","Ideal para la foto familiar"]','family,christmas,tshirts',0,1,0,1,1150,NULL,1400,12,38,5,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('96f7fb9d-5cef-5540-02fd-bf2b2344e162','Sudadera NavideÃ±a Personalizada','sudadera-navideno-personalizada','Sudadera con capucha y estampado navideÃ±o personalizado.',NULL,'["Negro","Gris","Rojo","Verde"]','["CH","M","G","XG","2XG"]','["Interior afelpado","DTF UV","Personaliza tu nombre","Unisex"]','hoodie,christmas,sweater',0,1,0,0,480,NULL,560,26,74,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('c4122d23-7c79-96d8-6c48-50fb63439710','Body BebÃ© NavideÃ±o','body-bebe-navideno','Body para bebÃ© con diseÃ±o navideÃ±o y nombre personalizado.',NULL,'["Blanco","Rojo","Verde"]','["0-3 m","3-6 m","6-9 m","9-12 m"]','["AlgodÃ³n suave","Broches laterales","Nombre incluido","Regalo perfecto"]','baby,bodysuit,christmas',0,1,0,0,260,NULL,NULL,30,68,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('da067e4e-3b04-331b-26ad-0673a66f8cc8','Porta Uvas de MDF Personalizado DTF UV','porta-uvas-mdf-personalizado','Porta uvas de MDF personalizado con DTF UV. Porque cada uva merece un deseo especial.',NULL,'["Natural","Dorado","Rojo","Azul"]','["12 uvas","24 uvas","Con base"]','["DiseÃ±o Ãºnico con nombre","Acabado brillante","12 o 24 espacios","Haz de tu mesa un momento inolvidable"]','grapes,newyear,wood',1,1,0,0,180,NULL,220,90,540,5,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('191d6e1b-3b11-1fe3-011a-e0857e3f38f1','Set 12 Porta Uvas Mini MDF','set-12-porta-uvas-mini','Set de 12 porta uvas individuales para tu cena de AÃ±o Nuevo.',NULL,'["Natural","Dorado","Multicolor"]','["12 piezas","24 piezas","48 piezas"]','["Ideal para cena familiar","Precio por set","Personalizables","Listos para la mesa"]','newyear,table,grapes',0,1,0,1,520,NULL,640,30,128,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('0ad1083a-445c-20cc-0415-2ad6cc585128','Corona Mis 12 Deseos AÃ±o Nuevo','corona-12-deseos-ano-nuevo','Corona con 12 espacios para escribir los deseos de cada mes del aÃ±o.',NULL,'["Dorado","Natural","Rojo"]','["25 cm","30 cm","40 cm"]','["12 tarjetitas incluidas","Reutilizable cada aÃ±o","Pluma incluida","Centro de mesa perfecto"]','newyear,crown,decoration',0,1,0,0,240,NULL,NULL,40,96,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('036639dd-aab9-990d-a458-83f97af4adce','Letrero Feliz AÃ±o Nuevo MDF 30x20','letrero-feliz-ano-nuevo','Letrero Feliz AÃ±o Nuevo con acabado metÃ¡lico dorado.',NULL,'["Dorado","Negro","Natural"]','["20x15 cm","30x20 cm","40x30 cm"]','["Acabado espejo","Corte lÃ¡ser","Base incluida","3 tamaÃ±os"]','newyear,sign,party',0,1,0,0,210,NULL,NULL,34,88,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('6b5a73c6-8a72-cae6-6df4-78685f4ab505','Copa Decorada DTF UV AÃ±o Nuevo','copa-decorada-dtf-ano-nuevo','Copa decorada con DTF UV para el brindis de AÃ±o Nuevo.',NULL,'["Transparente","Dorado","Rojo"]','["1 copa","6 copas","12 copas"]','["Vinil resistente","Se lava a mano","Personaliza el nombre","Precio por pieza"]','champagne,glass,newyear',0,1,0,0,150,NULL,NULL,120,320,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('97a6efc3-6a30-f764-30c9-e0eec4d548ac','Kit Brindis 6 Copas + Porta Uvas','kit-brindis-6-copas-porta-uvas','Kit completo para tu brindis: 6 copas decoradas y porta uvas a juego.',NULL,'["Dorado","Rojo","Plateado"]','["Kit 6 piezas","Kit 12 piezas","Kit 24 piezas"]','["Todo personalizado","Listo para usar","Ahorro vs. suelto","Empaque de regalo"]','newyear,party,glassware',0,1,0,1,890,NULL,1080,14,42,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('c3c22011-47a5-c7a1-a69b-4003f0245f03','BanderÃ­n AÃ±o Nuevo DTF UV','banderin-ano-nuevo-dtf','BanderÃ­n de tela con estampado DTF UV para tu fiesta de AÃ±o Nuevo.',NULL,'["Dorado","Negro","Rojo"]','["1.5 m","2 m","3 m"]','["Tela resistente","Reutilizable","CordÃ³n incluido","FÃ¡cil de colgar"]','bunting,newyear,party',0,1,0,0,95,NULL,NULL,80,140,4.5,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('24564e7a-36f6-a4a0-a6ca-ee02c8436f5f','Paquete Amor y Amistad 1','paquete-amor-amistad-1','Paquete 1 de Amor y Amistad (22.5x13x9 cm): caja decorada con detalles y dulces.',NULL,'["Rojo","Rosa","Blanco"]','["22.5x13x9 cm","24x14.5x10 cm","34x23.5x8.5 cm"]','["Caja decorada a mano","Incluye detalles sorpresa","Listo para regalar","Personalizable con nombre"]','valentine,gift,box',1,1,0,0,230,NULL,NULL,28,118,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('2ded56ee-176b-46f4-788a-a5859b83b80f','Paquete Amor y Amistad 2','paquete-amor-amistad-2','Paquete 2 de Amor y Amistad (24x14.5x10 cm) con mÃ¡s piezas y moÃ±o premium.',NULL,'["Rojo","Rosa","Dorado"]','["24x14.5x10 cm","22.5x13x9 cm","34x23.5x8.5 cm"]','["TamaÃ±o mediano","MÃ¡s piezas incluidas","MoÃ±o premium","Tarjeta personalizada"]','valentine,gift,heart',0,1,0,0,270,NULL,NULL,24,96,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('bd8ad955-6bc1-e304-daf0-ccf1163aaa17','Paquete Amor y Amistad 3','paquete-amor-amistad-3','Paquete 3 de Amor y Amistad (34x23.5x8.5 cm), el formato mÃ¡s completo.',NULL,'["Rojo","Rosa","Blanco"]','["34x23.5x8.5 cm","24x14.5x10 cm","22.5x13x9 cm"]','["Formato alargado","Ideal para arreglo","Tapa decorada","Sorprende a esa persona"]','valentine,gift,romantic',0,1,0,1,270,NULL,320,22,88,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('4258d140-6791-f6ee-2ad5-582fa16023bf','Gnomos Enamorados 10 cm','gnomos-enamorados-10cm','Gnomos enamorados de 10 cm: el detalle tierno para San ValentÃ­n.',NULL,'["Rosa","Rojo","Blanco","Morado"]','["10 cm","15 cm","20 cm"]','["Precio por pieza","Se venden en par","Tres tamaÃ±os","Hechos a mano"]','gnome,valentine,love',1,1,0,0,45,NULL,NULL,200,730,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('6de8c768-eaac-c0c7-145d-df951a1dc1e4','Caja CorazÃ³n MDF','caja-corazon-mdf','Caja en forma de corazÃ³n para guardar dulces, cartas o joyerÃ­a.',NULL,'["Rojo","Rosa","Natural","Dorado"]','["10 cm","15 cm","20 cm","25 cm"]','["Tapa deslizante","Grabado personalizado","Interior forrado","4 tamaÃ±os"]','heart,box,valentine',0,1,0,0,160,NULL,NULL,65,210,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('395789c8-a5a9-2933-51b7-d71645178fdc','Letrero Te Amo MDF','letrero-te-amo-mdf','Letrero Te Amo en MDF, perfecto para decorar o para regalar.',NULL,'["Rojo","Rosa","Dorado","Natural"]','["20 cm","30 cm","40 cm"]','["Corte lÃ¡ser","Pintura sellada","Para base o pared","Personalizable"]','love,sign,wood',0,1,0,0,190,NULL,NULL,48,132,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('1579951a-f678-d1b6-bb45-2b8ce3c68744','Arreglo Floral San ValentÃ­n 25x20','arreglo-floral-san-valentin','Arreglo floral eterno para San ValentÃ­n: nunca se marchita.',NULL,'["Rojo","Rosa","Blanco"]','["25x20 cm","30x25 cm","35x30 cm"]','["Flores artificiales premium","Base decorada","Hecho a mano","Entrega el mismo dÃ­a en CDMX"]','roses,valentine,flowers',0,1,0,0,160,NULL,NULL,26,74,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('758f2270-4483-bdc3-f41c-95f2ccee76e3','Globo Burbuja con Mensaje','globo-burbuja-con-mensaje','Globo burbuja relleno con mensaje personalizado y detalles.',NULL,'["Rojo","Rosa","Transparente","Dorado"]','["Chico","Mediano","Grande"]','["Mensaje personalizado","Relleno decorativo","Se entrega inflado","Ideal para sorpresa"]','balloon,gift,valentine',0,1,0,1,280,NULL,340,32,110,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('6aaef5d1-de9e-70ea-133d-7a8230c1d912','Set 2 Tazas Pareja Personalizadas','set-2-tazas-pareja','Par de tazas personalizadas con nombres o una frase especial.',NULL,'["Blanco","Rojo","Rosa","Negro"]','["11 oz","15 oz","Set 2 piezas"]','["ImpresiÃ³n UV full color","Aptas lavavajillas","Nombres incluidos","Empaque de regalo"]','mug,couple,gift',1,1,0,0,340,NULL,400,40,160,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('7ad04c8f-0c69-c6d6-3a7f-770126d83446','Llavero Pareja MDF','llavero-pareja-mdf','Llavero de pareja en MDF con los nombres grabados. Se vende el par.',NULL,'["Rojo","Rosa","Natural","Negro"]','["2 piezas","4 piezas","6 piezas"]','["Par con nombres","Argolla reforzada","Grabado lÃ¡ser","Precio por par"]','keychain,couple,love',0,1,0,0,60,NULL,NULL,150,420,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('2351d498-f707-c126-d952-f9ebb83b92a8','Oso de GraduaciÃ³n para Firmar 30 cm','oso-graduacion-firmar-30cm','Oso de graduaciÃ³n con espacio para que todos firmen y dejen mensajes inolvidables.',NULL,'["Blanco","CafÃ©","Gris","Azul marino"]','["30 cm","40 cm","50 cm"]','["Espacio para firmas","PlumÃ³n incluido","Birrete y toga","Recuerdo inolvidable"]','graduation,bear,teddy',1,1,0,0,320,NULL,380,60,240,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('76b972bb-4a8d-f7d5-a698-969941f072d7','Oso de GraduaciÃ³n 40 cm','oso-graduacion-40cm','Oso de graduaciÃ³n tamaÃ±o mediano, el favorito para la sesiÃ³n de fotos.',NULL,'["Blanco","CafÃ©","Azul marino"]','["40 cm","50 cm","60 cm"]','["Tela suave premium","Birrete personalizado","Nombre bordado opcional","Lavable a mano"]','graduation,teddy,bear',0,1,0,0,420,NULL,NULL,34,118,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('69d7bd11-a89a-c3b3-c615-0916d78f35a2','Oso de GraduaciÃ³n Gigante 50 cm','oso-graduacion-50cm','Oso gigante de graduaciÃ³n para un recuerdo monumental.',NULL,'["Blanco","CafÃ©","Gris"]','["50 cm","60 cm","70 cm"]','["TamaÃ±o XL","Personaliza nombre y aÃ±o","Birrete a juego","EnvÃ­o protegido"]','big,teddy,bear,graduation',0,1,0,0,520,NULL,NULL,20,62,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('20ab686b-cd70-74a0-2067-2f8ca90a2232','Pin Personalizado GraduaciÃ³n','pin-personalizado-graduacion','Pin personalizado de graduaciÃ³n: el recuerdo ideal para grupos escolares.',NULL,'["Dorado","Plateado","Azul marino","Rojo"]','["25 pz","50 pz","100 pz"]','["Precio por pieza","DiseÃ±o a tu medida","Cierre seguro","Mayoreo disponible"]','pin,badge,graduation',1,1,0,0,35,NULL,NULL,400,1250,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('cd9a7b6c-98b3-a5be-e4fc-b4c017ca7aae','Birrete Decorativo MDF','birrete-decorativo-mdf','Birrete de MDF decorativo para mesa de dulces o recuerdo de foto.',NULL,'["Negro","Azul marino","Dorado"]','["15 cm","20 cm","25 cm"]','["Corte lÃ¡ser","Borla incluida","Personaliza el aÃ±o","Base opcional"]','graduation,cap,mortarboard',0,1,0,0,150,NULL,NULL,55,130,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('1d9ac773-58b1-86ef-c26e-9386247e125b','Letrero Felicidades Graduado','letrero-felicidades-graduado','Letrero Felicidades Graduado con acabado elegante y nombre incluido.',NULL,'["Dorado","Negro","Azul marino","Natural"]','["25 cm","35 cm","45 cm"]','["Acabado metÃ¡lico","Nombre incluido","Corte lÃ¡ser","Reutilizable"]','graduation,sign,congrats',0,1,0,0,240,NULL,NULL,30,78,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('ae90def2-03fa-01d5-0a42-bcba0a9c742a','Marco de Foto GraduaciÃ³n MDF','marco-foto-graduacion-mdf','Marco personalizado con nombre, carrera y aÃ±o de graduaciÃ³n.',NULL,'["Natural","Negro","Dorado"]','["4x6 pulg","5x7 pulg","6x8 pulg"]','["Grabado personalizado","Base de mesa","AcrÃ­lico protector","Regalo ideal"]','photo,frame,graduation',0,1,0,1,280,NULL,330,28,86,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('2cb4a312-6094-85d5-207b-e1fb592ef7a6','Set 20 Osos Firmables + 20 Pines','set-20-osos-firmables-pines','PROMO grupal: al comprar 20 osos o mÃ¡s te regalamos 1 pin personalizado por cada oso.',NULL,'["Blanco","CafÃ©","Gris"]','["20 osos + 20 pines","30 osos + 30 pines","40 osos + 40 pines"]','["1 pin gratis por oso","Ideal grupos escolares o despedidas","Precio de mayoreo","Entrega programada"]','graduation,party,bears',0,1,0,1,6400,NULL,7800,8,22,5,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('a995503f-7db8-703a-5800-2e1d8d2484aa','Maquila DTF UV Planilla 38x100 cm','maquila-dtf-uv-38x100','ProducciÃ³n profesional de DTF UV desde 38x100 cm con calidad premium.',NULL,'["Multicolor"]','["38x100 cm","38x200 cm","38x500 cm"]','["ProducciÃ³n profesional","Calidad premium","Ideal mayoreo","AtenciÃ³n personalizada"]','printing,uv,workshop',1,1,0,0,380,NULL,NULL,100,480,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('20a54169-ad98-b469-5d7a-88641b49a4de','Maquila DTF UV Hoja A4','maquila-dtf-uv-hoja-a4','Hoja DTF UV tamaÃ±o A4 lista para aplicar en tus productos.',NULL,'["Multicolor"]','["A4","A3","A2"]','["Entrega rÃ¡pida","Alta definiciÃ³n","Para tazas, telas y mÃ¡s","Precio por hoja"]','dtf,transfer,printing',0,1,0,0,90,NULL,NULL,300,980,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('548fa467-93d8-6c19-b511-70581b47e0d0','Transfer DTF UV por Metro Lineal','transfer-dtf-uv-metro','Transfer DTF UV por metro lineal a precio de mayoreo.',NULL,'["Multicolor"]','["1 m","5 m","10 m"]','["Precio por metro","Colores vivos","Resistente al lavado","Ideal para producciÃ³n"]','transfer,textile,print',0,1,0,1,220,NULL,260,150,320,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('bd9725e5-ba49-65a3-bb4d-86a7ad85829d','Taza CerÃ¡mica 11 oz Personalizada','taza-ceramica-personalizada','Taza de cerÃ¡mica personalizada con foto, nombre o el logo de tu negocio.',NULL,'["Blanco","Interior rojo","Interior azul","Interior negro"]','["6 oz","9 oz","11 oz","15 oz"]','["ImpresiÃ³n UV full color","Apta microondas","4 tamaÃ±os","Precio por pieza"]','mug,ceramic,custom',1,1,0,0,180,NULL,NULL,180,640,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('e18697ce-6282-1401-c6c5-475eaec2d94e','Taza MÃ¡gica Cambia Color','taza-magica-cambia-color','Taza mÃ¡gica que revela tu diseÃ±o al contacto con el lÃ­quido caliente.',NULL,'["Negro","MÃ¡gico"]','["9 oz","11 oz","15 oz"]','["Efecto sorpresa","ImpresiÃ³n UV","Ideal para regalo","Caja incluida"]','magic,mug,color',0,1,0,1,250,NULL,300,70,240,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('31c5f21e-151e-a656-cea8-875f27f6e08a','Taza de Color Interior Personalizada','taza-color-interior','Taza blanca con interior y asa de color, personalizada a tu gusto.',NULL,'["Interior rojo","Interior azul","Interior rosa","Interior verde","Interior negro"]','["11 oz","15 oz","20 oz"]','["Interior de color","ImpresiÃ³n UV","5 colores","Ideal para regalo"]','colorful,mug,cup',0,1,0,0,210,NULL,NULL,90,210,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('7cee89ff-d91e-4a32-3d2b-9c245964be25','Termo 20 oz Personalizado','termo-20oz-personalizado','Termo de acero inoxidable personalizado que mantiene la temperatura por horas.',NULL,'["Acero","Blanco","Negro","Rojo","Azul"]','["12 oz","20 oz","30 oz"]','["Acero inoxidable","Tapa antiderrame","Grabado o impresiÃ³n UV","3 tamaÃ±os"]','tumbler,steel,thermos',1,1,0,0,380,NULL,NULL,60,190,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('5c60ebc6-55d4-4b27-b436-4e40c11a4ab2','Termo 30 oz Personalizado','termo-30oz-personalizado','Termo grande de 30 oz, ideal para el gym, la oficina o el diario.',NULL,'["Acero","Blanco","Negro","Turquesa"]','["20 oz","30 oz","40 oz"]','["Doble pared","Mango opcional","Popote incluido","Personalizado"]','tumbler,large,bottle',0,1,0,1,450,NULL,520,44,128,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('3a56ade2-3c02-c9ef-d516-c09b21aad6a8','Funda para Celular Personalizada','funda-celular-personalizada','Funda personalizada con tu foto, logo o el diseÃ±o que quieras.',NULL,'["Transparente","Negro","Blanco","Rosa"]','["iPhone","Samsung","Xiaomi","Huawei","Otro modelo"]','["ImpresiÃ³n UV resistente","Varios modelos","No se despinta","Protege tu equipo"]','phone,case,custom',0,1,0,0,220,NULL,NULL,120,280,4.6,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('7e96b484-644d-5a3d-2411-8eb02971081c','Etiquetas Adhesivas Personalizadas','etiquetas-adhesivas-personalizadas','Etiquetas para tus productos, tu marca personal o tu negocio.',NULL,'["Blanco","Transparente","Kraft","Dorado"]','["50 pz","100 pz","250 pz","500 pz"]','["Adhesivo resistente","Corte a medida","Ideal emprendedores","Precio de mayoreo"]','stickers,labels,branding',0,1,0,0,150,NULL,NULL,200,540,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('c3f18446-0a71-3fc7-fcbd-0e7a3048a4ad','Pines Personalizados','pines-personalizados','Pines personalizados con tu diseÃ±o: ideales para eventos y campaÃ±as.',NULL,'["Dorado","Plateado","Blanco","Multicolor"]','["25 pz","50 pz","100 pz","200 pz"]','["Precio por pieza","Cierre metÃ¡lico","DiseÃ±o a todo color","Mayoreo disponible"]','pin,badge,button',1,1,0,0,35,NULL,NULL,500,1600,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('a17a2532-173c-7b30-ee9c-1fa645b8619c','Llavero MDF Personalizado','llavero-mdf-personalizado','Llavero de MDF personalizado con nombre, logo o frase.',NULL,'["Natural","Blanco","Negro","Rojo","Dorado"]','["1 pieza","10 piezas","25 piezas","50 piezas"]','["Grabado o impresiÃ³n UV","Argolla reforzada","Precio por pieza","Listo en 24 h"]','keychain,wood,custom',1,1,0,0,45,NULL,NULL,400,1480,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('46cb1495-6f22-9ba5-eea8-03f33987a70e','Llavero AcrÃ­lico Personalizado','llavero-acrilico-personalizado','Llavero de acrÃ­lico con acabado brillante y corte a la forma de tu diseÃ±o.',NULL,'["Transparente","Blanco","Negro","Rosa"]','["3 mm","5 mm","Doble cara"]','["AcrÃ­lico 3 mm","Corte a forma","ImpresiÃ³n UV","EconÃ³mico"]','acrylic,keychain,clear',0,1,0,0,55,NULL,NULL,260,720,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('2ab162b1-e576-9f8a-882d-ed03d535a5ab','Llavero DTF UV Doble Cara','llavero-dtf-uv-doble-cara','Llavero con estampado DTF UV por ambos lados, sÃºper resistente.',NULL,'["Blanco","Negro","Multicolor"]','["1 pieza","10 piezas","25 piezas","50 piezas"]','["Doble cara","No se borra","SÃºper ligero","Precio de mayoreo"]','keychain,double,print',0,1,0,0,65,NULL,NULL,220,640,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('7167f70f-7aa9-45a9-bb8a-2e8c09525eb5','Placa de Reconocimiento UV','placa-reconocimiento-uv','Placa de reconocimiento con impresiÃ³n UV y base para escritorio.',NULL,'["Transparente","Dorado","Natural"]','["15x20 cm","20x25 cm","30x40 cm"]','["Acabado premium","Base incluida","Texto personalizado","Ideal para empresas"]','award,plaque,trophy',0,1,0,1,320,NULL,380,30,68,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('905c3869-a79e-a4fc-793e-f758f6823f26','Botella Personalizada DTF UV + Llavero Gratis','botella-personalizada-dtf-llavero','Personaliza tu botella con DTF UV y llÃ©vate GRATIS un llavero de MDF personalizado.',NULL,'["Transparente","Ãmbar","Verde","Azul"]','["330 ml","500 ml","750 ml","1 L"]','["Llavero de regalo","DiseÃ±o con tu equipo o nombre","Acabado duradero","Ideal para eventos"]','bottle,custom,drink',0,1,0,1,250,NULL,300,140,520,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('96df0ca9-ca2e-c04f-b27d-0694ce2a6cf0','Cilindro 1 L Personalizado','cilindro-1l-personalizado','Cilindro personalizado con iniciales: el recuerdo elegante para tu evento.',NULL,'["Transparente","Ãmbar","Azul"]','["500 ml","1 L","1.75 L"]','["DTF UV duradero","Acabado elegante","Mayoreo para eventos","Entrega programada"]','glass,bottle,wedding',1,1,0,0,280,NULL,NULL,110,380,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('e5b4b86d-60db-977d-43cd-9ffb7c715cbb','Vaso Cervecero Personalizado','vaso-cervecero-personalizado','Vaso cervecero personalizado: el regalo perfecto para papÃ¡ o los amigos.',NULL,'["Transparente","Ãmbar"]','["350 ml","500 ml","1 L"]','["Grabado resistente","Capacidad real","Ideal para regalo","Se lava a mano"]','beer,glass,mug',0,1,0,0,230,NULL,NULL,95,240,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('1b6717fd-d55f-7ceb-0d97-e311a7cd056a','LÃ¡mpara LED Personalizada','lampara-led-personalizada','LÃ¡mpara LED con tu diseÃ±o grabado y luz cÃ¡lida o RGB.',NULL,'["Blanco","CÃ¡lido","RGB"]','["15 cm","20 cm","25 cm","30 cm"]','["Luz LED regulable","Grabado a lÃ¡ser","Base de madera","Cable USB incluido"]','led,lamp,night',1,1,0,0,380,NULL,450,40,160,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('86d889df-08bc-dfc0-8c2d-4af0056ca521','LÃ¡mpara LED 3D AcrÃ­lico','lampara-led-3d-acrilico','LÃ¡mpara 3D de acrÃ­lico grabado con un efecto visual impresionante.',NULL,'["Blanco","RGB"]','["15 cm","20 cm","25 cm"]','["Efecto 3D","7 colores","Control tÃ¡ctil","Regalo estrella"]','3d,lamp,acrylic',0,1,0,0,450,NULL,NULL,32,118,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('fd34833c-ea03-3778-e527-38f316fd368b','LÃ¡mpara LED Base de Madera','lampara-led-base-madera','LÃ¡mpara LED con base de madera natural y acrÃ­lico grabado.',NULL,'["Natural","Nogal","Blanco"]','["18 cm","22 cm","28 cm"]','["Madera natural","AcrÃ­lico 4 mm","Luz cÃ¡lida","Hecho a mano"]','wood,lamp,led',0,1,0,0,420,NULL,NULL,26,74,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('8d8dad57-e5a3-8af1-8275-0a3ac9a5b86d','Charola Portapapeles MDF','charola-portapapeles-mdf','Charola portapapeles de MDF: prÃ¡ctica, resistente y personalizada.',NULL,'["Natural","Blanco","Negro","Dorado"]','["20x30 cm","25x35 cm","30x40 cm"]','["MDF 6 mm","Grabado personalizado","Sellado protector","Varios tamaÃ±os"]','tray,wood,clipboard',0,1,0,0,220,NULL,NULL,48,140,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('660dedaa-d6eb-26dc-b183-332e14aa1245','Charola Decorativa MDF','charola-decorativa-mdf','Charola decorativa con asas, ideal para desayunos sorpresa o regalo.',NULL,'["Natural","Blanco","Dorado"]','["25x35 cm","30x40 cm","35x45 cm"]','["Con asas","Sellado contra humedad","DiseÃ±o impreso en UV","FÃ¡cil de limpiar"]','serving,tray,decorative',0,1,0,1,260,NULL,300,34,96,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('e368dc38-d2d5-35bc-ac8e-19f1db03ccf1','Portarretrato MDF Personalizado','portarretrato-mdf-personalizado','Portarretrato de MDF con frase, nombre o fecha grabada.',NULL,'["Natural","Blanco","Negro","Dorado"]','["4x6 pulg","5x7 pulg","6x8 pulg"]','["Grabado a lÃ¡ser","Base de mesa","AcrÃ­lico protector","3 medidas"]','photo,frame,wood',0,1,0,0,190,NULL,NULL,52,132,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('4dcef689-0103-3316-b225-902ed6602b68','Organizador de Escritorio MDF','organizador-escritorio-mdf','Organizador de escritorio en MDF para tu oficina o espacio de estudio.',NULL,'["Natural","Blanco","Negro"]','["3 divisiones","4 divisiones","5 divisiones"]','["Armado 3D","Varias divisiones","Grabado opcional","Resistente"]','desk,organizer,wood',0,1,0,0,290,NULL,NULL,26,62,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('2501e662-bc08-b21d-47b7-c508f12c7a40','Reloj MDF Personalizado','reloj-mdf-personalizado','Reloj de pared en MDF con diseÃ±o y nombre personalizado.',NULL,'["Natural","Blanco","Negro","Dorado"]','["20 cm","25 cm","30 cm","40 cm"]','["Maquinaria silenciosa","Grabado personalizado","Pila incluida","4 tamaÃ±os"]','clock,wood,wall',0,1,0,0,340,NULL,NULL,30,88,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('c106deb3-936d-db47-cd88-f74ca4f09f5c','Cuadro de Luz LED','cuadro-luz-led','Cuadro de luz LED con tu foto o frase favorita grabada.',NULL,'["CÃ¡lido","Blanco","RGB"]','["20x20 cm","30x30 cm","40x40 cm"]','["IluminaciÃ³n LED","Grabado fino","Para colgar o base","Enchufe USB"]','led,light,frame',0,1,0,1,520,NULL,620,20,54,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('75cd9e96-7d78-7c12-c7d6-0b022fad9781','Portallaves de Pared MDF','portallaves-pared-mdf','Portallaves de pared con ganchos metÃ¡licos y diseÃ±o personalizado.',NULL,'["Natural","Blanco","Negro","Dorado"]','["20 cm","30 cm","40 cm"]','["Ganchos metÃ¡licos","Grabado incluido","FÃ¡cil instalaciÃ³n","Regalo Ãºtil"]','key,holder,wall',0,1,0,0,180,NULL,NULL,44,118,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');

INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('417f77cb-1c88-2022-6c65-2d6427f4b273','Cilindros para Boda con Iniciales','cilindros-boda-iniciales','Cilindros personalizados con las iniciales de los novios. Hicimos 80 para una boda.',NULL,'["Transparente","Ãmbar"]','["50 pz","80 pz","100 pz","150 pz"]','["Precio por pieza","Acabado duradero y elegante","Recuerdo perfecto para invitados","Mayoreo para eventos"]','wedding,bottle,favors',1,1,0,0,95,NULL,NULL,500,2400,5,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('dbbae258-b317-2946-ad22-2b24b90d4934','Recuerdo de Boda MDF Personalizado','recuerdo-boda-mdf','Recuerdo de boda en MDF con los nombres y la fecha grabados.',NULL,'["Natural","Dorado","Blanco"]','["50 pz","100 pz","150 pz"]','["Nombres y fecha","Precio por pieza","Entrega programada","Empaque individual"]','wedding,favor,wood',0,1,0,0,75,NULL,NULL,400,1100,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('65cc676c-36bf-0872-a38f-4d941aad1f34','Letrero Mr & Mrs MDF','letrero-mr-mrs-mdf','Letrero Mr & Mrs para decorar el banquete o la sesiÃ³n de fotos.',NULL,'["Dorado","Natural","Blanco","Negro"]','["30 cm","40 cm","50 cm"]','["Acabado espejo","Corte lÃ¡ser","Reutilizable","3 tamaÃ±os"]','wedding,mr,mrs,sign',0,1,0,1,290,NULL,340,24,62,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('a3f08199-7bbe-6a8d-ed39-784557bdbd22','NÃºmeros de Mesa MDF','numeros-mesa-mdf','NÃºmeros de mesa en MDF con base: elegantes y reutilizables.',NULL,'["Natural","Dorado","Blanco"]','["1-10","1-15","1-20","1-30"]','["Base incluida","Precio por pieza","Acabado mate o brillante","Sets a tu medida"]','table,numbers,wedding',0,1,0,0,85,NULL,NULL,90,280,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('8b484713-d131-8d6b-ad33-213853e1bf10','Libro de Firmas MDF','libro-firmas-mdf','Libro de firmas con portada de MDF grabada para tu evento.',NULL,'["Natural","Dorado","Blanco"]','["20x25 cm","25x30 cm","30x40 cm"]','["Portada grabada","Hojas de calidad","Nombres incluidos","Recuerdo duradero"]','guestbook,wedding,book',0,1,0,0,380,NULL,NULL,18,44,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('583cc4fb-5d8d-edad-a574-7e320ecee698','Topper para Pastel de Boda','topper-pastel-boda','Topper para pastel de boda con iniciales o frase personalizada.',NULL,'["Dorado","Blanco","Natural"]','["12 cm","15 cm","20 cm"]','["Personalizado","Reutilizable","Palillo reforzado","Varios estilos"]','cake,topper,wedding',0,1,0,0,150,NULL,NULL,70,190,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('e1f9c279-7ea4-421a-0b68-df6ce9be1408','Invitaciones DTF UV','invitaciones-dtf-uv','Invitaciones impresas en DTF UV para bodas, XV aÃ±os y eventos.',NULL,'["Blanco","Kraft","Dorado","Rosa"]','["50 pz","100 pz","150 pz","200 pz"]','["ImpresiÃ³n UV nÃ­tida","Precio por pieza","DiseÃ±o incluido","Entrega rÃ¡pida"]','invitation,card,wedding',0,1,0,0,45,NULL,NULL,350,820,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('11dafb09-f874-29dd-2511-57d9a2f1b855','Corona XV AÃ±os Decorada','corona-xv-anos-decorada','Corona decorada para XV aÃ±os: el accesorio estrella de la sesiÃ³n de fotos.',NULL,'["Dorado","Plateado","Rosa"]','["20 cm","25 cm","30 cm"]','["Piedras y perlas","Base reforzada","Peine incluido","Se ajusta a la cabeza"]','tiara,crown,quinceanera',0,1,0,1,320,NULL,380,22,58,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('e8c5c55f-83a5-0d40-501c-77df65edbf0d','Calaverita MDF DÃ­a de Muertos','calaverita-mdf-dia-muertos','Calaverita de MDF decorada para tu ofrenda, altar o pared.',NULL,'["Blanco","Negro","Multicolor","Dorado"]','["15 cm","20 cm","30 cm"]','["Pintura a mano","DiseÃ±o mexicano","Base opcional","Varios estilos"]','dayofthedead,skull,muertos',1,1,0,0,120,NULL,NULL,85,250,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('4bf43ba7-57ce-e219-a05b-2ad580ff86ea','Catrina Decorativa 30 cm','catrina-decorativa-30cm','Catrina decorativa de MDF con detalles florales pintados a mano.',NULL,'["Multicolor","Blanco","Negro"]','["20 cm","30 cm","40 cm","50 cm"]','["Pintada a mano","MDF 3 mm","Base incluida","Pieza de colecciÃ³n"]','catrina,dayofthedead,mexico',0,1,0,1,380,NULL,450,30,96,5,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('acc93800-c574-fde8-9e91-6d06faf2d33b','Arreglo Floral DÃ­a de Muertos','arreglo-floral-dia-muertos','Arreglo floral con cempasÃºchil artificial que nunca se marchita.',NULL,'["Naranja","Morado","Rojo"]','["25x20 cm","30x25 cm","35x30 cm"]','["CempasÃºchil artificial","Reutilizable cada aÃ±o","Base decorada","Hecho a mano"]','marigold,dayofthedead,flowers',0,1,0,0,260,NULL,NULL,24,62,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('cef30213-a6e2-6137-f5e9-ffce952c8beb','Set Ofrenda MDF','set-ofrenda-mdf','Set de piezas de MDF para montar tu ofrenda completa.',NULL,'["Natural","Multicolor","Naranja"]','["Set 5 piezas","Set 8 piezas","Set 12 piezas"]','["Pan de muerto decorativo","Velas decoradas","Papel picado incluido","Set armado"]','altar,dayofthedead,offering',0,1,0,0,340,NULL,NULL,26,70,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('5cb8f5d6-2b03-d372-6696-b4033b0034da','Guirnalda Papel Picado MDF','guirnalda-papel-picado-mdf','Guirnalda de papel picado en MDF: resistente y reutilizable.',NULL,'["Multicolor","Rosa","Morado"]','["1.5 m","2 m","3 m"]','["No se rompe","Reutilizable","CordÃ³n incluido","DiseÃ±o tradicional"]','papel,picado,bunting',0,1,0,0,150,NULL,NULL,60,140,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('c2ab795c-11d6-5066-4f99-5af5bf3235bf','Taza DÃ­a de las Madres Personalizada','taza-dia-madres-personalizada','Taza personalizada para mamÃ¡ con foto, nombre o mensaje especial.',NULL,'["Blanco","Interior rosa","Interior rojo"]','["11 oz","15 oz","Set 2 piezas"]','["Foto y texto incluidos","ImpresiÃ³n UV","Caja de regalo","Entrega rÃ¡pida"]','mothersday,mug,gift',1,1,0,0,180,NULL,220,120,430,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('2367b63f-44c2-f8e5-9a02-dcdd1fbb82c6','Letrero Feliz DÃ­a MamÃ¡ MDF','letrero-feliz-dia-mama','Letrero decorativo para el DÃ­a de las Madres, personalizable con su nombre.',NULL,'["Rosa","Dorado","Blanco","Natural"]','["20 cm","30 cm","40 cm"]','["Nombre incluido","Acabado brillante","Para base o pared","Regalo emotivo"]','mothersday,sign,love',0,1,0,0,210,NULL,NULL,55,160,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('55472228-fb9c-6f99-f854-ee15fa8b1c92','Taza DÃ­a del Padre Personalizada','taza-dia-padres-personalizada','Taza para papÃ¡ con la frase, foto o logo que Ã©l elija.',NULL,'["Blanco","Negro","Interior azul"]','["11 oz","15 oz","Set 2 piezas"]','["Personalizada","ImpresiÃ³n UV","Caja de regalo","Ideal para papÃ¡"]','fathersday,mug,gift',0,1,0,0,180,NULL,NULL,100,320,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('38833972-d608-316b-c027-eef862291c82','Llavero PapÃ¡ MDF Grabado','llavero-papa-mdf','Llavero grabado con una frase para papÃ¡: detalle pequeÃ±o, recuerdo grande.',NULL,'["Natural","Negro","Dorado"]','["1 pieza","5 piezas","10 piezas","25 piezas"]','["Grabado a lÃ¡ser","Argolla reforzada","Precio por pieza","Listo en 24 h"]','keychain,dad,wood',0,1,0,0,55,NULL,NULL,220,480,4.7,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('5084238d-56c2-32b1-02a2-c911e63df792','AlcancÃ­a MDF Personalizada','alcancia-mdf-personalizada','AlcancÃ­a de MDF personalizada con el nombre del peque: enseÃ±a y decora.',NULL,'["Natural","Blanco","Rosa","Azul"]','["12 cm","15 cm","20 cm"]','["Con tapa y candado","Nombre grabado","Pintura no tÃ³xica","3 tamaÃ±os"]','piggy,bank,kids,wood',0,1,0,0,190,NULL,NULL,75,210,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('8a8b354e-7504-d3b9-c30e-9d7365cba36e','Set Bloques DidÃ¡cticos MDF','set-bloques-didacticos-mdf','Bloques didÃ¡cticos de MDF con letras y nÃºmeros para aprender jugando.',NULL,'["Multicolor","Natural"]','["Set 6 piezas","Set 10 piezas","Set 15 piezas"]','["Pintura no tÃ³xica","Bordes redondeados","Letras y nÃºmeros","Empaque de regalo"]','blocks,toys,kids,wooden',0,1,0,1,240,NULL,290,40,96,4.9,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('a68c4085-d810-3c2f-575a-0e2d5768f464','Calabaza Halloween MDF','calabaza-halloween-mdf','Calabaza de Halloween en MDF para decorar la entrada o el interior.',NULL,'["Naranja","Negro","Blanco"]','["15 cm","20 cm","30 cm"]','["Pintura a mano","Se arma en 3D","Reutilizable","Varios tamaÃ±os"]','halloween,pumpkin,decor',0,1,0,0,180,NULL,NULL,65,180,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('6d79b3d7-8eae-3636-9dd5-02ea3abbbcb9','Arreglo Floral Primavera 25x20','arreglo-floral-primavera','Arreglo floral de primavera que nunca se marchita: color todo el aÃ±o.',NULL,'["Rosa","Blanco","Amarillo","Morado","Verde"]','["25x20 cm","30x25 cm","35x30 cm"]','["Flores artificiales premium","Base decorada","Hecho a mano","5 colores disponibles"]','spring,flowers,bouquet',0,1,0,0,160,NULL,NULL,28,82,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('739f55bd-7452-876a-fc80-b98daa098489','Ãrbolito NavideÃ±o de MDF','arbolito-navideno-mdf','Ãrbolito de MDF para escritorio, mesa de dulces o centro de mesa.',NULL,'["Natural","Verde","Dorado","Blanco"]','["20 cm","30 cm","40 cm"]','["MDF 3 mm","Base desmontable","Se arma en segundos","Pintura acrÃ­lica sellada"]','christmas,tree,wood',1,1,0,0,140,NULL,NULL,60,240,4.8,NULL,'[]',NULL,NULL,'[]',NULL,'[]',NULL,0,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('9476ead9-6b0a-4af8-a184-f3bcf4f57102','Esferas','Navidad, Personalido','Mdf',NULL,'["Rojo","Azul","Dorado"]','["15","esfera con foto"]','["Bonitas esferas navideÃ±as"]',NULL,0,1,0,0,25,NULL,NULL,0,0,0,'','[]','[true,true,true,true,true]',NULL,'[]',NULL,'[]','[]',0,'2026-12-08T21:04:40.66');
INSERT OR IGNORE INTO "Producto" ("id","nombre","slug","descripcion","numeroArticulo","colores","tallas","caracteristicas","keywords","destacado","activo","nuevo","liquidacion","precioMinorista","precioDistribuidor","precioAnterior","stock","vendidos","calificacion","imagen","imagenes","imagenes_mini","imagen_personalizacion","imagenes_personalizacion","print_area","print_areas","personalizacion_campos","personalizable","creadoEn") VALUES ('1944b4b4-f2be-916a-805b-a0de85a4f1da','A1 Bolsa personalizable','adorno-feliz-ocasiones-papel','bolsa de papel con la frase personalizable, perfecto para regalar.',NULL,'["rosa","amarillo"]','["10 cm","20 cm"]','["ListÃ³n incluido","SÃºper ligero","ImpresiÃ³n UV","Precio por pieza"]','christmas,ornament,wooden',1,1,0,0,85,49,NULL,32,260,4.7,'','[]','[true]',NULL,'[]',NULL,'[]','[{"tipo":"foto","forma":"redonda","label":"Foto","obligatorio":true},{"max":50,"tipo":"textarea","label":"Nombre","obligatorio":true},{"max":50,"tipo":"textarea","label":"Mensaje","obligatorio":true},{"tipo":"foto","forma":"cuadrada","label":"foto extra","obligatorio":true}]',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Variante" ("id","productoId","talla","color","stock","extra","precio","precioDistribuidor","imagen","imagen_personalizacion","print_area","areas_campos") VALUES ('48cb4c9f-fc41-4bc7-abac-96ebda45292e','9476ead9-6b0a-4af8-a184-f3bcf4f57102','esfera con foto',NULL,0,0,NULL,NULL,'',NULL,NULL,NULL);
INSERT OR IGNORE INTO "Variante" ("id","productoId","talla","color","stock","extra","precio","precioDistribuidor","imagen","imagen_personalizacion","print_area","areas_campos") VALUES ('1477e485-1eb7-47fd-8ffe-b9b5e9da9554','1944b4b4-f2be-916a-805b-a0de85a4f1da','10 cm','rosa',10,0,85,49,'','','{"x":25.5,"y":33,"width":50,"height":57.9}','[{"x":23.5,"y":39.6,"width":46,"height":25.2},{"x":24.1,"y":31.5,"width":44.8,"height":8.3},{"x":24.1,"y":65.1,"width":47.1,"height":13.1},{"x":24,"y":78.9,"width":47.6,"height":15.4}]');
INSERT OR IGNORE INTO "Variante" ("id","productoId","talla","color","stock","extra","precio","precioDistribuidor","imagen","imagen_personalizacion","print_area","areas_campos") VALUES ('bd5679ed-9f70-4bef-b57f-cf52fce31384','1944b4b4-f2be-916a-805b-a0de85a4f1da','20 cm','rosa',12,0,160,145,'','','{"x":24.4,"y":31.9,"width":49.4,"height":59.3}','[{"x":23.5,"y":39.6,"width":46,"height":25.2},{"x":24.1,"y":31.5,"width":44.8,"height":8.3},{"x":24.1,"y":65.1,"width":47.1,"height":13.1},{"x":24,"y":78.9,"width":47.6,"height":15.4}]');
INSERT OR IGNORE INTO "Variante" ("id","productoId","talla","color","stock","extra","precio","precioDistribuidor","imagen","imagen_personalizacion","print_area","areas_campos") VALUES ('67df9c98-0821-41fa-8350-c01fa574f46f','1944b4b4-f2be-916a-805b-a0de85a4f1da','10 cm','amarillo',4,0,85,49,'','','{"x":30,"y":30,"width":39.8,"height":41.1}','[{"x":29.6,"y":38.6,"width":40.8,"height":17.5},{"x":32.2,"y":30.1,"width":35.8,"height":8.3},{"x":32.3,"y":56.5,"width":34.1,"height":4.5},{"x":35.9,"y":62.9,"width":28.9,"height":10.1}]');
INSERT OR IGNORE INTO "Variante" ("id","productoId","talla","color","stock","extra","precio","precioDistribuidor","imagen","imagen_personalizacion","print_area","areas_campos") VALUES ('24e3db80-6700-44e2-90c0-225f3ce9a676','1944b4b4-f2be-916a-805b-a0de85a4f1da','20 cm','amarillo',6,0,160,145,'','','{"x":30,"y":30,"width":39.2,"height":40.2}','[{"x":29.6,"y":38.6,"width":40.8,"height":17.5},{"x":32.2,"y":30.1,"width":35.8,"height":8.3},{"x":32.3,"y":56.5,"width":34.1,"height":4.5},{"x":35.9,"y":62.9,"width":28.9,"height":10.1}]');
INSERT OR IGNORE INTO "Resena" ("id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn") VALUES ('bbac8b24-7c6f-303e-68f4-83c9eb1181a9','da067e4e-3b04-331b-26ad-0673a66f8cc8',NULL,'Mariana G.','Ciudad de MÃ©xico',5,'Los porta uvas quedaron hermosos, el acabado brillante se ve increÃ­ble en la mesa. Mis invitados preguntaron dÃ³nde los comprÃ©.','Hace 2 semanas',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Resena" ("id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn") VALUES ('d899e0e3-c53e-334e-319b-4536347f8203','417f77cb-1c88-2022-6c65-2d6427f4b273',NULL,'Luis Fernando R.','Guadalajara, Jal.',5,'Pedimos 80 cilindros con las iniciales para nuestra boda y quedaron perfectos. Muy buena atenciÃ³n y entrega puntual.','Hace 1 mes',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Resena" ("id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn") VALUES ('ae03ffd9-befc-2d82-7389-e85eaa35af1d','2351d498-f707-c126-d952-f9ebb83b92a8',NULL,'Karla M.','Puebla, Pue.',5,'Los osos para firmar fueron el hit de la graduaciÃ³n de mi hija. La promo del pin por cada oso fue un sÃºper detalle.','Hace 3 semanas',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Resena" ("id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn") VALUES ('50144513-0d97-2cae-f4e8-ce6d72badb29','20ab686b-cd70-74a0-2067-2f8ca90a2232',NULL,'Escuela Primaria Benito JuÃ¡rez','CDMX',5,'Pedimos 120 pines personalizados para la generaciÃ³n. Excelente precio de mayoreo y calidad impecable.','Hace 2 meses',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Resena" ("id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn") VALUES ('a7578914-3597-e725-dc40-782ea9fd4ca7','66c75943-477c-fde5-a3a7-428cd5facba0',NULL,'Ana SofÃ­a T.','Monterrey, N.L.',4,'La playera estÃ¡ padrÃ­sima y no se ha despintado con las lavadas. PedÃ­ una talla mÃ¡s y me quedÃ³ perfecta.','Hace 1 mes',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Resena" ("id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn") VALUES ('3a7f9c6b-dc5d-9967-b6b7-3f266ee8ca3a','905c3869-a79e-a4fc-793e-f758f6823f26',NULL,'Roberto C.','QuerÃ©taro, Qro.',5,'ComprÃ© una botella personalizada y me regalaron el llavero. SÃºper rÃ¡pido por WhatsApp y llegÃ³ bien empaquetado.','Hace 3 dÃ­as',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Resena" ("id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn") VALUES ('68b9f85c-e8e0-ee69-b3d0-e2587ca41dfb','2ded56ee-176b-46f4-788a-a5859b83b80f',NULL,'Fernanda L.','Toluca, Edo. MÃ©x.',5,'El paquete 2 de Amor y Amistad superÃ³ lo que esperaba. Mi novio quedÃ³ encantado con la caja decorada.','Hace 5 dÃ­as',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Resena" ("id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn") VALUES ('e8d8f9f4-4381-fc60-26ca-54f059a65f8f','1b6717fd-d55f-7ceb-0d97-e311a7cd056a',NULL,'Diana P.','Ciudad de MÃ©xico',5,'La lÃ¡mpara LED con el nombre de mi hijo es preciosa, la luz cÃ¡lida se ve increÃ­ble de noche.','Hace 2 semanas',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Resena" ("id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn") VALUES ('f214809e-1c8f-a448-9306-98d75727c002','a995503f-7db8-703a-5800-2e1d8d2484aa',NULL,'Jorge A.','MÃ©rida, Yuc.',5,'Tengo un negocio de tazas y la maquila de DTF UV me salvÃ³. ProducciÃ³n profesional y atenciÃ³n personalizada.','Hace 1 mes',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Resena" ("id","productoId","usuarioId","autor","ciudad","estrellas","comentario","fecha","aprobada","creadoEn") VALUES ('cd39e475-9661-c3ab-2c0b-691a5c57cef0','2cb4a312-6094-85d5-207b-e1fb592ef7a6',NULL,'Grupo Escolar 6Â°B','CDMX',5,'Pedimos el set de 20 osos para la despedida de la generaciÃ³n. Todos firmaron y quedÃ³ como recuerdo increÃ­ble.','Hace 3 meses',1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Pedido" ("id","usuarioId","cliente","telefono","codigo","estado","subtotal","impuesto","envio","total","direccionEnvio","metodoPago","creadoEn") VALUES ('485be118-93c5-4297-bef9-1609d6b14ba7','8c4c5199-1d5f-4459-ad24-eb120150d775','alan alvarez','+525633242343','EK-MWWGE11COY2X','PAGADO',85,0,0,85,'','Tarjeta (Stripe)','2026-11-25T18:24:51.402');
INSERT OR IGNORE INTO "Pedido" ("id","usuarioId","cliente","telefono","codigo","estado","subtotal","impuesto","envio","total","direccionEnvio","metodoPago","creadoEn") VALUES ('c70cb2f7-424e-4aca-a6f8-29900dde4958','8c4c5199-1d5f-4459-ad24-eb120150d775','alan alvarez','+525560819387','EK-MWWH2NLMKCO7','PAGADO',85,0,0,85,'','Tarjeta (Stripe)','2026-11-25T18:44:00.355');
INSERT OR IGNORE INTO "Pedido" ("id","usuarioId","cliente","telefono","codigo","estado","subtotal","impuesto","envio","total","direccionEnvio","metodoPago","creadoEn") VALUES ('478b1149-6998-4681-9dcf-d57e4fb7db70','8c4c5199-1d5f-4459-ad24-eb120150d775','ALAN ALVAREZ','+525634234543','EK-MWWH62LQK8SQ','PAGADO',85,0,0,85,'','Tarjeta (Stripe)','2026-11-25T18:46:39.457');
INSERT OR IGNORE INTO "Pedido" ("id","usuarioId","cliente","telefono","codigo","estado","subtotal","impuesto","envio","total","direccionEnvio","metodoPago","creadoEn") VALUES ('8d8eb611-636e-45f1-9842-94716a4f226e','8c4c5199-1d5f-4459-ad24-eb120150d775','alan alvarez','+525534343434','EK-MWWHH9LFEEVL','PAGADO',45,0,0,45,'','Tarjeta (Stripe)','2026-11-25T18:55:21.71');
INSERT OR IGNORE INTO "Pedido" ("id","usuarioId","cliente","telefono","codigo","estado","subtotal","impuesto","envio","total","direccionEnvio","metodoPago","creadoEn") VALUES ('6e12119b-6337-46dd-b766-7bb32d8b2b58','8c4c5199-1d5f-4459-ad24-eb120150d775','ALAN ALVAREZ','+525534345344','EK-MWWHUMM6IQT8','PAGADO',45,0,0,45,'','Tarjeta (Stripe)','2026-11-25T19:05:45.149');
INSERT OR IGNORE INTO "DetallePedido" ("id","pedidoId","productoId","nombreProducto","cantidad","precioUnitario","tipoPrecio","talla","personalizacion") VALUES ('c2697f1e-2cef-4b5c-9fe7-362c960b9f0e','485be118-93c5-4297-bef9-1609d6b14ba7',NULL,'A1 Bolsa personalizable',1,85,'minorista',NULL,'{"campos":{"Foto":"[Foto adjunta]","Nombre":"MANI","Mensaje":"FELIZ CUMPLE","Nombre (color)":"#eb0f0f","Mensaje (color)":"#0d43e3","Nombre (fuente)":"Oswald","Mensaje (fuente)":"Caveat"},"imagen":""}');
INSERT OR IGNORE INTO "DetallePedido" ("id","pedidoId","productoId","nombreProducto","cantidad","precioUnitario","tipoPrecio","talla","personalizacion") VALUES ('144d0313-b112-429b-84ea-209420ef109a','c70cb2f7-424e-4aca-a6f8-29900dde4958',NULL,'A1 Bolsa personalizable',1,85,'minorista',NULL,'{"campos":{"Foto":"[Foto adjunta]","Nombre":"minino","Mensaje":"feliz cumple","Nombre (color)":"#d92058","Mensaje (color)":"#0a18e6","Nombre (fuente)":"Lobster","Mensaje (fuente)":"Oswald"},"imagen":""}');
INSERT OR IGNORE INTO "DetallePedido" ("id","pedidoId","productoId","nombreProducto","cantidad","precioUnitario","tipoPrecio","talla","personalizacion") VALUES ('52bd8b09-1833-4433-a1e8-4fa4c28669e4','478b1149-6998-4681-9dcf-d57e4fb7db70',NULL,'A1 Bolsa personalizable',1,85,'minorista',NULL,'{"campos":{"Foto":"[Foto adjunta]","Nombre":"MICHI","Mensaje":"FELIZ CUMPLE","Nombre (color)":"#e10909","Mensaje (color)":"#1d5ddd","Nombre (fuente)":"Caveat","Mensaje (fuente)":"Oswald"},"imagen":""}');
INSERT OR IGNORE INTO "DetallePedido" ("id","pedidoId","productoId","nombreProducto","cantidad","precioUnitario","tipoPrecio","talla","personalizacion") VALUES ('85b721c2-b31a-42e1-abd0-14993c42c1d1','8d8eb611-636e-45f1-9842-94716a4f226e',NULL,'Gnomos Enamorados 10 cm',1,45,'minorista',NULL,NULL);
INSERT OR IGNORE INTO "DetallePedido" ("id","pedidoId","productoId","nombreProducto","cantidad","precioUnitario","tipoPrecio","talla","personalizacion") VALUES ('c34ed992-2da6-402d-bd8e-4bb19e131aa4','6e12119b-6337-46dd-b766-7bb32d8b2b58',NULL,'Gnomos Enamorados 10 cm',1,45,'minorista',NULL,NULL);
INSERT OR IGNORE INTO "Factura" ("id","numero","pedidoId","pdfUrl","creadoEn") VALUES ('a7ce9b20-9b49-46b4-9063-7c2ad9e7b20c','EK-JJ01GIKQQX','485be118-93c5-4297-bef9-1609d6b14ba7',NULL,'2026-11-25T18:24:51.658');
INSERT OR IGNORE INTO "Factura" ("id","numero","pedidoId","pdfUrl","creadoEn") VALUES ('640ce05d-b817-4160-9288-080a30668377','EK-JJ046LA2TJ','c70cb2f7-424e-4aca-a6f8-29900dde4958',NULL,'2026-11-25T18:44:00.546');
INSERT OR IGNORE INTO "Factura" ("id","numero","pedidoId","pdfUrl","creadoEn") VALUES ('b0ff391d-6688-46ba-a980-40d90124915c','EK-JJ0V3KNTHX','478b1149-6998-4681-9dcf-d57e4fb7db70',NULL,'2026-11-25T18:46:39.6');
INSERT OR IGNORE INTO "Factura" ("id","numero","pedidoId","pdfUrl","creadoEn") VALUES ('3aa30224-3122-4921-a5af-d7d3aec2f51a','EK-JJ0PPPQYKZ','8d8eb611-636e-45f1-9842-94716a4f226e',NULL,'2026-11-25T18:55:21.891');
INSERT OR IGNORE INTO "Factura" ("id","numero","pedidoId","pdfUrl","creadoEn") VALUES ('c8c2a29c-0bd7-4194-95ae-77d122d707dc','EK-JJ0LGLJSLK','6e12119b-6337-46dd-b766-7bb32d8b2b58',NULL,'2026-11-25T19:05:45.308');
INSERT OR IGNORE INTO "Articulo" ("id","titulo","slug","resumen","contenido","bloques","imagen","publicado","autor","categoria","keywords","minutos","fecha","creadoEn","actualizadoEn") VALUES ('6456cc62-4e1e-3686-fd0a-f293edb664ad','CÃ³mo montar un nacimiento navideÃ±o en MDF paso a paso','como-montar-nacimiento-navideno-mdf','Del trazo a la mesa: quÃ© piezas lleva un nacimiento en MDF, cÃ³mo acomodarlas, cÃ³mo iluminarlo y cÃ³mo guardarlo para que te dure muchos diciembres.','<p>Armar el nacimiento es, para muchÃ­simas familias mexicanas, el momento en el que de verdad empieza la Navidad. En el taller lo vivimos cada aÃ±o: hay quien nos pide una sola pieza para completar el nacimiento de la abuela y hay quien estrena el conjunto completo en MDF. La ventaja del material es clara: pesa poco, se corta con precisiÃ³n milimÃ©trica, no se astilla como la madera maciza y aguanta el ajetreo de subir y bajar del clÃ³set temporada tras temporada. AquÃ­ te contamos cÃ³mo lo montamos nosotros y cÃ³mo puedes montar el tuyo en casa sin batallar.</p>

<h2>Paso 1. Define tamaÃ±o y lugar antes de comprar</h2>
<p>El error mÃ¡s comÃºn es comprar las figuras primero y buscarles espacio despuÃ©s. Mide la superficie donde va a vivir el nacimiento â€”mesa de centro, repisa, recibidor o la base del Ã¡rbolâ€” y decide desde ahÃ­. Como regla general: en una mesa de centro, entre 60 y 90 cm de ancho total se ve generoso sin estorbar; en una repisa angosta conviene un formato de 40 a 50 cm con figuras de 10 a 15 cm de alto.</p>
<ul>
<li><strong>Establo o portal:</strong> ancla la escena, va al centro y define el estilo (rÃºstico, minimalista o tradicional).</li>
<li><strong>Figuras principales:</strong> NiÃ±o JesÃºs, MarÃ­a y JosÃ©. Son las mÃ¡s grandes y las que mÃ¡s se ven.</li>
<li><strong>Figuras secundarias:</strong> Ã¡ngel, pastores, ovejas, buey y burro. Van alrededor, sin tapar a las principales.</li>
<li><strong>Reyes Magos:</strong> pueden ir en el mismo conjunto o venir de camino por otra repisa hasta el 6 de enero.</li>
<li><strong>Base o piso:</strong> un corte rectangular pintado de blanco, azul noche o acabado madera ayuda a que el conjunto se vea intencional y no regado.</li>
</ul>
<p>Si vas a montar sobre una superficie que se limpia seguido, pide las piezas con acabado sellado. El DTF UV que aplicamos en el taller deja una pelÃ­cula resistente a la humedad, asÃ­ que puedes pasar un trapo hÃºmedo sin miedo.</p>

<h2>Paso 2. Arma el establo y la base</h2>
<p>Trabaja de abajo hacia arriba: primero la base, luego el establo y al final las figuras. Si tu establo viene en varias piezas (frente, laterales y techo), Ã¡rmalo en el piso antes de subirlo a la mesa; asÃ­ detectas de inmediato si algÃºn ensamble necesita una pasada de lija.</p>
<p>Ya armado, revisa que quede a plomo. Un truco: pÃ¡rate a dos metros, cierra un ojo y mira el conjunto completo. Si el techo se ve inclinado o alguna figura parece flotar, corrÃ­gelo antes de pegar nada. Nosotros recomendamos no pegar las piezas entre sÃ­: asÃ­ puedes cambiar la composiciÃ³n cada aÃ±o y guardarlas planas, que es como mejor se conservan.</p>

<h2>Paso 3. Acomoda las figuras respetando la jerarquÃ­a</h2>
<p>Un nacimiento se lee como una escena, no como una colecciÃ³n de piezas. La mirada debe caer primero en el NiÃ±o JesÃºs, despuÃ©s en MarÃ­a y JosÃ©, luego en el Ã¡ngel y al final en pastores y animales.</p>
<ul>
<li>Deja al NiÃ±o JesÃºs al centro y ligeramente adelante del establo, nunca escondido al fondo.</li>
<li>Coloca a MarÃ­a y JosÃ© a los lados, inclinados hacia el centro.</li>
<li>Pon al Ã¡ngel arriba o detrÃ¡s, sin tapar al NiÃ±o.</li>
<li>Usa pastores y ovejas para cerrar la escena por los costados.</li>
</ul>
<blockquote>Un nacimiento bonito no es el que tiene mÃ¡s figuras, sino el que se entiende de un vistazo. Si dudas, quita una pieza: casi siempre sobra.</blockquote>

<img src="https://loremflickr.com/900/900/christmas%2Cnativity%2Cdecor?lock=493" data-hotlink="https://loremflickr.com/900/900/christmas%2Cnativity%2Cdecor?lock=493" alt="Nacimiento navideÃ±o de MDF pintado a mano con figuras y luces cÃ¡lidas" loading="lazy" decoding="async" width="900" height="600" onerror="EK_imgSwap(this)">

<p>Y si hay niÃ±os en casa, dales permiso de mover las figuras. Los nacimientos que mÃ¡s se disfrutan son los que se tocan y se reacomodan, y trabajamos el MDF con bordes lijados justo para eso.</p>

<h2>Paso 4. Ilumina y da el acabado final</h2>
<p>La luz cambia por completo el resultado. Una tira LED cÃ¡lida, de 2700 a 3000 K, escondida detrÃ¡s del establo da esa sensaciÃ³n de resplandor que ningÃºn foco directo logra. Evita las luces frÃ­as y los colores intermitentes: cansan la vista y compiten con las figuras.</p>
<p>Si quieres un efecto mÃ¡s logrado, agrega una segunda fuente de luz muy tenue por un costado: genera sombras suaves que dan volumen a las siluetas de MDF, sobre todo cuando son de una sola cara. Y no olvides el detalle final: una tela o camino de mesa en tono neutro debajo del nacimiento hace que todo se vea de revista.</p>

<h2>CÃ³mo guardarlo para que dure muchos diciembres</h2>
<ul>
<li>Envuelve cada figura en papel seda o plÃ¡stico burbuja; nunca sueltas en la caja.</li>
<li>Guarda las piezas planas y sin peso encima: el MDF resiste, pero se deforma con humedad y presiÃ³n constante.</li>
<li>Evita el garage si hay humedad; un clÃ³set interior es mejor.</li>
<li>Etiqueta la caja con el aÃ±o para saber quÃ© piezas tienes y cuÃ¡les faltan.</li>
</ul>
<p>Â¿Quieres tu nacimiento completo, la figura que le falta a tu colecciÃ³n o un establo a la medida de tu mesa? En <strong>Taller Creativo EK</strong> cortamos y personalizamos cada pieza y te mandamos vista previa antes de producir. EscrÃ­benos por WhatsApp al <strong>+52 556 220 8987</strong> con una foto del espacio donde lo vas a poner y te decimos quÃ© tamaÃ±o te conviene; tambiÃ©n puedes apartar desde nuestro <a href="tienda.html">catÃ¡logo en lÃ­nea</a>, porque en noviembre y diciembre la producciÃ³n se llena muy rÃ¡pido.</p>',NULL,NULL,1,'Taller Creativo EK','Navidad','christmas,nativity,decor',5,'22 de noviembre de 2025','2026-11-10T16:21:06.416','2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Articulo" ("id","titulo","slug","resumen","contenido","bloques","imagen","publicado","autor","categoria","keywords","minutos","fecha","creadoEn","actualizadoEn") VALUES ('da03ed72-e53b-b870-5ee6-3779775d0dd1','Porta uvas de AÃ±o Nuevo: historia, tradiciÃ³n de las 12 uvas y cÃ³mo personalizarlo','porta-uvas-ano-nuevo-tradicion-12-uvas','De dÃ³nde viene la costumbre de las 12 uvas, por quÃ© un porta uvas cambia la mesa de AÃ±o Nuevo y cÃ³mo personalizarlo para tu familia o tu negocio.','<p>A las doce campanadas, en MÃ©xico nadie discute: doce uvas, una por cada mes del aÃ±o que empieza. La costumbre es tan fuerte que ya es parte del menÃº de la cena, junto al pavo, los tamales y el champurrado. Y como todo lo que se repite cada aÃ±o, merece un objeto bonito que lo acompaÃ±e. De eso va este artÃ­culo: de la historia de la tradiciÃ³n y de por quÃ© un porta uvas personalizado se volviÃ³ uno de los regalos mÃ¡s pedidos en el taller.</p>

<h2>De dÃ³nde viene la tradiciÃ³n de las 12 uvas</h2>
<p>La costumbre naciÃ³ en EspaÃ±a a finales del siglo XIX y se popularizÃ³ a partir de 1909, cuando una cosecha enorme de uva en Alicante llevÃ³ a los comerciantes a promoverla como una forma de vender el excedente. La idea era sencilla: comer una uva por campanada y recibir el aÃ±o con suerte. De ahÃ­ saltÃ³ a LatinoamÃ©rica y en MÃ©xico se adoptÃ³ con entusiasmo, sobre todo a partir de los aÃ±os cincuenta, cuando la radio y la televisiÃ³n transmitÃ­an las campanadas en vivo.</p>
<p>Hoy conviven varias versiones. Unos piden un deseo por uva; otros asignan un mes a cada una y piden por ese mes en especÃ­fico; los mÃ¡s organizados anotan los deseos en un papelito antes de la cena. Sea cual sea tu versiÃ³n, el ritual se disfruta mÃ¡s cuando hay dÃ³nde ponerlas: nadie quiere estar cargando un plato hondo mientras suenan las campanadas.</p>

<h2>Por quÃ© un porta uvas y no un plato cualquiera</h2>
<p>Un porta uvas hace tres cosas al mismo tiempo: mantiene las uvas limpias y a la mano, ordena la mesa y se convierte en el adorno del centro. Los nuestros se cortan en MDF y se imprimen con DTF UV, asÃ­ que el diseÃ±o va sobre la superficie con acabado brillante y resistente a la humedad del lavado. AdemÃ¡s:</p>
<ul>
<li><strong>Queda listo desde antes:</strong> pones las 12 uvas y lo dejas en la mesa hasta la hora cero.</li>
<li><strong>Evita accidentes:</strong> con la emociÃ³n de las campanadas el plato siempre termina en el piso.</li>
<li><strong>Se vuelve tradiciÃ³n:</strong> lo sacas cada 31 de diciembre y ya es parte de la fiesta.</li>
<li><strong>Es un regalo Ãºtil:</strong> con el nombre de la familia o del negocio, funciona como detalle de fin de aÃ±o.</li>
</ul>

<img src="https://loremflickr.com/900/900/newyear%2Cgrapes%2Cparty?lock=532" data-hotlink="https://loremflickr.com/900/900/newyear%2Cgrapes%2Cparty?lock=532" alt="Porta uvas de MDF personalizado con uvas para la cena de AÃ±o Nuevo" loading="lazy" decoding="async" width="900" height="600" onerror="EK_imgSwap(this)">

<h2>CÃ³mo personalizar tu porta uvas</h2>
<p>La personalizaciÃ³n es lo que lo hace tuyo. Lo mÃ¡s pedido es el apellido de la familia, el aÃ±o que entra y una frase corta. Si es para un negocio, va el logo y el clÃ¡sico "Feliz AÃ±o Nuevo de parte de todo el equipo". Si es para una boda o un evento, se puede poner la fecha y los nombres de los novios.</p>
<ul>
<li><strong>Texto corto y grande:</strong> se lee mejor a distancia y no satura la pieza.</li>
<li><strong>Paleta de color:</strong> dorado y negro para un look elegante; rojo y verde si quieres algo mÃ¡s mexicano.</li>
<li><strong>Dos caras:</strong> el frente con el diseÃ±o y la parte de atrÃ¡s con un mensaje personal.</li>
<li><strong>Pie de mesa:</strong> si lo quieres de pie, no acostado, te lo entregamos con base.</li>
</ul>
<blockquote>El detalle que mÃ¡s nos agradecen los clientes no es el diseÃ±o, es que las uvas ya estÃ©n servidas y contadas antes de que empiece la cuenta regresiva.</blockquote>

<h2>Ideas para servirlo y no batallar en la cena</h2>
<p>Sirve las uvas lavadas y secas, sin tallo, para que se coman de un bocado. Si tu familia es grande, arma varios porta uvas iguales y reparte uno por mesa: se ven increÃ­bles en lÃ­nea y nadie se queda sin sus doce. Y si vas a brindar con sidra o champÃ¡n, colÃ³calos junto a las copas para que el momento sea continuo.</p>
<p>Un consejo extra: guarda la pieza en su bolsa o caja durante el aÃ±o, lejos de la humedad, y te va a durar muchÃ­simos 31 de diciembre. El MDF bien cuidado no se dobla ni pierde el color.</p>
<p>Â¿Quieres tu porta uvas personalizado para esta cena de AÃ±o Nuevo? EscrÃ­benos por WhatsApp al <strong>+52 556 220 8987</strong> con el nombre, el aÃ±o y el color que quieres, y te mandamos la vista previa antes de producir. TambiÃ©n puedes ver los diseÃ±os disponibles en nuestro <a href="tienda.html">catÃ¡logo</a> y apartar con tiempo, porque en diciembre los pedidos personalizados se saturan.</p>',NULL,NULL,1,'Taller Creativo EK','AÃ±o Nuevo','newyear,grapes,party',4,'15 de noviembre de 2025','2026-11-10T16:21:06.416','2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Articulo" ("id","titulo","slug","resumen","contenido","bloques","imagen","publicado","autor","categoria","keywords","minutos","fecha","creadoEn","actualizadoEn") VALUES ('1ac8d6d6-6b67-8bf9-2942-fa94db10e700','DecoraciÃ³n de DÃ­a de Muertos con MDF: calaveritas, catrinas y ofrenda','decoracion-dia-de-muertos-mdf-calaveritas','CÃ³mo armar una ofrenda con piezas de MDF: calaveritas, catrinas, papel picado rÃ­gido y letreros, con ideas para pintarlas en familia.','<p>El DÃ­a de Muertos es la fecha en la que mÃ¡s nos piden piezas decorativas en el taller, y tiene todo el sentido: es una celebraciÃ³n de casa, de familia y de recordar a quien ya no estÃ¡. El MDF funciona perfecto para esta temporada porque se puede cortar en siluetas muy detalladas â€”calaveritas, catrinas, papel picado rÃ­gido, letreros con nombresâ€” y se pinta con facilidad. Te compartimos cÃ³mo armar una ofrenda completa y cÃ³mo sacarle el mÃ¡ximo a tus piezas.</p>

<h2>La ofrenda: quÃ© no puede faltar</h2>
<p>La ofrenda tradicional tiene niveles y cada elemento tiene un significado. No hay una sola forma correcta de armarla, pero esta base nunca falla:</p>
<ul>
<li><strong>Agua:</strong> para calmar la sed del que llega despuÃ©s del camino largo.</li>
<li><strong>Sal y velas o veladoras:</strong> la sal purifica y la luz guÃ­a el regreso.</li>
<li><strong>CempasÃºchil:</strong> su color y su olor marcan el camino.</li>
<li><strong>Comida y bebida favoritas:</strong> lo que le gustaba a la persona recordada.</li>
<li><strong>Pan de muerto y calaveritas de azÃºcar:</strong> el toque dulce de la temporada.</li>
<li><strong>Foto de la persona:</strong> el centro emocional de todo el altar.</li>
<li><strong>Papel picado:</strong> representa el viento y le da movimiento a la ofrenda.</li>
</ul>
<p>AhÃ­ es donde entran las piezas de MDF: sustituyen o complementan el papel picado con algo que no se rompe con el viento ni se transparenta con la humedad, y que puedes volver a usar cada aÃ±o.</p>

<h2>Calaveritas y catrinas en MDF: dÃ³nde colocarlas</h2>
<p>Las calaveritas pequeÃ±as, de 10 a 15 cm, quedan perfectas intercaladas entre las veladoras o colgadas del borde de la mesa. Las catrinas grandes, de 40 cm o mÃ¡s, funcionan como pieza principal: una a cada lado de la foto o una sola al centro detrÃ¡s del altar. Los letreros con el nombre y la frase "en memoria de" se colocan al frente, en el nivel de abajo.</p>
<p>Si tu altar es de varios niveles, respeta una regla sencilla: piezas grandes atrÃ¡s y arriba, piezas pequeÃ±as adelante y abajo. AsÃ­ la ofrenda se ve ordenada y nada tapa la fotografÃ­a.</p>

<img src="https://loremflickr.com/900/900/dayofthedead%2Ccatrina%2Cskull?lock=571" data-hotlink="https://loremflickr.com/900/900/dayofthedead%2Ccatrina%2Cskull?lock=571" alt="Ofrenda de DÃ­a de Muertos con calaveritas y catrinas de MDF pintadas" loading="lazy" decoding="async" width="900" height="600" onerror="EK_imgSwap(this)">

<h2>CÃ³mo pintar tus calaveritas en casa</h2>
<p>Pintar las piezas en familia es de las mejores partes de la temporada, sobre todo si hay niÃ±os. Te dejamos el proceso que mejor resultado da:</p>
<ul>
<li><strong>Lija suave primero:</strong> una pasada de lija fina por los bordes deja la superficie lista para recibir la pintura.</li>
<li><strong>Base blanca o negra:</strong> dos capas delgadas cubren mejor que una gruesa y evitan que la pieza se hinche.</li>
<li><strong>Colores vivos encima:</strong> rosa mexicano, naranja, morado y turquesa son los clÃ¡sicos.</li>
<li><strong>Detalles finos al final:</strong> los contornos y las flores pequeÃ±as se hacen con pincel de punta fina o con marcador acrÃ­lico.</li>
<li><strong>Sellador:</strong> una capa de barniz mate o brillante protege el trabajo y facilita la limpieza.</li>
</ul>
<blockquote>Si vas a pintar con niÃ±os, prepara la mesa con periÃ³dico, un vaso de agua por persona y trapos hÃºmedos. La diferencia entre una tarde divertida y un reguero es la organizaciÃ³n previa.</blockquote>

<h2>Un altar que se guarda y se vuelve a armar</h2>
<p>Una ventaja enorme de las piezas de MDF es que se guardan planas y ocupan poquÃ­simo espacio. Al terminar la temporada, envuelve cada pieza en papel seda, mÃ©telas en una caja rÃ­gida y guÃ¡rdala en un lugar seco. El aÃ±o siguiente armas la ofrenda en la mitad del tiempo y con las mismas piezas en buen estado.</p>
<p>Si quieres un altar distinto cada aÃ±o, basta con cambiar dos o tres piezas: un letrero nuevo, una catrina de otro tamaÃ±o o un papel picado rÃ­gido con otro diseÃ±o. Con eso la ofrenda se siente renovada sin gastar de mÃ¡s.</p>
<p>Â¿Necesitas calaveritas, catrinas o un letrero con el nombre de tu familiar? EscrÃ­benos por WhatsApp al <strong>+52 556 220 8987</strong> y te cotizamos al momento, con opciÃ³n de piezas ya pintadas o en blanco para que las pintes en casa. TambiÃ©n puedes revisar los diseÃ±os de temporada en nuestro <a href="tienda.html">catÃ¡logo en lÃ­nea</a>.</p>',NULL,NULL,1,'Taller Creativo EK','DÃ­a de Muertos','dayofthedead,catrina,skull',5,'25 de octubre de 2025','2026-11-10T16:21:06.416','2026-11-10T16:21:06.416');

INSERT OR IGNORE INTO "Articulo" ("id","titulo","slug","resumen","contenido","bloques","imagen","publicado","autor","categoria","keywords","minutos","fecha","creadoEn","actualizadoEn") VALUES ('23e16a99-5eab-c9af-bf2c-1e0f3c933989','Osos de graduaciÃ³n para firmar: la guÃ­a completa para grupos escolares','osos-de-graduacion-para-firmar-guia-completa','CuÃ¡ntos osos necesitas, de quÃ© tamaÃ±o pedirlos, cÃ³mo organizar la firma el dÃ­a del evento y quÃ© personalizar. GuÃ­a prÃ¡ctica para escuelas y grupos.','<p>Cada generaciÃ³n busca un recuerdo que no se repita, y en los Ãºltimos aÃ±os el oso de graduaciÃ³n para firmar se volviÃ³ el favorito. La idea es simple y funciona: un oso rÃ­gido, cortado en MDF, que se va lleno de mensajes, firmas y dedicatorias de compaÃ±eros y maestros. Al final no es un adorno, es un objeto con la letra de todos los que estuvieron ahÃ­. AquÃ­ va la guÃ­a completa para pedirlos bien desde la primera vez.</p>

<h2>QuÃ© es un oso de graduaciÃ³n para firmar</h2>
<p>Es una figura de oso cortada en MDF, normalmente de 30 a 60 cm de alto, con la base pintada o impresa con el nombre del graduado, la generaciÃ³n, la escuela y el aÃ±o. La superficie lisa y clara es lo que permite firmarlo con marcador permanente o pluma de gel metÃ¡lica. Se entrega con un pin o llavero extra cuando aplica la promociÃ³n de temporada.</p>
<ul>
<li><strong>Material:</strong> MDF de 3 a 6 mm, lijado en los bordes para que se pueda tomar sin astillas.</li>
<li><strong>Acabado:</strong> base blanca o negra con el diseÃ±o impreso en DTF UV, que no se despinta al escribir encima.</li>
<li><strong>TamaÃ±os tÃ­picos:</strong> 30 cm para secundaria y primaria, 45 cm para bachillerato, 60 cm para universidad.</li>
<li><strong>Extras:</strong> base de madera para que se pare solo, cordÃ³n para colgarlo o llavero a juego.</li>
</ul>

<h2>CuÃ¡ntos osos necesitas</h2>
<p>Esta es la pregunta que mÃ¡s nos hacen y la respuesta depende de cÃ³mo se organiza el grupo. Lo mÃ¡s comÃºn es que cada graduado tenga su propio oso y que sus compaÃ±eros lo firmen durante el evento. Otra variante es un oso por grupo, que se firma entre todos y se queda en el salÃ³n de clases o en la direcciÃ³n de la escuela.</p>
<p>Cuenta asÃ­: nÃºmero de graduados, mÃ¡s dos o tres de reserva por si alguien se suma a Ãºltima hora o alguna pieza se maltrata en el evento. Si el grupo es de mÃ¡s de 40 personas, vale la pena dividir los pedidos por salÃ³n para que la entrega sea ordenada.</p>

<img src="https://loremflickr.com/900/900/graduation%2Cbear%2Cstudent?lock=610" data-hotlink="https://loremflickr.com/900/900/graduation%2Cbear%2Cstudent?lock=610" alt="Osos de graduaciÃ³n de MDF personalizados listos para firmar" loading="lazy" decoding="async" width="900" height="600" onerror="EK_imgSwap(this)">

<h2>QuÃ© poner en el oso: ideas de personalizaciÃ³n</h2>
<ul>
<li><strong>Nombre completo del graduado</strong> en la parte de abajo, con letra grande y legible.</li>
<li><strong>GeneraciÃ³n y aÃ±o:</strong> por ejemplo "GeneraciÃ³n 2023-2026".</li>
<li><strong>Nombre de la escuela o del plantel.</strong></li>
<li><strong>Carrera o especialidad,</strong> si es bachillerato tÃ©cnico o universidad.</li>
<li><strong>Frase corta:</strong> "Lo logramos", "Con todo mi cariÃ±o", "El esfuerzo valiÃ³ la pena".</li>
<li><strong>Color del birrete o del listÃ³n</strong> en el tono de la escuela.</li>
</ul>
<blockquote>Antes de mandar a producir, confirma la lista de nombres con la escuela. Un nombre mal escrito en 60 piezas es un problema que se evita con una sola revisiÃ³n.</blockquote>

<h2>CÃ³mo organizar la firma el dÃ­a del evento</h2>
<p>La logÃ­stica es lo que hace la diferencia entre una actividad bonita y un caos. Reparte los osos al inicio de la ceremonia social, no al final, y acomÃ³dalos en mesas por grupo. Deja marcadores suficientes â€”dos por mesa, de punta fina y permanenteâ€” y un letrero que explique quÃ© escribir: un mensaje corto, una firma y el aÃ±o.</p>
<ul>
<li>Pide a los maestros que firmen primero; asÃ­ se rompe el hielo y nadie se queda sin espacio.</li>
<li>Reserva una zona del oso solo para firmas: la cara y el diseÃ±o no se tocan.</li>
<li>Ten una caja o bolsa por graduado para guardar el oso al terminar.</li>
<li>Nombra a dos personas responsables de la entrega y el resguardo.</li>
</ul>

<h2>Tiempos de producciÃ³n y mayoreo</h2>
<p>En temporada de graduaciones â€”mayo, junio y julio, y de nuevo en noviembre y diciembreâ€” la producciÃ³n se llena. Nuestro tiempo estÃ¡ndar para un pedido personalizado es de 3 a 7 dÃ­as hÃ¡biles, pero en grupos de mÃ¡s de 30 piezas conviene apartar con dos o tres semanas de anticipaciÃ³n. Manejamos precio de mayoreo para escuelas, empresas y grupos grandes, y trabajamos con anticipo y saldo contra entrega.</p>
<p>Â¿Listo para cotizar los osos de tu generaciÃ³n? MÃ¡ndanos por WhatsApp al <strong>+52 556 220 8987</strong> la cantidad, el tamaÃ±o y la lista de nombres, y te enviamos la vista previa de diseÃ±o antes de producir. TambiÃ©n puedes ver modelos y acabados en nuestro <a href="tienda.html">catÃ¡logo en lÃ­nea</a> y combinarlo con llaveros o pines para el resto del grupo.</p>',NULL,NULL,1,'Taller Creativo EK','GraduaciÃ³n','graduation,bear,student',6,'12 de septiembre de 2025','2026-11-10T16:21:06.416','2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Articulo" ("id","titulo","slug","resumen","contenido","bloques","imagen","publicado","autor","categoria","keywords","minutos","fecha","creadoEn","actualizadoEn") VALUES ('049a9a77-ef76-cf51-09da-41b39644b41a','Ideas de recuerdos para bodas: cilindros con iniciales, nÃºmeros de mesa y mÃ¡s','ideas-recuerdos-para-bodas-cilindros-e-iniciales','Cilindros con iniciales, nÃºmeros de mesa, letreros y detalles que tus invitados se llevan a casa. CÃ³mo calcular cantidades, tiempos y presupuesto.','<p>Los recuerdos de boda cumplen una funciÃ³n muy especÃ­fica: que el invitado llegue a su casa y se acuerde de ustedes. Un detalle bien elegido se queda aÃ±os en una repisa; uno genÃ©rico termina en el cajÃ³n. En el taller hemos armado recuerdos para cientos de eventos y estas son las ideas que mejor funcionan, con nÃºmeros reales para que calcules sin sorpresas.</p>

<h2>Cilindros con iniciales: el clÃ¡sico que nunca falla</h2>
<p>El cilindro de MDF con las iniciales de los novios es el recuerdo mÃ¡s pedido por una razÃ³n sencilla: se ve elegante, se personaliza fÃ¡cil y sirve para algo. Puede ir como centro de mesa, como recuerdo individual o como base para una vela. Los acabados mÃ¡s solicitados son blanco mate con iniciales en dorado, negro con letras blancas y madera natural con vinil oscuro.</p>
<ul>
<li><strong>Una inicial por invitado:</strong> el recuerdo se siente hecho para esa persona.</li>
<li><strong>Las dos iniciales juntas:</strong> funciona mejor si el cilindro es un adorno y no un obsequio individual.</li>
<li><strong>Con fecha y lugar:</strong> agrega la fecha de la boda en letra pequeÃ±a al frente.</li>
<li><strong>Con vela o suculenta:</strong> se convierte en un detalle Ãºtil desde el primer dÃ­a.</li>
</ul>
<p>El detalle que marca la diferencia es la coherencia. Si tu paleta es blanco, verde salvia y dorado, pide los cilindros, los nÃºmeros de mesa y el letrero de bienvenida con exactamente los mismos tonos. Cuando todo el evento comparte el mismo lenguaje visual, hasta las fotografÃ­as se ven mÃ¡s profesionales, y no cuesta mÃ¡s caro: cuesta lo mismo bien coordinado que mal coordinado.</p>

<h2>NÃºmeros de mesa y letreros que ordenan el evento</h2>
<p>Los nÃºmeros de mesa en MDF son de esas cosas que nadie nota cuando estÃ¡n bien y todos notan cuando faltan. AdemÃ¡s de cumplir su funciÃ³n, ordenan la estÃ©tica del salÃ³n. Se hacen en series completas, del 1 al nÃºmero de mesas, con el mismo diseÃ±o que la invitaciÃ³n o el menÃº.</p>
<p>Complementa con un letrero de bienvenida grande, el seating chart con los nombres y las letras gigantes de las iniciales para el photo booth. Todo se corta en el mismo material y con la misma paleta, y eso hace que el evento se vea coherente en las fotos.</p>

<img src="https://loremflickr.com/900/900/wedding%2Cfavors%2Cdecoration?lock=662" data-hotlink="https://loremflickr.com/900/900/wedding%2Cfavors%2Cdecoration?lock=662" alt="Recuerdos de boda en MDF con cilindros, iniciales y nÃºmeros de mesa" loading="lazy" decoding="async" width="900" height="600" onerror="EK_imgSwap(this)">

<h2>Otros recuerdos que se van a casa con tus invitados</h2>
<ul>
<li><strong>Portavasos personalizados:</strong> Ãºtiles, econÃ³micos y se pueden hacer en serie grande.</li>
<li><strong>Llaveros con iniciales o con la fecha:</strong> el detalle mÃ¡s prÃ¡ctico para bodas numerosas.</li>
<li><strong>Cajitas para dulces:</strong> en MDF o acrÃ­lico, con el nombre de los novios en la tapa.</li>
<li><strong>Etiquetas para el recuerdo comestible:</strong> si regalan algo de comer o beber, la etiqueta personalizada hace toda la diferencia.</li>
<li><strong>Marcos de fotos pequeÃ±os:</strong> quedan perfectos para una foto instantÃ¡nea que el invitado se lleva en el momento.</li>
</ul>
<p>Un consejo de presupuesto: define primero el recuerdo principal y ajusta el resto alrededor de Ã©l. Un cilindro bien hecho vale mÃ¡s que cinco detalles distintos que nadie recuerda. Si el presupuesto es limitado, invierte en las piezas que se van a casa con el invitado y simplifica la decoraciÃ³n del salÃ³n.</p>

<h2>CÃ³mo calcular cantidades y tiempos</h2>
<p>La regla base para recuerdos individuales es contar entre el 85 y el 90 por ciento de los invitados confirmados: siempre hay quien no llega. Para piezas de decoraciÃ³n, en cambio, cuenta por mesa o por espacio, no por persona.</p>
<p>Sobre los tiempos: los personalizados tardan de 3 a 7 dÃ­as hÃ¡biles, y en temporada alta â€”mayo, junio, noviembre y diciembreâ€” conviene apartar con tres o cuatro semanas. Si el pedido es de mÃ¡s de 100 piezas, mejor cuatro semanas para poder revisar muestras y ajustar detalles sin prisas.</p>
<blockquote>Pide siempre una pieza de muestra antes de producir el total. Ver el cilindro terminado en tu paleta de colores evita sorpresas y es la mejor decisiÃ³n que puedes tomar en todo el proceso.</blockquote>

<p>Â¿EstÃ¡s armando los recuerdos de tu boda? EscrÃ­benos por WhatsApp al <strong>+52 556 220 8987</strong> con la fecha del evento, el nÃºmero de invitados y una foto de referencia del estilo que te gusta; te mandamos propuesta con precios de mayoreo. En nuestro <a href="tienda.html">catÃ¡logo en lÃ­nea</a> puedes ver acabados y combinar varios detalles del mismo diseÃ±o.</p>',NULL,NULL,1,'Taller Creativo EK','Bodas','wedding,favors,decoration',5,'20 de agosto de 2025','2026-11-10T16:21:06.416','2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Articulo" ("id","titulo","slug","resumen","contenido","bloques","imagen","publicado","autor","categoria","keywords","minutos","fecha","creadoEn","actualizadoEn") VALUES ('c9da6fdf-ba29-ee01-a29a-6034f8cf82c9','QuÃ© es el DTF UV y por quÃ© dura mÃ¡s que el vinil tradicional','que-es-el-dtf-uv-y-por-que-dura-mas','Explicamos sin tecnicismos quÃ© es la impresiÃ³n DTF UV, en quÃ© materiales se aplica y por quÃ© aguanta mÃ¡s lavadas y mÃ¡s sol que el vinil de siempre.','<p>Cuando un cliente nos pregunta por quÃ© su playera con vinil se empezÃ³ a despintar a los tres meses, la respuesta casi siempre es la misma: el material no era el adecuado para el uso que le dio. El DTF UV llegÃ³ a resolver justamente eso. AquÃ­ te explicamos quÃ© es, cÃ³mo funciona y en quÃ© casos conviene de verdad, sin rodeos tÃ©cnicos.</p>

<h2>QuÃ© es exactamente el DTF UV</h2>
<p>El DTF UV es una tÃ©cnica de impresiÃ³n en la que se deposita tinta sobre una pelÃ­cula especial y despuÃ©s se transfiere al material con calor y presiÃ³n. La diferencia estÃ¡ en la tinta: se cura con luz ultravioleta en el momento de la impresiÃ³n, no por evaporaciÃ³n. Eso hace que el diseÃ±o quede con un acabado flexible, brillante y muy resistente, con colores vivos desde la primera pasada.</p>
<ul>
<li><strong>ImpresiÃ³n:</strong> se imprime el diseÃ±o sobre la pelÃ­cula con tintas de curado UV.</li>
<li><strong>Transferencia:</strong> con plancha o prensa tÃ©rmica se aplica sobre la pieza, a temperatura y tiempo controlados.</li>
<li><strong>Acabado:</strong> el diseÃ±o queda integrado a la superficie, sin capas gruesas que se levanten en las orillas.</li>
</ul>
<p>En el taller la usamos para playeras, gorras, tazas, termos, madera, MDF, acrÃ­lico y algunos plÃ¡sticos rÃ­gidos. Es una tÃ©cnica muy versÃ¡til, sobre todo para pedidos con nombres, logos o fotografÃ­as.</p>

<h2>Por quÃ© dura mÃ¡s que el vinil tradicional</h2>
<p>El vinil es una pelÃ­cula que se pega encima del material. Con el uso, el lavado y el roce, esa pelÃ­cula se despega por las orillas, se cuartea o pierde color. El DTF UV, en cambio, se integra a la superficie y su tinta ya estÃ¡ curada, asÃ­ que soporta mucho mejor:</p>
<ul>
<li><strong>Lavados repetidos:</strong> resiste el ciclo de lavadora sin despegarse, siempre que se lave del revÃ©s.</li>
<li><strong>Sol y calor:</strong> no se amarillenta tan rÃ¡pido como el vinil econÃ³mico.</li>
<li><strong>Flexibilidad:</strong> se estira con la tela sin romperse en pedazos pequeÃ±os.</li>
<li><strong>Detalle fino:</strong> permite degradados, fotografÃ­as y letras pequeÃ±as que el vinil no logra.</li>
</ul>
<p>En pruebas de uso real, una playera con DTF UV bien aplicado aguanta decenas de lavados sin perder color ni despegarse, mientras que un vinil econÃ³mico empieza a mostrar las orillas levantadas a partir del dÃ©cimo lavado. La clave estÃ¡ en dos cosas: que la superficie estÃ© limpia y plana al momento de transferir, y que el lavado se haga del revÃ©s, sin secadora a temperatura alta.</p>

<img src="https://loremflickr.com/900/900/uvprinting%2Cdtf%2Ctshirt?lock=493" data-hotlink="https://loremflickr.com/900/900/uvprinting%2Cdtf%2Ctshirt?lock=493" alt="ImpresiÃ³n DTF UV aplicada sobre una prenda y una pieza de MDF" loading="lazy" decoding="async" width="900" height="600" onerror="EK_imgSwap(this)">

<h2>En quÃ© materiales se puede aplicar</h2>
<p>Esta es la parte que mÃ¡s sorprende a la gente: el DTF UV no es solo para tela. Funciona muy bien sobre superficies rÃ­gidas y lisas, y ahÃ­ es donde mÃ¡s partido le sacamos.</p>
<ul>
<li><strong>Textil:</strong> algodÃ³n, mezclilla, poliÃ©ster y mezclas. Es el uso mÃ¡s comÃºn.</li>
<li><strong>MDF y madera sellada:</strong> perfecto para letreros, recuerdos y piezas decorativas.</li>
<li><strong>AcrÃ­lico y plÃ¡sticos rÃ­gidos:</strong> ideal para llaveros y seÃ±alizaciÃ³n.</li>
<li><strong>Metal pintado:</strong> termos y cilindros con acabado previo.</li>
<li><strong>CerÃ¡mica:</strong> tazas y platos, con el cuidado de no lavarlos en lavavajillas a temperatura alta.</li>
</ul>
<blockquote>La regla de oro del DTF UV es la superficie: mientras mÃ¡s lisa y limpia estÃ© la pieza, mejor se ve y mÃ¡s dura el diseÃ±o. AhÃ­ estÃ¡ el 80 por ciento del resultado.</blockquote>

<h2>CuÃ¡ndo sÃ­ conviene el vinil</h2>
<p>Para ser justos: el vinil de corte sigue teniendo su lugar. Si el diseÃ±o es de uno o dos colores planos, si es texto sencillo o si necesitas una sola pieza para maÃ±ana, el vinil es rÃ¡pido y econÃ³mico. Para todo lo demÃ¡s â€”degradados, fotografÃ­as, pedidos grandes, prendas que se van a lavar muchoâ€” el DTF UV gana sin discusiÃ³n.</p>
<p>Para alargar la vida de cualquier impresiÃ³n, lava la prenda del revÃ©s con agua frÃ­a, evita la secadora a temperatura alta y no planches directamente sobre el diseÃ±o. Con esos tres hÃ¡bitos, la diferencia entre DTF UV y vinil se vuelve todavÃ­a mÃ¡s evidente con el paso de los meses.</p>
<p>En <strong>Taller Creativo EK</strong> tambiÃ©n hacemos maquila de DTF UV para otros negocios y talleres. Si tienes una marca de ropa, un equipo deportivo o un negocio de regalos, escrÃ­benos por WhatsApp al <strong>+52 556 220 8987</strong> y te pasamos precios por volumen y tiempos de entrega. Puedes ver ejemplos de trabajos terminados en nuestro <a href="tienda.html">catÃ¡logo</a>.</p>',NULL,NULL,1,'Taller Creativo EK','DTF UV','uvprinting,dtf,tshirt',4,'5 de agosto de 2025','2026-11-10T16:21:06.416','2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Articulo" ("id","titulo","slug","resumen","contenido","bloques","imagen","publicado","autor","categoria","keywords","minutos","fecha","creadoEn","actualizadoEn") VALUES ('a35245ae-e61f-6fb3-c973-6fec77977118','CÃ³mo elegir una taza o termo personalizado (cerÃ¡mica, mÃ¡gica, acero)','como-elegir-taza-o-termo-personalizado','CerÃ¡mica, mÃ¡gica o acero inoxidable: diferencias reales de uso, precio y resistencia para que elijas el regalo correcto sin equivocarte.','<p>La taza personalizada es el regalo mÃ¡s versÃ¡til que existe: sirve para cumpleaÃ±os, para el DÃ­a de las Madres, para un amigo secreto en la oficina, para agradecer a un cliente. El problema es que hay tantas opciones que la gente se pierde. AquÃ­ te explicamos las diferencias reales entre cerÃ¡mica, mÃ¡gica y acero inoxidable, para que elijas segÃºn el uso y no segÃºn el precio nada mÃ¡s.</p>

<h2>Taza de cerÃ¡mica: la opciÃ³n de siempre</h2>
<p>Es la clÃ¡sica de 11 onzas, la que aguanta el microondas y el lavavajillas. Si el regalo es para alguien que toma cafÃ© o tÃ© todos los dÃ­as en casa, esta es la elecciÃ³n. La impresiÃ³n en DTF UV sobre cerÃ¡mica queda con un color intenso y permanente si se cuida.</p>
<ul>
<li><strong>Ventajas:</strong> econÃ³mica, resistente al calor, se puede meter al microondas y al lavavajillas.</li>
<li><strong>Ideal para:</strong> regalos de oficina, DÃ­a de las Madres, DÃ­a del Padre, promociones de negocio.</li>
<li><strong>Ojo con:</strong> los golpes en el borde y los cambios bruscos de temperatura.</li>
</ul>

<h2>Taza mÃ¡gica: el efecto que nunca falla</h2>
<p>La taza mÃ¡gica cambia de color con el calor: en frÃ­o se ve negra o de un color sÃ³lido y, al servir la bebida caliente, aparece el diseÃ±o. Es el regalo que mÃ¡s reacciones provoca, sobre todo cuando la imagen es una foto de la familia, de la pareja o de una mascota.</p>
<p>Funciona con un recubrimiento termosensible, asÃ­ que el cuidado es un poco mÃ¡s delicado: se recomienda lavar a mano, con esponja suave, y no meterla al microondas. Si se cuida bien, el efecto dura muchÃ­simo. Es la opciÃ³n perfecta para sorprender, no para el uso rudo de todos los dÃ­as.</p>

<img src="https://loremflickr.com/900/900/custom%2Cmug%2Cthermos?lock=532" data-hotlink="https://loremflickr.com/900/900/custom%2Cmug%2Cthermos?lock=532" alt="Tazas de cerÃ¡mica y termo de acero inoxidable personalizados con DTF UV" loading="lazy" decoding="async" width="900" height="600" onerror="EK_imgSwap(this)">

<h2>Termo de acero inoxidable: para quien vive fuera de casa</h2>
<p>Si la persona pasa el dÃ­a fuera, trabaja en obra, viaja o va al gym, el termo de acero es la respuesta. Mantiene la temperatura por horas, no se rompe si se cae y el diseÃ±o resiste muchÃ­simo mÃ¡s que en cerÃ¡mica.</p>
<ul>
<li><strong>Ventajas:</strong> conserva frÃ­o o caliente varias horas, muy resistente, ideal para uso diario intenso.</li>
<li><strong>Ideal para:</strong> regalos de empresa, equipos de trabajo, choferes, deportistas, estudiantes forÃ¡neos.</li>
<li><strong>Ojo con:</strong> no va al microondas y conviene lavarlo a mano para no daÃ±ar el diseÃ±o.</li>
</ul>

<h2>CÃ³mo elegir en cuatro preguntas</h2>
<ul>
<li><strong>Â¿DÃ³nde lo va a usar?</strong> Casa y oficina: cerÃ¡mica. Fuera de casa todo el dÃ­a: acero.</li>
<li><strong>Â¿Quieres sorprender o dar algo prÃ¡ctico?</strong> Sorprender: mÃ¡gica. PrÃ¡ctico: cerÃ¡mica o acero.</li>
<li><strong>Â¿CuÃ¡nto tiempo quieres que dure el diseÃ±o?</strong> Para aÃ±os de uso rudo, el acero gana.</li>
<li><strong>Â¿CuÃ¡ntas piezas necesitas?</strong> Para pedidos grandes de empresa, la cerÃ¡mica blanca es la mÃ¡s rendidora.</li>
</ul>

<h3>Comparativa rÃ¡pida</h3>
<p>El resumen en una lÃ­nea: cerÃ¡mica para el cafÃ© de casa, mÃ¡gica para sorprender, acero para quien no para quieto. En precio, la cerÃ¡mica blanca es la mÃ¡s accesible por pieza, la mÃ¡gica va en medio y el termo de acero es la inversiÃ³n mÃ¡s alta, aunque tambiÃ©n la que mÃ¡s dura. En resistencia al uso diario el orden se invierte: acero primero, cerÃ¡mica despuÃ©s y mÃ¡gica al final.</p>
<p>Un detalle que casi nadie considera es el tipo de diseÃ±o. Las fotografÃ­as se ven espectaculares en las tazas mÃ¡gicas, los logos de una o dos tintas lucen mejor en cerÃ¡mica blanca y los nombres en letra grande quedan perfectos en el termo de acero. Si nos mandas tu diseÃ±o antes de pedir, te decimos en quÃ© modelo va a verse mejor.</p>
<blockquote>Un truco para regalos de empresa: elige un solo modelo para todos, pero personaliza cada pieza con el nombre de la persona. Se ve uniforme y cada quien siente que su regalo es Ãºnico.</blockquote>

<p>Â¿Ya sabes cuÃ¡l quieres? MÃ¡ndanos por WhatsApp al <strong>+52 556 220 8987</strong> la foto, el logo o el diseÃ±o que quieres imprimir, la cantidad de piezas y la fecha en que lo necesitas; te cotizamos al momento y te enviamos vista previa antes de producir. Tenemos precios de mayoreo para empresas y eventos, y puedes ver modelos y acabados en nuestro <a href="tienda.html">catÃ¡logo en lÃ­nea</a>.</p>',NULL,NULL,1,'Taller Creativo EK','Tazas y termos','custom,mug,thermos',4,'22 de julio de 2025','2026-11-10T16:21:06.416','2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Articulo" ("id","titulo","slug","resumen","contenido","bloques","imagen","publicado","autor","categoria","keywords","minutos","fecha","creadoEn","actualizadoEn") VALUES ('6a488fde-f6ad-9b38-5f0c-b359510406bd','CÃ³mo cuidar tus piezas de MDF para que duren aÃ±os','como-cuidar-tus-piezas-de-mdf','Limpieza, humedad, sol y almacenaje: los cuidados bÃ¡sicos que hacen que una pieza de MDF personalizada se vea como nueva temporada tras temporada.','<p>Una pieza de MDF bien cuidada dura aÃ±os. En serio: tenemos clientes que siguen sacando el mismo nacimiento que les hicimos hace cinco temporadas y se ve prÃ¡cticamente nuevo. La diferencia entre eso y una pieza maltratada casi nunca es la calidad del material, sino cuatro hÃ¡bitos sencillos de limpieza y guardado. AquÃ­ van, explicados.</p>

<h2>QuÃ© es el MDF y por quÃ© se comporta distinto a la madera</h2>
<p>El MDF es un tablero de fibras de madera prensadas con resina. Eso le da dos cualidades que lo hacen ideal para decoraciÃ³n: es muy estable â€”no se dobla ni se abre con los cambios de temperatura como la madera macizaâ€” y su superficie es perfectamente lisa, lo que permite cortes detallados e impresiones nÃ­tidas.</p>
<p>Su punto dÃ©bil es el mismo que su virtud: al ser fibra prensada, la humedad penetra por los bordes sin sellar y puede hincharlos. Por eso en el taller sellamos los cantos de las piezas que van a estar en contacto con ambientes hÃºmedos. Si tu pieza ya viene sellada, tienes la mitad del trabajo hecho.</p>

<h2>Limpieza: lo que sÃ­ y lo que no</h2>
<ul>
<li><strong>SÃ­:</strong> un trapo suave ligeramente hÃºmedo, con agua y una gota de jabÃ³n neutro.</li>
<li><strong>SÃ­:</strong> plumero o paÃ±o de microfibra para el polvo de todos los dÃ­as.</li>
<li><strong>No:</strong> trapos empapados, esponjas abrasivas ni fibras metÃ¡licas.</li>
<li><strong>No:</strong> alcohol, tiner, acetona ni limpiadores con amoniaco: opacan la impresiÃ³n.</li>
<li><strong>No:</strong> dejar la pieza remojando ni meterla a la lavadora.</li>
</ul>
<p>Si la pieza tiene acabado con DTF UV, puedes pasar el trapo hÃºmedo sin miedo, siempre con movimientos suaves y sin frotar fuerte sobre el diseÃ±o.</p>

<img src="https://loremflickr.com/900/900/mdf%2Cwoodcraft%2Cworkshop?lock=415" data-hotlink="https://loremflickr.com/900/900/mdf%2Cwoodcraft%2Cworkshop?lock=415" alt="Piezas decorativas de MDF personalizadas limpias y bien conservadas" loading="lazy" decoding="async" width="900" height="600" onerror="EK_imgSwap(this)">

<h2>Humedad, sol y calor: los tres enemigos</h2>
<p>De los tres, la humedad es el mÃ¡s daÃ±ino. Evita colocar tus piezas cerca de la ventana de la cocina, junto al Ã¡rea de la regadera o en paredes donde se note condensaciÃ³n. Si vives en zona costera o muy hÃºmeda, guarda las piezas de temporada con una bolsita de sÃ­lice dentro de la caja.</p>
<p>El sol directo no destruye el MDF, pero sÃ­ decolora la impresiÃ³n con el tiempo. Una pieza que recibe sol de frente todos los dÃ­as va a perder intensidad en el transcurso de un aÃ±o. MuÃ©vela unos centÃ­metros o colÃ³cala donde la luz llegue de forma indirecta.</p>
<p>El calor extremo tambiÃ©n importa: no dejes piezas de MDF dentro del coche en verano ni pegadas a un radiador o a un horno. El calor constante puede deformar el tablero delgado.</p>

<h2>CÃ³mo guardar tus piezas de temporada</h2>
<ul>
<li>EnvuÃ©lvelas individualmente en papel seda o plÃ¡stico burbuja.</li>
<li>GuÃ¡rdalas planas, nunca paradas ni recargadas contra una pared.</li>
<li>No pongas peso encima: es la causa nÃºmero uno de piezas deformadas.</li>
<li>Usa una caja rÃ­gida y un lugar seco, fresco y sin luz directa.</li>
<li>Etiqueta la caja con el contenido y la temporada.</li>
</ul>
<blockquote>Si tu pieza tiene partes desmontables, guarda cada una en una bolsita por separado. El aÃ±o siguiente vas a agradecer no tener que adivinar quÃ© tornillo va dÃ³nde.</blockquote>

<h2>Si la pieza se maltratÃ³, casi siempre se puede rescatar</h2>
<p>Un raspÃ³n en la pintura se retoca con acrÃ­lico del mismo tono y una capa de barniz. Un canto hinchado se lija con cuidado y se sella de nuevo. Una pieza que perdiÃ³ color por el sol se puede repintar o reimprimir. Y si el daÃ±o es mayor, muchas veces conviene mÃ¡s reemplazar solo esa pieza que todo el conjunto: en el taller cortamos piezas sueltas justamente para eso.</p>
<p>Â¿Necesitas reponer una pieza, sellar un canto o repintar tu decoraciÃ³n antes de la temporada? EscrÃ­benos por WhatsApp al <strong>+52 556 220 8987</strong> con una foto de la pieza y te decimos si se repara o conviene rehacerla. TambiÃ©n puedes pedir piezas nuevas y diseÃ±os actualizados en nuestro <a href="tienda.html">catÃ¡logo en lÃ­nea</a>.</p>',NULL,NULL,1,'Taller Creativo EK','MDF y cuidados','mdf,woodcraft,workshop',4,'10 de julio de 2025','2026-11-10T16:21:06.416','2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Banner" ("id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn") VALUES ('0cccfd7c-37fe-7361-bc24-8c701307f894','Celebra la graduaciÃ³n con algo Ãºnico','Osos de graduaciÃ³n para firmar. Al comprar 20 osos o mÃ¡s te regalamos 1 pin personalizado por cada oso.',NULL,'categoria.html?cat=graduacion','Ver GraduaciÃ³n','graduation,teddy,celebration','ðŸŽ“ Promo grupal',NULL,1,NULL,1,NULL,1,NULL,'azul',3,1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Banner" ("id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn") VALUES ('6097cdcd-c5e4-4835-dbe7-fbd2eb08fd2a','Personaliza tu botella y llÃ©vate un regalo','En la compra de una botella personalizada con DTF UV te llevas GRATIS un llavero de MDF personalizado.',NULL,'categoria.html?cat=personalizados','Ver Personalizados','bottle,custom,drink','ðŸŽ Regalo gratis',NULL,1,NULL,1,NULL,1,NULL,'rojo',4,1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Banner" ("id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn") VALUES ('a16a6aaf-f956-40ab-3270-a0f2967c2640','80 cilindros con las iniciales de los novios','Gracias a nuestra tÃ©cnica de DTF UV cada botella tiene un acabado duradero y elegante, perfecto como recuerdo para tus invitados.',NULL,'categoria.html?cat=bodas-eventos','Ver Bodas','wedding,bottle,table','ðŸ’ Bodas y eventos',NULL,1,NULL,1,NULL,1,NULL,'azul',5,1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Banner" ("id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn") VALUES ('67dd2d98-09f8-0246-377c-9e89aa2fe333','Paquetes de Amor y Amistad','Tres paquetes desde 230 pesos con caja decorada, detalles sorpresa y tarjeta. Listos para regalar.',NULL,'categoria.html?cat=amor-amistad','Ver Amor y Amistad','valentine,gift,romantic','ðŸ’˜ San ValentÃ­n',NULL,1,NULL,1,NULL,1,NULL,'rojo',6,1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Banner" ("id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn") VALUES ('c0ec0638-e8f8-07c1-f597-202f2b4b99ea','Arma tu ofrenda de DÃ­a de Muertos','Calaveritas, catrinas, papel picado en MDF y arreglos con cempasÃºchil que nunca se marchitan.',NULL,'categoria.html?cat=dia-muertos','Ver DÃ­a de Muertos','dayofthedead,catrina,altar','ðŸ’€ TradiciÃ³n',NULL,1,NULL,1,NULL,1,NULL,'azul',7,1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Banner" ("id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn") VALUES ('b68c0c99-c309-8091-cccf-611f01d94080','LÃ¡mparas LED con tu diseÃ±o','Luz cÃ¡lida o RGB, base de madera y grabado a lÃ¡ser. El regalo que todos quieren tener en su cuarto.',NULL,'categoria.html?cat=lamparas','Ver LÃ¡mparas','led,lamp,night','ðŸ’¡ LÃ¡mparas',NULL,1,NULL,1,NULL,1,NULL,'rojo',8,1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Banner" ("id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn") VALUES ('37e5f688-0c63-53bb-53cf-61369f0653e2','EnvÃ­o gratis desde $999','Precios de mayoreo para escuelas, empresas y eventos. Cotiza tu proyecto por WhatsApp en minutos.',NULL,'contacto.html','Cotizar por WhatsApp','gift,boxes,smallbusiness','ðŸšš EnvÃ­os a todo MÃ©xico',NULL,1,NULL,1,NULL,1,NULL,'azul',9,1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Banner" ("id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn") VALUES ('1b69f2bd-7b5f-afc1-d690-edfb30842450','Recibe el AÃ±o Nuevo con estilo y tradiciÃ³n','Porta uvas de MDF personalizado con DTF UV: diseÃ±o Ãºnico y acabado brillante para hacer de tu mesa un momento inolvidable.',NULL,'categoria.html?cat=ano-nuevo','Ver AÃ±o Nuevo','newyear,grapes,party','ðŸ‡ AÃ±o Nuevo 2025',NULL,1,NULL,1,NULL,1,NULL,'rojo',2,1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Banner" ("id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn") VALUES ('d9948ced-b967-4242-742e-ed6a77546034','Maquila de DTF UV para tu marca','Crea productos Ãºnicos para bodas, XV aÃ±os, graduaciones o eventos. ProducciÃ³n profesional desde 38x100 cm.','','categoria.html?cat=dtf-uv','Ver DTF UV','printing,uv,workshop','ðŸ–¨ï¸ Maquila',NULL,1,NULL,1,NULL,1,NULL,'rojo',1,1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Banner" ("id","titulo","subtitulo","imagen","enlace","boton","keywords","etiqueta","chip","chipMostrar","off","offMostrar","trust","trustMostrar","fuente","tema","orden","activo","creadoEn") VALUES ('12bef256-aa75-eab0-94e9-b8d4ff493d84','Llena tu hogar de espÃ­ritu navideÃ±o','Nacimientos, rampas navideÃ±as y figuras decorativas en diferentes estilos. Perfectas para tu hogar, tu negocio o para regalar.',NULL,'categoria.html?cat=navidad','Ver Navidad','christmas,decoration,cozy','ðŸŽ„ Navidad',NULL,1,NULL,1,'[{"icono":"e","texto":"not"},{"icono":"e","texto":"not"},{"icono":"e","texto":"not"}]',1,'sans','azul',0,1,'2026-11-10T16:21:06.416');
INSERT OR IGNORE INTO "Cupon" ("id","codigo","tipo","valor","minimo","texto","activo","usos","creadoEn") VALUES ('011dded8-950b-4814-851b-8f7bcddf2752','EK10','pct',10,0,'10% de descuento',1,0,'2026-11-10T16:21:05.427');
INSERT OR IGNORE INTO "Cupon" ("id","codigo","tipo","valor","minimo","texto","activo","usos","creadoEn") VALUES ('03e55484-aec9-4edd-8b54-a268fc39ebcc','EK200','monto',200,1500,'$200 de descuento en compras +$1,500',1,0,'2026-11-10T16:21:05.427');
INSERT OR IGNORE INTO "Cupon" ("id","codigo","tipo","valor","minimo","texto","activo","usos","creadoEn") VALUES ('38ff9164-2995-4d3a-8dc1-7c572b31f230','ENVIOGRATIS','envio',0,0,'EnvÃ­o gratis',1,0,'2026-11-10T16:21:05.427');
INSERT OR IGNORE INTO "Cupon" ("id","codigo","tipo","valor","minimo","texto","activo","usos","creadoEn") VALUES ('158cfb92-bdb3-47b1-9163-65ce9b5cbf17','MAYOREO5','pct',5,2500,'5% de mayoreo en compras +$2,500',1,0,'2026-11-10T16:21:05.427');
INSERT OR IGNORE INTO "Pagina" ("id","slug","nombre","bloques","actualizadoEn") VALUES ('036ca95a-75fb-4a72-bc80-dcb95bf8a3de','inicio','PÃ¡gina de inicio','[]','2026-12-09T19:49:33.244');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('9f9368a0-c487-40d2-ad92-09d96d9ff96b','favicon32','img/favicon/favicon-32x32.png');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('dafd70e2-1033-4dd8-9e87-368696ecd2f0','appleIcon','img/favicon/apple-touch-icon.png');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('7dda3192-f3c2-4b97-85c9-5b5f5e1a83a1','ogImagen','img/banner/og-taller-creativo-ek.jpg');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('9cbbbb04-c13d-40f8-82f7-7b8c12e3c743','mantenimiento','false');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('684d30d5-0ce3-451d-bb41-1b5dcf97c6c8','iva','0');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('b0c2ac69-096a-4cf6-8807-269759d55a9f','direccion','Ciudad de MÃ©xico, MÃ©xico Â· EnvÃ­os a todo el paÃ­s');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('cdc8c3f9-2bb0-4910-95f8-c69befe22471','horario','Lun a SÃ¡b Â· 9:00 a 19:00 h');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('c7dd4945-3e0e-4e5c-b2dd-cb86e5e587e0','facebook','https://www.facebook.com/Reqr2');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('aa67a307-62b6-4672-81d6-21d0a8b75115','instagram','https://www.instagram.com/tallercreativoek');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('f3ff9161-2c32-48e1-bc34-074d336a4906','moneda','MXN');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('fdc87292-fead-471f-a55a-debda9201de0','simbolo','$');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('f74a3724-07cc-4a24-bc35-68413adfe1c6','envio','120');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('6e504d80-4f53-47a9-929d-c4418834e0cd','envioGratisDesde','999');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('f0a1f3c4-9484-4fd1-9fe3-c39815ea53cd','mesesSinIntereses','3, 6 y 9 MSI con Mercado Pago (tarjetas participantes)');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('bac57adc-d9cd-4188-b8d5-439ecc896507','pagos','{"spei":{"banco":"BBVA","titular":"Taller Creativo EK","clabe":"","tarjeta":""},"metodos":[]}');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('b911c316-57bf-4f3f-b8d1-ac36aac53558','suspension','true');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('889db085-296f-4d09-bdb1-bb93000bc44d','talleres','["Ciudad de MÃ©xico","Ãrea metropolitana","ForÃ¡neo (paqueterÃ­a)"]');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('ed788819-0907-4a45-ab8d-2541782b3388','porPagina','24');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('893eb1f7-0df4-431b-a314-ac03e48ede36','modoImagenes','auto');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('0e8acc7c-2515-4a36-91bb-0fe771c67cd6','extImagenes','jpg');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('ee47e407-3cc0-4b8a-ab3c-b89f18593e23','hotlink','{"base":"https://loremflickr.com","respaldo":"https://placehold.co","respaldoColor":"DA1D2A/FFFFFF","kwDefault":"handmade,craft"}');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('543b0a04-a8c0-457a-8a20-5fbfd91664e4','particulas','true');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('9733b537-99d6-4cf5-9561-903950d52c4d','particulasMax','38');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('ced8e1e8-cad2-4bbd-985a-daea803bb5f5','aos','true');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('c42e7d21-5d8c-498b-88be-2df4e232cf44','animaciones','true');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('9799cb95-05f0-4cd6-ae6d-b3f2e0ab477a','url','https://tallercreativoek.com');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('9a6eee8b-1502-4d84-b75c-32ef75ab1b40','cinta','["ðŸŽ„ Navidad Â· Nov-Dic","ðŸšš EnvÃ­o gratis desde $999","ðŸŽ“ Promo graduaciÃ³n: 1 pin gratis por oso","ðŸŽ Botella personalizada + llavero GRATIS"]');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('678f7e32-4498-4b4c-b51b-f41543bb23b1','titulo','Taller Creativo EK Â· DecoraciÃ³n MDF, DTF UV y regalos personalizados');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('b412c656-6166-46be-9fc7-2388f5c6e171','cache','1.0.0');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('e9562d8f-19c3-4938-8f70-f3881c4ef7a1','beneficiosMostrar','true');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('e6b034ec-81e6-45e7-a77d-ee13f701f220','marca','Taller Creativo EK');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('50c119c5-1eba-4c71-b3db-c5536f27c46d','lema','Detalles personalizados que dejan huella');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('38e93200-d623-4f56-a24d-c934903970f4','descripcion','Taller de decoraciÃ³n en MDF, impresiÃ³n DTF UV y regalos personalizados. Navidad, AÃ±o Nuevo, graduaciÃ³n, bodas, amor y amistad y mÃ¡s.');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('b5a4bd08-9bd6-452c-94dd-ceeba862bdab','logo','img/logo/logo-taller-creativo-ek.png');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('1c53eb1e-1aec-4eab-ae0b-32d7499e4f36','favicon','img/favicon/favicon.ico');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('d899f3b2-9674-46bb-a1df-54e7b45458be','colores','{"rojo":"#DA1D2A","azul":"#244093"}');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('7da823b3-9eba-4125-9361-95090014381d','whatsapp','525562208987');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('2aa7bd22-1893-4183-91e4-bee33e3535b4','whatsappBonito','+52 556 220 8987');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('928fc90d-368f-48f1-958b-fb8c9d1c80b4','email','tallercreativoek@gmail.com');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('6eb56ea0-708e-4510-ab12-305c05dd3934','emailAlt','ADZAJU90MX@GMAIL.COM');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('b9eec78c-fc0e-46ae-be1f-bd08b6b2d1b6','beneficios','[]');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('1e5d2c37-ec12-48b5-84dd-00e9c1262c86','homeSecciones','{"tendencia":{"visible":true,"kicker":"Lo mÃ¡s vendido","titulo":"ArtÃ­culos en tendencia ðŸ”¥","subtitulo":"Los favoritos de nuestros clientes esta temporada. Agrega al carrito o pide tu personalizado por WhatsApp."},"dotd":{"visible":true,"kicker":"Solo por hoy","titulo":"Oferta del dÃ­a â°","subtitulo":""},"temporada":{"visible":true,"kicker":"Por temporada","titulo":"CategorÃ­as de temporada ðŸŽ‰","subtitulo":"Preparamos el taller para cada fecha del aÃ±o. Aparta con anticipaciÃ³n: los personalizados se agotan rÃ¡pido."},"ofertas":{"visible":true,"kicker":"Ahorra hoy","titulo":"Ofertas de la semana ðŸ’¥","subtitulo":"Precios rebajados por tiempo limitado. Mientras haya stock."},"categorias":{"visible":true,"kicker":"Explora el taller","titulo":"MÃ¡s categorÃ­as del catÃ¡logo","subtitulo":"MDF, DTF UV, textiles, lÃ¡mparas LED, bodas, hogar y todo lo que podemos personalizar para ti."},"resenas":{"visible":true,"kicker":"Opiniones reales","titulo":"Lo que dicen nuestros clientes â­","subtitulo":"Bodas, graduaciones, escuelas y regalos que ya estÃ¡n en manos de alguien feliz."},"blog":{"visible":true,"kicker":"Ideas y guÃ­as","titulo":"Del blog del taller ðŸ“","subtitulo":"Ideas para decorar, ideas para regalar y todo sobre DTF UV y MDF explicado fÃ¡cil."},"faq":{"visible":true,"kicker":"Antes de comprar","titulo":"Preguntas frecuentes","subtitulo":""},"contacto":{"visible":true,"kicker":"AtenciÃ³n personalizada","titulo":"Â¿Traes una idea? La hacemos realidad","subtitulo":""},"ideas":{"visible":true,"kicker":"","titulo":"","subtitulo":""}}');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('0c7c0986-0b44-4940-a805-4a875756a69d','impuestos','[]');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('8e19429c-7c62-4d62-89f4-76769c93ac41','envioGratisActivo','false');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('71072001-2099-4375-accd-bff2de3f0e90','msiActivo','false');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('5280c84f-ce45-4dbc-9a94-44c18493258d','loginDeshabilitado','true');
INSERT OR IGNORE INTO "Configuracion" ("id","clave","valor") VALUES ('0a6d7a42-e40a-4a75-b78d-bcb1d7c7e86b','faq','[{"p":"Â¿CÃ³mo hago un pedido?","r":"Elige tus artÃ­culos, agrÃ©galos al carrito y envÃ­a tu pedido por WhatsApp con un clic. AhÃ­ confirmamos diseÃ±o, pago y envÃ­o contigo."},{"p":"Â¿CuÃ¡nto tarda mi pedido?","r":"Los artÃ­culos en existencia salen en 24 a 48 h. Los personalizados y pedidos de mayoreo toman de 3 a 7 dÃ­as hÃ¡biles segÃºn cantidad."},{"p":"Â¿Hacen envÃ­os a todo MÃ©xico?","r":"SÃ­, enviamos por paqueterÃ­a a todo el paÃ­s. EnvÃ­o GRATIS en compras desde $999 y entregas personales en CDMX y Ã¡rea metropolitana."},{"p":"Â¿QuÃ© formas de pago aceptan?","r":"Transferencia SPEI, efectivo, y pagos con tarjeta por Mercado Pago o Clip. Para mayoreo podemos dar anticipo del 50%."},{"p":"Â¿Puedo personalizar cualquier diseÃ±o?","r":"Â¡Claro! Trabajamos con tu foto, logo, nombre o idea. MÃ¡ndanos la referencia por WhatsApp y te mandamos una vista previa antes de producir."},{"p":"Â¿Manejan precios de mayoreo?","r":"SÃ­, para escuelas, empresas, bodas y eventos. EscrÃ­benos por WhatsApp con la cantidad y te cotizamos en minutos."}]');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','5b3b6614-382a-6669-3138-cef00ec26d39');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','5b3b6614-382a-6669-3138-cef00ec26d39');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','5b3b6614-382a-6669-3138-cef00ec26d39');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','68b79d97-b3da-e770-b768-3b7caf2f8362');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','68b79d97-b3da-e770-b768-3b7caf2f8362');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','68b79d97-b3da-e770-b768-3b7caf2f8362');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','68b79d97-b3da-e770-b768-3b7caf2f8362');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','09c049ce-2019-2b2b-439f-89518bd22306');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','09c049ce-2019-2b2b-439f-89518bd22306');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','09c049ce-2019-2b2b-439f-89518bd22306');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','c6a5829e-2497-993a-329a-397ce96bdcb3');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','c6a5829e-2497-993a-329a-397ce96bdcb3');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','c6a5829e-2497-993a-329a-397ce96bdcb3');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','d49c99fa-c1a6-9607-1baf-a203ef386ce2');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','d49c99fa-c1a6-9607-1baf-a203ef386ce2');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','46fe854f-b50a-f722-3fe9-4f767060a6b4');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','46fe854f-b50a-f722-3fe9-4f767060a6b4');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','46fe854f-b50a-f722-3fe9-4f767060a6b4');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','fe487476-c499-7326-f518-8a2eec9cbdbd');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','fe487476-c499-7326-f518-8a2eec9cbdbd');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','fe487476-c499-7326-f518-8a2eec9cbdbd');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','9c6441f3-8b73-5fa1-54bf-6952d66a28a5');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','9c6441f3-8b73-5fa1-54bf-6952d66a28a5');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','9c6441f3-8b73-5fa1-54bf-6952d66a28a5');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','b6abf705-cd2b-e3fc-fb6d-4f130ed802d0');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('a23bb349-251c-0bf4-813f-1e6aaf7bf434','b6abf705-cd2b-e3fc-fb6d-4f130ed802d0');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','b6abf705-cd2b-e3fc-fb6d-4f130ed802d0');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','17fbec42-a1d2-d452-dc2c-abd45c1cdaa8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','17fbec42-a1d2-d452-dc2c-abd45c1cdaa8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','17fbec42-a1d2-d452-dc2c-abd45c1cdaa8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','2880686a-5cec-5542-016c-8663ce29b49f');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','2880686a-5cec-5542-016c-8663ce29b49f');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','2880686a-5cec-5542-016c-8663ce29b49f');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','7796ecb1-b7e0-93d6-2e3a-46b5f0dc2721');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','7796ecb1-b7e0-93d6-2e3a-46b5f0dc2721');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','7796ecb1-b7e0-93d6-2e3a-46b5f0dc2721');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','e614a2e4-692b-e428-6a78-e6aab442df43');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','e614a2e4-692b-e428-6a78-e6aab442df43');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','e614a2e4-692b-e428-6a78-e6aab442df43');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','ffded28d-2ce7-a7d1-7dc2-1eebfadd1153');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','ffded28d-2ce7-a7d1-7dc2-1eebfadd1153');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','ffded28d-2ce7-a7d1-7dc2-1eebfadd1153');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','ffded28d-2ce7-a7d1-7dc2-1eebfadd1153');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','5162bcd7-60e6-3b14-aa18-30095576c3c7');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','5162bcd7-60e6-3b14-aa18-30095576c3c7');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','5162bcd7-60e6-3b14-aa18-30095576c3c7');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','16516242-1080-7d41-1337-6408750c619d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('b492ac8b-1d40-7704-21ae-a707b14aef56','16516242-1080-7d41-1337-6408750c619d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','16516242-1080-7d41-1337-6408750c619d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','8cb4b793-87b5-9a5e-64a4-c5aba438999e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','8cb4b793-87b5-9a5e-64a4-c5aba438999e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','8cb4b793-87b5-9a5e-64a4-c5aba438999e');

INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('cd6fb560-09bf-b82d-f703-0b2eca559f12','66c75943-477c-fde5-a3a7-428cd5facba0');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','66c75943-477c-fde5-a3a7-428cd5facba0');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('cd6fb560-09bf-b82d-f703-0b2eca559f12','7dc867f8-972e-3c59-3cc6-53356f864bdf');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','7dc867f8-972e-3c59-3cc6-53356f864bdf');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('cd6fb560-09bf-b82d-f703-0b2eca559f12','fe23cda9-4af5-4de7-de60-22db01ebe1b3');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','fe23cda9-4af5-4de7-de60-22db01ebe1b3');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('cd6fb560-09bf-b82d-f703-0b2eca559f12','2ecf298e-1ecc-ece7-4dbc-6ccb1d201d0e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','2ecf298e-1ecc-ece7-4dbc-6ccb1d201d0e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','2ecf298e-1ecc-ece7-4dbc-6ccb1d201d0e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('cd6fb560-09bf-b82d-f703-0b2eca559f12','96f7fb9d-5cef-5540-02fd-bf2b2344e162');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','96f7fb9d-5cef-5540-02fd-bf2b2344e162');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','96f7fb9d-5cef-5540-02fd-bf2b2344e162');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('cd6fb560-09bf-b82d-f703-0b2eca559f12','c4122d23-7c79-96d8-6c48-50fb63439710');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','c4122d23-7c79-96d8-6c48-50fb63439710');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','c4122d23-7c79-96d8-6c48-50fb63439710');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','da067e4e-3b04-331b-26ad-0673a66f8cc8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','da067e4e-3b04-331b-26ad-0673a66f8cc8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','da067e4e-3b04-331b-26ad-0673a66f8cc8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','da067e4e-3b04-331b-26ad-0673a66f8cc8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','191d6e1b-3b11-1fe3-011a-e0857e3f38f1');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','191d6e1b-3b11-1fe3-011a-e0857e3f38f1');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','191d6e1b-3b11-1fe3-011a-e0857e3f38f1');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','0ad1083a-445c-20cc-0415-2ad6cc585128');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','0ad1083a-445c-20cc-0415-2ad6cc585128');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','0ad1083a-445c-20cc-0415-2ad6cc585128');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','036639dd-aab9-990d-a458-83f97af4adce');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','036639dd-aab9-990d-a458-83f97af4adce');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','036639dd-aab9-990d-a458-83f97af4adce');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','6b5a73c6-8a72-cae6-6df4-78685f4ab505');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','6b5a73c6-8a72-cae6-6df4-78685f4ab505');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','6b5a73c6-8a72-cae6-6df4-78685f4ab505');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','97a6efc3-6a30-f764-30c9-e0eec4d548ac');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','97a6efc3-6a30-f764-30c9-e0eec4d548ac');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','97a6efc3-6a30-f764-30c9-e0eec4d548ac');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','c3c22011-47a5-c7a1-a69b-4003f0245f03');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','c3c22011-47a5-c7a1-a69b-4003f0245f03');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','c3c22011-47a5-c7a1-a69b-4003f0245f03');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','24564e7a-36f6-a4a0-a6ca-ee02c8436f5f');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','24564e7a-36f6-a4a0-a6ca-ee02c8436f5f');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','24564e7a-36f6-a4a0-a6ca-ee02c8436f5f');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','2ded56ee-176b-46f4-788a-a5859b83b80f');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','2ded56ee-176b-46f4-788a-a5859b83b80f');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','2ded56ee-176b-46f4-788a-a5859b83b80f');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','bd8ad955-6bc1-e304-daf0-ccf1163aaa17');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','bd8ad955-6bc1-e304-daf0-ccf1163aaa17');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','bd8ad955-6bc1-e304-daf0-ccf1163aaa17');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','4258d140-6791-f6ee-2ad5-582fa16023bf');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','4258d140-6791-f6ee-2ad5-582fa16023bf');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','4258d140-6791-f6ee-2ad5-582fa16023bf');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','6de8c768-eaac-c0c7-145d-df951a1dc1e4');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','6de8c768-eaac-c0c7-145d-df951a1dc1e4');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','6de8c768-eaac-c0c7-145d-df951a1dc1e4');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','395789c8-a5a9-2933-51b7-d71645178fdc');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','395789c8-a5a9-2933-51b7-d71645178fdc');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','395789c8-a5a9-2933-51b7-d71645178fdc');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','395789c8-a5a9-2933-51b7-d71645178fdc');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','1579951a-f678-d1b6-bb45-2b8ce3c68744');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('a23bb349-251c-0bf4-813f-1e6aaf7bf434','1579951a-f678-d1b6-bb45-2b8ce3c68744');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','1579951a-f678-d1b6-bb45-2b8ce3c68744');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','758f2270-4483-bdc3-f41c-95f2ccee76e3');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','758f2270-4483-bdc3-f41c-95f2ccee76e3');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','758f2270-4483-bdc3-f41c-95f2ccee76e3');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','6aaef5d1-de9e-70ea-133d-7a8230c1d912');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','6aaef5d1-de9e-70ea-133d-7a8230c1d912');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','6aaef5d1-de9e-70ea-133d-7a8230c1d912');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','6aaef5d1-de9e-70ea-133d-7a8230c1d912');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','7ad04c8f-0c69-c6d6-3a7f-770126d83446');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','7ad04c8f-0c69-c6d6-3a7f-770126d83446');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','7ad04c8f-0c69-c6d6-3a7f-770126d83446');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','7ad04c8f-0c69-c6d6-3a7f-770126d83446');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','2351d498-f707-c126-d952-f9ebb83b92a8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','2351d498-f707-c126-d952-f9ebb83b92a8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','2351d498-f707-c126-d952-f9ebb83b92a8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','76b972bb-4a8d-f7d5-a698-969941f072d7');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','76b972bb-4a8d-f7d5-a698-969941f072d7');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','76b972bb-4a8d-f7d5-a698-969941f072d7');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','69d7bd11-a89a-c3b3-c615-0916d78f35a2');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','69d7bd11-a89a-c3b3-c615-0916d78f35a2');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','69d7bd11-a89a-c3b3-c615-0916d78f35a2');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','20ab686b-cd70-74a0-2067-2f8ca90a2232');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','20ab686b-cd70-74a0-2067-2f8ca90a2232');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','20ab686b-cd70-74a0-2067-2f8ca90a2232');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','20ab686b-cd70-74a0-2067-2f8ca90a2232');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','cd9a7b6c-98b3-a5be-e4fc-b4c017ca7aae');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','cd9a7b6c-98b3-a5be-e4fc-b4c017ca7aae');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','cd9a7b6c-98b3-a5be-e4fc-b4c017ca7aae');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','1d9ac773-58b1-86ef-c26e-9386247e125b');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','1d9ac773-58b1-86ef-c26e-9386247e125b');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','1d9ac773-58b1-86ef-c26e-9386247e125b');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','ae90def2-03fa-01d5-0a42-bcba0a9c742a');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','ae90def2-03fa-01d5-0a42-bcba0a9c742a');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','ae90def2-03fa-01d5-0a42-bcba0a9c742a');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','2cb4a312-6094-85d5-207b-e1fb592ef7a6');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','2cb4a312-6094-85d5-207b-e1fb592ef7a6');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','2cb4a312-6094-85d5-207b-e1fb592ef7a6');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','a995503f-7db8-703a-5800-2e1d8d2484aa');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','a995503f-7db8-703a-5800-2e1d8d2484aa');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','20a54169-ad98-b469-5d7a-88641b49a4de');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','20a54169-ad98-b469-5d7a-88641b49a4de');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','548fa467-93d8-6c19-b511-70581b47e0d0');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','548fa467-93d8-6c19-b511-70581b47e0d0');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','bd9725e5-ba49-65a3-bb4d-86a7ad85829d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','bd9725e5-ba49-65a3-bb4d-86a7ad85829d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','bd9725e5-ba49-65a3-bb4d-86a7ad85829d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','bd9725e5-ba49-65a3-bb4d-86a7ad85829d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','e18697ce-6282-1401-c6c5-475eaec2d94e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','e18697ce-6282-1401-c6c5-475eaec2d94e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','e18697ce-6282-1401-c6c5-475eaec2d94e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','31c5f21e-151e-a656-cea8-875f27f6e08a');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','31c5f21e-151e-a656-cea8-875f27f6e08a');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','7cee89ff-d91e-4a32-3d2b-9c245964be25');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','7cee89ff-d91e-4a32-3d2b-9c245964be25');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','7cee89ff-d91e-4a32-3d2b-9c245964be25');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','5c60ebc6-55d4-4b27-b436-4e40c11a4ab2');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','5c60ebc6-55d4-4b27-b436-4e40c11a4ab2');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','5c60ebc6-55d4-4b27-b436-4e40c11a4ab2');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','3a56ade2-3c02-c9ef-d516-c09b21aad6a8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','3a56ade2-3c02-c9ef-d516-c09b21aad6a8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','3a56ade2-3c02-c9ef-d516-c09b21aad6a8');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','7e96b484-644d-5a3d-2411-8eb02971081c');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','7e96b484-644d-5a3d-2411-8eb02971081c');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','7e96b484-644d-5a3d-2411-8eb02971081c');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','c3f18446-0a71-3fc7-fcbd-0e7a3048a4ad');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','c3f18446-0a71-3fc7-fcbd-0e7a3048a4ad');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','c3f18446-0a71-3fc7-fcbd-0e7a3048a4ad');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','a17a2532-173c-7b30-ee9c-1fa645b8619c');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','a17a2532-173c-7b30-ee9c-1fa645b8619c');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','a17a2532-173c-7b30-ee9c-1fa645b8619c');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','a17a2532-173c-7b30-ee9c-1fa645b8619c');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','46cb1495-6f22-9ba5-eea8-03f33987a70e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','46cb1495-6f22-9ba5-eea8-03f33987a70e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','2ab162b1-e576-9f8a-882d-ed03d535a5ab');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','2ab162b1-e576-9f8a-882d-ed03d535a5ab');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','2ab162b1-e576-9f8a-882d-ed03d535a5ab');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','7167f70f-7aa9-45a9-bb8a-2e8c09525eb5');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','7167f70f-7aa9-45a9-bb8a-2e8c09525eb5');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','7167f70f-7aa9-45a9-bb8a-2e8c09525eb5');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','905c3869-a79e-a4fc-793e-f758f6823f26');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','905c3869-a79e-a4fc-793e-f758f6823f26');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','905c3869-a79e-a4fc-793e-f758f6823f26');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','905c3869-a79e-a4fc-793e-f758f6823f26');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','96df0ca9-ca2e-c04f-b27d-0694ce2a6cf0');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','96df0ca9-ca2e-c04f-b27d-0694ce2a6cf0');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','96df0ca9-ca2e-c04f-b27d-0694ce2a6cf0');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','e5b4b86d-60db-977d-43cd-9ffb7c715cbb');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','e5b4b86d-60db-977d-43cd-9ffb7c715cbb');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','e5b4b86d-60db-977d-43cd-9ffb7c715cbb');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('b492ac8b-1d40-7704-21ae-a707b14aef56','1b6717fd-d55f-7ceb-0d97-e311a7cd056a');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','1b6717fd-d55f-7ceb-0d97-e311a7cd056a');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','1b6717fd-d55f-7ceb-0d97-e311a7cd056a');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','1b6717fd-d55f-7ceb-0d97-e311a7cd056a');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('b492ac8b-1d40-7704-21ae-a707b14aef56','86d889df-08bc-dfc0-8c2d-4af0056ca521');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','86d889df-08bc-dfc0-8c2d-4af0056ca521');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','86d889df-08bc-dfc0-8c2d-4af0056ca521');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('b492ac8b-1d40-7704-21ae-a707b14aef56','fd34833c-ea03-3778-e527-38f316fd368b');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','fd34833c-ea03-3778-e527-38f316fd368b');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','fd34833c-ea03-3778-e527-38f316fd368b');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','fd34833c-ea03-3778-e527-38f316fd368b');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','8d8dad57-e5a3-8af1-8275-0a3ac9a5b86d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','8d8dad57-e5a3-8af1-8275-0a3ac9a5b86d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','8d8dad57-e5a3-8af1-8275-0a3ac9a5b86d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','660dedaa-d6eb-26dc-b183-332e14aa1245');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','660dedaa-d6eb-26dc-b183-332e14aa1245');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','660dedaa-d6eb-26dc-b183-332e14aa1245');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','660dedaa-d6eb-26dc-b183-332e14aa1245');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','e368dc38-d2d5-35bc-ac8e-19f1db03ccf1');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','e368dc38-d2d5-35bc-ac8e-19f1db03ccf1');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','e368dc38-d2d5-35bc-ac8e-19f1db03ccf1');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','4dcef689-0103-3316-b225-902ed6602b68');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','4dcef689-0103-3316-b225-902ed6602b68');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','4dcef689-0103-3316-b225-902ed6602b68');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','2501e662-bc08-b21d-47b7-c508f12c7a40');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','2501e662-bc08-b21d-47b7-c508f12c7a40');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','2501e662-bc08-b21d-47b7-c508f12c7a40');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','2501e662-bc08-b21d-47b7-c508f12c7a40');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('b492ac8b-1d40-7704-21ae-a707b14aef56','c106deb3-936d-db47-cd88-f74ca4f09f5c');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','c106deb3-936d-db47-cd88-f74ca4f09f5c');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','c106deb3-936d-db47-cd88-f74ca4f09f5c');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','75cd9e96-7d78-7c12-c7d6-0b022fad9781');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','75cd9e96-7d78-7c12-c7d6-0b022fad9781');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','75cd9e96-7d78-7c12-c7d6-0b022fad9781');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','75cd9e96-7d78-7c12-c7d6-0b022fad9781');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','417f77cb-1c88-2022-6c65-2d6427f4b273');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','417f77cb-1c88-2022-6c65-2d6427f4b273');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','417f77cb-1c88-2022-6c65-2d6427f4b273');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','dbbae258-b317-2946-ad22-2b24b90d4934');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','dbbae258-b317-2946-ad22-2b24b90d4934');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','dbbae258-b317-2946-ad22-2b24b90d4934');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','65cc676c-36bf-0872-a38f-4d941aad1f34');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','65cc676c-36bf-0872-a38f-4d941aad1f34');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','65cc676c-36bf-0872-a38f-4d941aad1f34');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','a3f08199-7bbe-6a8d-ed39-784557bdbd22');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','a3f08199-7bbe-6a8d-ed39-784557bdbd22');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','a3f08199-7bbe-6a8d-ed39-784557bdbd22');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','8b484713-d131-8d6b-ad33-213853e1bf10');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','8b484713-d131-8d6b-ad33-213853e1bf10');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','8b484713-d131-8d6b-ad33-213853e1bf10');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','583cc4fb-5d8d-edad-a574-7e320ecee698');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','583cc4fb-5d8d-edad-a574-7e320ecee698');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','583cc4fb-5d8d-edad-a574-7e320ecee698');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','e1f9c279-7ea4-421a-0b68-df6ce9be1408');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','e1f9c279-7ea4-421a-0b68-df6ce9be1408');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','e1f9c279-7ea4-421a-0b68-df6ce9be1408');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','11dafb09-f874-29dd-2511-57d9a2f1b855');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','11dafb09-f874-29dd-2511-57d9a2f1b855');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','11dafb09-f874-29dd-2511-57d9a2f1b855');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','e8c5c55f-83a5-0d40-501c-77df65edbf0d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','e8c5c55f-83a5-0d40-501c-77df65edbf0d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','e8c5c55f-83a5-0d40-501c-77df65edbf0d');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','4bf43ba7-57ce-e219-a05b-2ad580ff86ea');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','4bf43ba7-57ce-e219-a05b-2ad580ff86ea');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','4bf43ba7-57ce-e219-a05b-2ad580ff86ea');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','acc93800-c574-fde8-9e91-6d06faf2d33b');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('a23bb349-251c-0bf4-813f-1e6aaf7bf434','acc93800-c574-fde8-9e91-6d06faf2d33b');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','acc93800-c574-fde8-9e91-6d06faf2d33b');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','cef30213-a6e2-6137-f5e9-ffce952c8beb');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','cef30213-a6e2-6137-f5e9-ffce952c8beb');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','cef30213-a6e2-6137-f5e9-ffce952c8beb');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','5cb8f5d6-2b03-d372-6696-b4033b0034da');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','5cb8f5d6-2b03-d372-6696-b4033b0034da');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','5cb8f5d6-2b03-d372-6696-b4033b0034da');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('668207e0-b9b8-fa02-5a30-764efce4fdd8','c2ab795c-11d6-5066-4f99-5af5bf3235bf');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','c2ab795c-11d6-5066-4f99-5af5bf3235bf');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','c2ab795c-11d6-5066-4f99-5af5bf3235bf');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','c2ab795c-11d6-5066-4f99-5af5bf3235bf');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('668207e0-b9b8-fa02-5a30-764efce4fdd8','2367b63f-44c2-f8e5-9a02-dcdd1fbb82c6');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','2367b63f-44c2-f8e5-9a02-dcdd1fbb82c6');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','2367b63f-44c2-f8e5-9a02-dcdd1fbb82c6');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','2367b63f-44c2-f8e5-9a02-dcdd1fbb82c6');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('ddf42a21-19ab-1b2d-f52d-553c1a960ea5','55472228-fb9c-6f99-f854-ee15fa8b1c92');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','55472228-fb9c-6f99-f854-ee15fa8b1c92');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','55472228-fb9c-6f99-f854-ee15fa8b1c92');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','55472228-fb9c-6f99-f854-ee15fa8b1c92');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('ddf42a21-19ab-1b2d-f52d-553c1a960ea5','38833972-d608-316b-c027-eef862291c82');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','38833972-d608-316b-c027-eef862291c82');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','38833972-d608-316b-c027-eef862291c82');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','38833972-d608-316b-c027-eef862291c82');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('a0a0691f-e938-1c1f-c5f0-9ea46d76d87b','5084238d-56c2-32b1-02a2-c911e63df792');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','5084238d-56c2-32b1-02a2-c911e63df792');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','5084238d-56c2-32b1-02a2-c911e63df792');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','5084238d-56c2-32b1-02a2-c911e63df792');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('a0a0691f-e938-1c1f-c5f0-9ea46d76d87b','8a8b354e-7504-d3b9-c30e-9d7365cba36e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','8a8b354e-7504-d3b9-c30e-9d7365cba36e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','8a8b354e-7504-d3b9-c30e-9d7365cba36e');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('2cdc3efe-cbb4-5aff-9f95-67e193d5c658','a68c4085-d810-3c2f-575a-0e2d5768f464');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','a68c4085-d810-3c2f-575a-0e2d5768f464');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','a68c4085-d810-3c2f-575a-0e2d5768f464');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c364c0c-2fa8-6cf8-3316-c9ec0d866ce2','6d79b3d7-8eae-3636-9dd5-02ea3abbbcb9');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('a23bb349-251c-0bf4-813f-1e6aaf7bf434','6d79b3d7-8eae-3636-9dd5-02ea3abbbcb9');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','6d79b3d7-8eae-3636-9dd5-02ea3abbbcb9');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','1944b4b4-f2be-916a-805b-a0de85a4f1da');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('a0a0691f-e938-1c1f-c5f0-9ea46d76d87b','1944b4b4-f2be-916a-805b-a0de85a4f1da');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('ddf42a21-19ab-1b2d-f52d-553c1a960ea5','1944b4b4-f2be-916a-805b-a0de85a4f1da');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','1944b4b4-f2be-916a-805b-a0de85a4f1da');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','1944b4b4-f2be-916a-805b-a0de85a4f1da');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','9476ead9-6b0a-4af8-a184-f3bcf4f57102');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','9476ead9-6b0a-4af8-a184-f3bcf4f57102');
INSERT OR IGNORE INTO "_CategoriaToProducto" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','9476ead9-6b0a-4af8-a184-f3bcf4f57102');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('5b3b6614-382a-6669-3138-cef00ec26d39','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('5b3b6614-382a-6669-3138-cef00ec26d39','91c72131-d5b0-b2c0-9eb7-2c84f5e8d561');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('68b79d97-b3da-e770-b768-3b7caf2f8362','94b80df0-f154-5131-0b1a-d3784cdfe2a7');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('09c049ce-2019-2b2b-439f-89518bd22306','94b80df0-f154-5131-0b1a-d3784cdfe2a7');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('09c049ce-2019-2b2b-439f-89518bd22306','17e3f4e6-bef2-2697-bd20-770ad43af520');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('739f55bd-7452-876a-fc80-b98daa098489','533bda81-43f0-2845-cedd-ff447f0bbfd9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('739f55bd-7452-876a-fc80-b98daa098489','10a07a61-1383-b3db-12ea-e5ef91a15d37');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c6a5829e-2497-993a-329a-397ce96bdcb3','91c72131-d5b0-b2c0-9eb7-2c84f5e8d561');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('d49c99fa-c1a6-9607-1baf-a203ef386ce2','218d9cd3-ea7e-2561-24dc-8f68910c9988');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('46fe854f-b50a-f722-3fe9-4f767060a6b4','218d9cd3-ea7e-2561-24dc-8f68910c9988');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('fe487476-c499-7326-f518-8a2eec9cbdbd','91c72131-d5b0-b2c0-9eb7-2c84f5e8d561');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('9c6441f3-8b73-5fa1-54bf-6952d66a28a5','54dd44b6-3665-78e4-0d3a-ea7e4eb9dcd1');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('b6abf705-cd2b-e3fc-fb6d-4f130ed802d0','0c9ededc-dba3-3539-f9e0-aedc634e3ec8');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('17fbec42-a1d2-d452-dc2c-abd45c1cdaa8','17e3f4e6-bef2-2697-bd20-770ad43af520');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2880686a-5cec-5542-016c-8663ce29b49f','91c72131-d5b0-b2c0-9eb7-2c84f5e8d561');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2880686a-5cec-5542-016c-8663ce29b49f','533bda81-43f0-2845-cedd-ff447f0bbfd9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('7796ecb1-b7e0-93d6-2e3a-46b5f0dc2721','ed41025a-89c9-dfcf-bc3e-1910a77dff27');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('e614a2e4-692b-e428-6a78-e6aab442df43','fd807707-2867-3aff-af3e-7097dcb56f05');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('d95a196b-4a4f-1514-dab0-4dd451823ffb','533bda81-43f0-2845-cedd-ff447f0bbfd9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('ffded28d-2ce7-a7d1-7dc2-1eebfadd1153','533bda81-43f0-2845-cedd-ff447f0bbfd9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('5162bcd7-60e6-3b14-aa18-30095576c3c7','10a07a61-1383-b3db-12ea-e5ef91a15d37');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('16516242-1080-7d41-1337-6408750c619d','10a07a61-1383-b3db-12ea-e5ef91a15d37');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('16516242-1080-7d41-1337-6408750c619d','baf2bb75-23ed-1bdc-e49c-ff20b4701426');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('8cb4b793-87b5-9a5e-64a4-c5aba438999e','c7c2d275-b9ef-d9a5-872d-10b79513d702');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('66c75943-477c-fde5-a3a7-428cd5facba0','b506caf1-5b38-0baf-eb5a-24e064b6c27e');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('7dc867f8-972e-3c59-3cc6-53356f864bdf','b506caf1-5b38-0baf-eb5a-24e064b6c27e');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('fe23cda9-4af5-4de7-de60-22db01ebe1b3','b506caf1-5b38-0baf-eb5a-24e064b6c27e');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2ecf298e-1ecc-ece7-4dbc-6ccb1d201d0e','b506caf1-5b38-0baf-eb5a-24e064b6c27e');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2ecf298e-1ecc-ece7-4dbc-6ccb1d201d0e','fa4d23bd-ad53-5d52-78e1-b717775b2640');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('96f7fb9d-5cef-5540-02fd-bf2b2344e162','b506caf1-5b38-0baf-eb5a-24e064b6c27e');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c4122d23-7c79-96d8-6c48-50fb63439710','b506caf1-5b38-0baf-eb5a-24e064b6c27e');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c4122d23-7c79-96d8-6c48-50fb63439710','48b0cbc1-ef25-73fd-8bfc-ef66de743ba4');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('da067e4e-3b04-331b-26ad-0673a66f8cc8','ef4c09a1-00b2-e4bd-d6df-a8618a122fc5');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('191d6e1b-3b11-1fe3-011a-e0857e3f38f1','fa4d23bd-ad53-5d52-78e1-b717775b2640');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('191d6e1b-3b11-1fe3-011a-e0857e3f38f1','ef4c09a1-00b2-e4bd-d6df-a8618a122fc5');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('191d6e1b-3b11-1fe3-011a-e0857e3f38f1','901a0135-2d5f-c221-c6a8-f63e71474881');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('0ad1083a-445c-20cc-0415-2ad6cc585128','901a0135-2d5f-c221-c6a8-f63e71474881');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('036639dd-aab9-990d-a458-83f97af4adce','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('036639dd-aab9-990d-a458-83f97af4adce','901a0135-2d5f-c221-c6a8-f63e71474881');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('6b5a73c6-8a72-cae6-6df4-78685f4ab505','68d02ced-f842-aee2-8040-63c7d815cfef');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('6b5a73c6-8a72-cae6-6df4-78685f4ab505','901a0135-2d5f-c221-c6a8-f63e71474881');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('97a6efc3-6a30-f764-30c9-e0eec4d548ac','ef4c09a1-00b2-e4bd-d6df-a8618a122fc5');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('97a6efc3-6a30-f764-30c9-e0eec4d548ac','68d02ced-f842-aee2-8040-63c7d815cfef');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c3c22011-47a5-c7a1-a69b-4003f0245f03','901a0135-2d5f-c221-c6a8-f63e71474881');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('24564e7a-36f6-a4a0-a6ca-ee02c8436f5f','533bda81-43f0-2845-cedd-ff447f0bbfd9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('24564e7a-36f6-a4a0-a6ca-ee02c8436f5f','094058d3-a350-417b-36e3-34c9d9b40e1f');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2ded56ee-176b-46f4-788a-a5859b83b80f','094058d3-a350-417b-36e3-34c9d9b40e1f');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('bd8ad955-6bc1-e304-daf0-ccf1163aaa17','094058d3-a350-417b-36e3-34c9d9b40e1f');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('4258d140-6791-f6ee-2ad5-582fa16023bf','54dd44b6-3665-78e4-0d3a-ea7e4eb9dcd1');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('6de8c768-eaac-c0c7-145d-df951a1dc1e4','533bda81-43f0-2845-cedd-ff447f0bbfd9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('6de8c768-eaac-c0c7-145d-df951a1dc1e4','f7a7d524-0cb8-d03b-8792-d48f87157977');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('395789c8-a5a9-2933-51b7-d71645178fdc','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('395789c8-a5a9-2933-51b7-d71645178fdc','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('1579951a-f678-d1b6-bb45-2b8ce3c68744','0c9ededc-dba3-3539-f9e0-aedc634e3ec8');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('758f2270-4483-bdc3-f41c-95f2ccee76e3','4d565b40-79d1-23c9-57ab-ea6f2f732140');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('6aaef5d1-de9e-70ea-133d-7a8230c1d912','fa3862c4-6c65-fdfb-108a-125828d96931');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('6aaef5d1-de9e-70ea-133d-7a8230c1d912','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('6aaef5d1-de9e-70ea-133d-7a8230c1d912','1ac2f5f9-bf54-521e-61c0-2a2155c10b62');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('7ad04c8f-0c69-c6d6-3a7f-770126d83446','fa3862c4-6c65-fdfb-108a-125828d96931');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('7ad04c8f-0c69-c6d6-3a7f-770126d83446','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('7ad04c8f-0c69-c6d6-3a7f-770126d83446','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2351d498-f707-c126-d952-f9ebb83b92a8','d7cee28b-1f26-19ad-03f6-9af3bb2f37b9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2351d498-f707-c126-d952-f9ebb83b92a8','34839835-4264-c0cf-82e6-cf5472147fa9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('76b972bb-4a8d-f7d5-a698-969941f072d7','d7cee28b-1f26-19ad-03f6-9af3bb2f37b9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('76b972bb-4a8d-f7d5-a698-969941f072d7','34839835-4264-c0cf-82e6-cf5472147fa9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('69d7bd11-a89a-c3b3-c615-0916d78f35a2','d7cee28b-1f26-19ad-03f6-9af3bb2f37b9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('69d7bd11-a89a-c3b3-c615-0916d78f35a2','34839835-4264-c0cf-82e6-cf5472147fa9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('20ab686b-cd70-74a0-2067-2f8ca90a2232','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('20ab686b-cd70-74a0-2067-2f8ca90a2232','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('20ab686b-cd70-74a0-2067-2f8ca90a2232','c76a33c4-58ba-7ff3-45ae-fef5b3ca2999');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('cd9a7b6c-98b3-a5be-e4fc-b4c017ca7aae','34839835-4264-c0cf-82e6-cf5472147fa9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('1d9ac773-58b1-86ef-c26e-9386247e125b','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('ae90def2-03fa-01d5-0a42-bcba0a9c742a','17b58f46-421f-3570-89e7-909329a6ca8f');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2cb4a312-6094-85d5-207b-e1fb592ef7a6','d7cee28b-1f26-19ad-03f6-9af3bb2f37b9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2cb4a312-6094-85d5-207b-e1fb592ef7a6','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2cb4a312-6094-85d5-207b-e1fb592ef7a6','c76a33c4-58ba-7ff3-45ae-fef5b3ca2999');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('a995503f-7db8-703a-5800-2e1d8d2484aa','24ca06b1-4efd-445b-18f3-794d7df45f92');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('20a54169-ad98-b469-5d7a-88641b49a4de','24ca06b1-4efd-445b-18f3-794d7df45f92');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('20a54169-ad98-b469-5d7a-88641b49a4de','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('548fa467-93d8-6c19-b511-70581b47e0d0','24ca06b1-4efd-445b-18f3-794d7df45f92');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('bd9725e5-ba49-65a3-bb4d-86a7ad85829d','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('bd9725e5-ba49-65a3-bb4d-86a7ad85829d','1ac2f5f9-bf54-521e-61c0-2a2155c10b62');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('e18697ce-6282-1401-c6c5-475eaec2d94e','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('e18697ce-6282-1401-c6c5-475eaec2d94e','1ac2f5f9-bf54-521e-61c0-2a2155c10b62');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('31c5f21e-151e-a656-cea8-875f27f6e08a','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('31c5f21e-151e-a656-cea8-875f27f6e08a','1ac2f5f9-bf54-521e-61c0-2a2155c10b62');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('7cee89ff-d91e-4a32-3d2b-9c245964be25','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('7cee89ff-d91e-4a32-3d2b-9c245964be25','1ac2f5f9-bf54-521e-61c0-2a2155c10b62');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('5c60ebc6-55d4-4b27-b436-4e40c11a4ab2','e13c9d78-c38e-3579-9358-db98ee5adbeb');

INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('5c60ebc6-55d4-4b27-b436-4e40c11a4ab2','1ac2f5f9-bf54-521e-61c0-2a2155c10b62');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('3a56ade2-3c02-c9ef-d516-c09b21aad6a8','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('3a56ade2-3c02-c9ef-d516-c09b21aad6a8','199a4cfe-cd54-d33a-db0c-d29e2a06749c');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('7e96b484-644d-5a3d-2411-8eb02971081c','21190117-1230-77d2-f2ef-543a0953a0fb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c3f18446-0a71-3fc7-fcbd-0e7a3048a4ad','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c3f18446-0a71-3fc7-fcbd-0e7a3048a4ad','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('a17a2532-173c-7b30-ee9c-1fa645b8619c','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('a17a2532-173c-7b30-ee9c-1fa645b8619c','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('46cb1495-6f22-9ba5-eea8-03f33987a70e','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('46cb1495-6f22-9ba5-eea8-03f33987a70e','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2ab162b1-e576-9f8a-882d-ed03d535a5ab','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2ab162b1-e576-9f8a-882d-ed03d535a5ab','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('7167f70f-7aa9-45a9-bb8a-2e8c09525eb5','4e28e9ac-96e9-013a-99cc-c48a738d904b');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('905c3869-a79e-a4fc-793e-f758f6823f26','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('905c3869-a79e-a4fc-793e-f758f6823f26','4c5af31a-9fe1-b548-db8f-3ac77ed7bfe6');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('96df0ca9-ca2e-c04f-b27d-0694ce2a6cf0','4c5af31a-9fe1-b548-db8f-3ac77ed7bfe6');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('e5b4b86d-60db-977d-43cd-9ffb7c715cbb','c0a6717e-1d74-9c84-3bda-0cde01284957');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('1b6717fd-d55f-7ceb-0d97-e311a7cd056a','baf2bb75-23ed-1bdc-e49c-ff20b4701426');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('86d889df-08bc-dfc0-8c2d-4af0056ca521','baf2bb75-23ed-1bdc-e49c-ff20b4701426');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('fd34833c-ea03-3778-e527-38f316fd368b','baf2bb75-23ed-1bdc-e49c-ff20b4701426');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('8d8dad57-e5a3-8af1-8275-0a3ac9a5b86d','227102b8-6b59-a28f-0043-c05f05b257eb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('660dedaa-d6eb-26dc-b183-332e14aa1245','227102b8-6b59-a28f-0043-c05f05b257eb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('e368dc38-d2d5-35bc-ac8e-19f1db03ccf1','bbb84f79-bd02-f60f-fac5-f4df05378783');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('4dcef689-0103-3316-b225-902ed6602b68','9722cea8-06df-6236-21ad-18d48e46a7cb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2501e662-bc08-b21d-47b7-c508f12c7a40','57f1822e-b3c6-10b3-e006-8faf40e48e3b');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c106deb3-936d-db47-cd88-f74ca4f09f5c','baf2bb75-23ed-1bdc-e49c-ff20b4701426');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c106deb3-936d-db47-cd88-f74ca4f09f5c','3b3b6eb8-59ea-d3b5-0573-66be826a87dc');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('75cd9e96-7d78-7c12-c7d6-0b022fad9781','9722cea8-06df-6236-21ad-18d48e46a7cb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('417f77cb-1c88-2022-6c65-2d6427f4b273','4c5af31a-9fe1-b548-db8f-3ac77ed7bfe6');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('dbbae258-b317-2946-ad22-2b24b90d4934','828655b1-7680-dc93-3d0f-bc9988a2566b');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('65cc676c-36bf-0872-a38f-4d941aad1f34','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('a3f08199-7bbe-6a8d-ed39-784557bdbd22','578fd70b-e5ec-20cf-2876-f9b56a888386');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('8b484713-d131-8d6b-ad33-213853e1bf10','bffcff69-a2c0-ae5c-24f0-230f733ee91e');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('583cc4fb-5d8d-edad-a574-7e320ecee698','c7c2d275-b9ef-d9a5-872d-10b79513d702');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('e1f9c279-7ea4-421a-0b68-df6ce9be1408','cb07e78f-654c-181d-bfdd-abffc1845ff4');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('11dafb09-f874-29dd-2511-57d9a2f1b855','34839835-4264-c0cf-82e6-cf5472147fa9');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('e8c5c55f-83a5-0d40-501c-77df65edbf0d','2614105d-27ad-97fa-da53-194179df4a95');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('e8c5c55f-83a5-0d40-501c-77df65edbf0d','b2a874c3-7f8b-2abb-6cd7-6106899e5c0b');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('4bf43ba7-57ce-e219-a05b-2ad580ff86ea','8230de28-ca14-43f4-6458-3c7acba50b56');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('acc93800-c574-fde8-9e91-6d06faf2d33b','0c9ededc-dba3-3539-f9e0-aedc634e3ec8');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('cef30213-a6e2-6137-f5e9-ffce952c8beb','b2a874c3-7f8b-2abb-6cd7-6106899e5c0b');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('5cb8f5d6-2b03-d372-6696-b4033b0034da','10a07a61-1383-b3db-12ea-e5ef91a15d37');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('5cb8f5d6-2b03-d372-6696-b4033b0034da','b2a874c3-7f8b-2abb-6cd7-6106899e5c0b');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c2ab795c-11d6-5066-4f99-5af5bf3235bf','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c2ab795c-11d6-5066-4f99-5af5bf3235bf','1ac2f5f9-bf54-521e-61c0-2a2155c10b62');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c2ab795c-11d6-5066-4f99-5af5bf3235bf','5034efd6-448d-0fac-6c54-d5207a1365b8');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('c2ab795c-11d6-5066-4f99-5af5bf3235bf','aeda8487-ace9-d37a-8930-56330d482920');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2367b63f-44c2-f8e5-9a02-dcdd1fbb82c6','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('2367b63f-44c2-f8e5-9a02-dcdd1fbb82c6','aeda8487-ace9-d37a-8930-56330d482920');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('55472228-fb9c-6f99-f854-ee15fa8b1c92','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('55472228-fb9c-6f99-f854-ee15fa8b1c92','1ac2f5f9-bf54-521e-61c0-2a2155c10b62');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('55472228-fb9c-6f99-f854-ee15fa8b1c92','5034efd6-448d-0fac-6c54-d5207a1365b8');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('55472228-fb9c-6f99-f854-ee15fa8b1c92','56f09e86-e0b7-7511-fdcb-00e314dc4d7b');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('38833972-d608-316b-c027-eef862291c82','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('38833972-d608-316b-c027-eef862291c82','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('38833972-d608-316b-c027-eef862291c82','56f09e86-e0b7-7511-fdcb-00e314dc4d7b');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('5084238d-56c2-32b1-02a2-c911e63df792','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('5084238d-56c2-32b1-02a2-c911e63df792','48b0cbc1-ef25-73fd-8bfc-ef66de743ba4');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('8a8b354e-7504-d3b9-c30e-9d7365cba36e','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('8a8b354e-7504-d3b9-c30e-9d7365cba36e','48b0cbc1-ef25-73fd-8bfc-ef66de743ba4');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('a68c4085-d810-3c2f-575a-0e2d5768f464','46e35d59-5919-e08f-23b1-1b491eaf77c6');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('6d79b3d7-8eae-3636-9dd5-02ea3abbbcb9','0c9ededc-dba3-3539-f9e0-aedc634e3ec8');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('1944b4b4-f2be-916a-805b-a0de85a4f1da','fa4d23bd-ad53-5d52-78e1-b717775b2640');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('1944b4b4-f2be-916a-805b-a0de85a4f1da','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('9476ead9-6b0a-4af8-a184-f3bcf4f57102','10a07a61-1383-b3db-12ea-e5ef91a15d37');
INSERT OR IGNORE INTO "_ProductoToSubcategoria" ("A","B") VALUES ('9476ead9-6b0a-4af8-a184-f3bcf4f57102','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','94b80df0-f154-5131-0b1a-d3784cdfe2a7');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','94b80df0-f154-5131-0b1a-d3784cdfe2a7');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','218d9cd3-ea7e-2561-24dc-8f68910c9988');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','218d9cd3-ea7e-2561-24dc-8f68910c9988');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','17e3f4e6-bef2-2697-bd20-770ad43af520');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','17e3f4e6-bef2-2697-bd20-770ad43af520');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','7e08da3b-fe69-b8d5-f797-af62fc2b9d7d');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','54dd44b6-3665-78e4-0d3a-ea7e4eb9dcd1');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','54dd44b6-3665-78e4-0d3a-ea7e4eb9dcd1');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','54dd44b6-3665-78e4-0d3a-ea7e4eb9dcd1');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','91c72131-d5b0-b2c0-9eb7-2c84f5e8d561');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','91c72131-d5b0-b2c0-9eb7-2c84f5e8d561');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','533bda81-43f0-2845-cedd-ff447f0bbfd9');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','533bda81-43f0-2845-cedd-ff447f0bbfd9');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','10a07a61-1383-b3db-12ea-e5ef91a15d37');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','10a07a61-1383-b3db-12ea-e5ef91a15d37');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','fd807707-2867-3aff-af3e-7097dcb56f05');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','fd807707-2867-3aff-af3e-7097dcb56f05');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','ed41025a-89c9-dfcf-bc3e-1910a77dff27');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','ed41025a-89c9-dfcf-bc3e-1910a77dff27');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('cd6fb560-09bf-b82d-f703-0b2eca559f12','b506caf1-5b38-0baf-eb5a-24e064b6c27e');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','b506caf1-5b38-0baf-eb5a-24e064b6c27e');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('cd6fb560-09bf-b82d-f703-0b2eca559f12','fa4d23bd-ad53-5d52-78e1-b717775b2640');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','fa4d23bd-ad53-5d52-78e1-b717775b2640');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','ef4c09a1-00b2-e4bd-d6df-a8618a122fc5');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','ef4c09a1-00b2-e4bd-d6df-a8618a122fc5');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','ef4c09a1-00b2-e4bd-d6df-a8618a122fc5');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','68d02ced-f842-aee2-8040-63c7d815cfef');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','68d02ced-f842-aee2-8040-63c7d815cfef');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('c02d9216-1e80-9c30-8bd1-27dbb1b7c0d1','901a0135-2d5f-c221-c6a8-f63e71474881');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','901a0135-2d5f-c221-c6a8-f63e71474881');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','094058d3-a350-417b-36e3-34c9d9b40e1f');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','094058d3-a350-417b-36e3-34c9d9b40e1f');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','f7a7d524-0cb8-d03b-8792-d48f87157977');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','f7a7d524-0cb8-d03b-8792-d48f87157977');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','f7a7d524-0cb8-d03b-8792-d48f87157977');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','4d565b40-79d1-23c9-57ab-ea6f2f732140');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','4d565b40-79d1-23c9-57ab-ea6f2f732140');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','fa3862c4-6c65-fdfb-108a-125828d96931');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','fa3862c4-6c65-fdfb-108a-125828d96931');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','d7cee28b-1f26-19ad-03f6-9af3bb2f37b9');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','d7cee28b-1f26-19ad-03f6-9af3bb2f37b9');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','e79df465-2cb4-2dc8-927e-dcbca1083c4d');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','34839835-4264-c0cf-82e6-cf5472147fa9');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','34839835-4264-c0cf-82e6-cf5472147fa9');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','17b58f46-421f-3570-89e7-909329a6ca8f');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','17b58f46-421f-3570-89e7-909329a6ca8f');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','17b58f46-421f-3570-89e7-909329a6ca8f');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','24ca06b1-4efd-445b-18f3-794d7df45f92');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','24ca06b1-4efd-445b-18f3-794d7df45f92');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','21190117-1230-77d2-f2ef-543a0953a0fb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','21190117-1230-77d2-f2ef-543a0953a0fb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','cb07e78f-654c-181d-bfdd-abffc1845ff4');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','cb07e78f-654c-181d-bfdd-abffc1845ff4');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','199a4cfe-cd54-d33a-db0c-d29e2a06749c');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','199a4cfe-cd54-d33a-db0c-d29e2a06749c');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','4e28e9ac-96e9-013a-99cc-c48a738d904b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('aa836124-9575-ee0a-d253-4e167b0076fa','4e28e9ac-96e9-013a-99cc-c48a738d904b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','4e28e9ac-96e9-013a-99cc-c48a738d904b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('668207e0-b9b8-fa02-5a30-764efce4fdd8','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('ddf42a21-19ab-1b2d-f52d-553c1a960ea5','e13c9d78-c38e-3579-9358-db98ee5adbeb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','1ac2f5f9-bf54-521e-61c0-2a2155c10b62');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','1ac2f5f9-bf54-521e-61c0-2a2155c10b62');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('862bc7c4-2b2e-f28f-d424-3aad0c80108d','c0a6717e-1d74-9c84-3bda-0cde01284957');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','c0a6717e-1d74-9c84-3bda-0cde01284957');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('dcfed548-faf3-681f-35d0-63c9deab4458','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','f5fdd03c-6d78-7e68-c92c-f7084693bb63');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','4c5af31a-9fe1-b548-db8f-3ac77ed7bfe6');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','4c5af31a-9fe1-b548-db8f-3ac77ed7bfe6');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','4c5af31a-9fe1-b548-db8f-3ac77ed7bfe6');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('b492ac8b-1d40-7704-21ae-a707b14aef56','baf2bb75-23ed-1bdc-e49c-ff20b4701426');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','baf2bb75-23ed-1bdc-e49c-ff20b4701426');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','baf2bb75-23ed-1bdc-e49c-ff20b4701426');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('b492ac8b-1d40-7704-21ae-a707b14aef56','3b3b6eb8-59ea-d3b5-0573-66be826a87dc');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','3b3b6eb8-59ea-d3b5-0573-66be826a87dc');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','227102b8-6b59-a28f-0043-c05f05b257eb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','227102b8-6b59-a28f-0043-c05f05b257eb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','57f1822e-b3c6-10b3-e006-8faf40e48e3b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','57f1822e-b3c6-10b3-e006-8faf40e48e3b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','bbb84f79-bd02-f60f-fac5-f4df05378783');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','bbb84f79-bd02-f60f-fac5-f4df05378783');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','bbb84f79-bd02-f60f-fac5-f4df05378783');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','9722cea8-06df-6236-21ad-18d48e46a7cb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','9722cea8-06df-6236-21ad-18d48e46a7cb');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','da275ed6-4513-3c9e-8410-1af1774ff531');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('106fe916-b141-fa2f-f1dd-c29369ee55b6','da275ed6-4513-3c9e-8410-1af1774ff531');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','c7654cf2-ac3d-6b2f-2ca3-93fb0bedef53');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','c7654cf2-ac3d-6b2f-2ca3-93fb0bedef53');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('155f29e1-479b-9f9b-9e24-9a6b38088ab8','be9b9fa6-7ea9-c97c-6080-bd2402b264a2');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','be9b9fa6-7ea9-c97c-6080-bd2402b264a2');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('7c3966aa-ca66-4f23-3fe2-68f90d96e6f0','5034efd6-448d-0fac-6c54-d5207a1365b8');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','5034efd6-448d-0fac-6c54-d5207a1365b8');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','828655b1-7680-dc93-3d0f-bc9988a2566b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','828655b1-7680-dc93-3d0f-bc9988a2566b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','578fd70b-e5ec-20cf-2876-f9b56a888386');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','578fd70b-e5ec-20cf-2876-f9b56a888386');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','bffcff69-a2c0-ae5c-24f0-230f733ee91e');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','bffcff69-a2c0-ae5c-24f0-230f733ee91e');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('84a16f9d-f070-f5f0-3874-648cddfa8de0','c7c2d275-b9ef-d9a5-872d-10b79513d702');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','c7c2d275-b9ef-d9a5-872d-10b79513d702');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','c7c2d275-b9ef-d9a5-872d-10b79513d702');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('a23bb349-251c-0bf4-813f-1e6aaf7bf434','0c9ededc-dba3-3539-f9e0-aedc634e3ec8');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('d695759b-544f-61a7-1cf2-d63e0960b8e8','0c9ededc-dba3-3539-f9e0-aedc634e3ec8');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c1a79d4-608a-818e-4d03-7cde47317108','0c9ededc-dba3-3539-f9e0-aedc634e3ec8');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','0c9ededc-dba3-3539-f9e0-aedc634e3ec8');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('6c364c0c-2fa8-6cf8-3316-c9ec0d866ce2','0c9ededc-dba3-3539-f9e0-aedc634e3ec8');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','0c9ededc-dba3-3539-f9e0-aedc634e3ec8');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','2614105d-27ad-97fa-da53-194179df4a95');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','2614105d-27ad-97fa-da53-194179df4a95');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','8230de28-ca14-43f4-6458-3c7acba50b56');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','8230de28-ca14-43f4-6458-3c7acba50b56');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('b5c67fb9-8531-2b9d-5838-e6ffda902d14','b2a874c3-7f8b-2abb-6cd7-6106899e5c0b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','b2a874c3-7f8b-2abb-6cd7-6106899e5c0b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('668207e0-b9b8-fa02-5a30-764efce4fdd8','aeda8487-ace9-d37a-8930-56330d482920');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','aeda8487-ace9-d37a-8930-56330d482920');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('ddf42a21-19ab-1b2d-f52d-553c1a960ea5','56f09e86-e0b7-7511-fdcb-00e314dc4d7b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','56f09e86-e0b7-7511-fdcb-00e314dc4d7b');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('a0a0691f-e938-1c1f-c5f0-9ea46d76d87b','48b0cbc1-ef25-73fd-8bfc-ef66de743ba4');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','48b0cbc1-ef25-73fd-8bfc-ef66de743ba4');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('2cdc3efe-cbb4-5aff-9f95-67e193d5c658','46e35d59-5919-e08f-23b1-1b491eaf77c6');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('3c16f690-fde7-0fad-8877-4a8a4452a2ad','46e35d59-5919-e08f-23b1-1b491eaf77c6');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('9c536ecd-fd9f-f378-e8ee-5678a465f470','c76a33c4-58ba-7ff3-45ae-fef5b3ca2999');
INSERT OR IGNORE INTO "_CategoriaToSubcategoria" ("A","B") VALUES ('073917e4-73d9-5a89-cf04-d401ba0ef4fd','c76a33c4-58ba-7ff3-45ae-fef5b3ca2999');

