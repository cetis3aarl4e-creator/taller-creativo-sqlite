/* ============================================================================
   TALLER CREATIVO EK · Panel administrativo (vanilla JS)
   Propiedad de Taller Creativo EK · diciembre de 2026
   Desarrollado por Luis Alan Álvarez Ramírez
   ----------------------------------------------------------------------------
   Habla con las Pages Functions (/api/login, /api/admin, /api/publish).
   Sin dependencias npm. Guarda el token en localStorage.
   ========================================================================== */
(function () {
  "use strict";

  /* ============================== UTILIDADES ============================== */
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  function esc(t) { return String(t == null ? "" : t).replace(/[&<>"']/g, function (m) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[m]; }); }
  function slugify(s) {
    return String(s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
      .replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
  }
  function money(n) { return "$" + Number(n || 0).toLocaleString("es-MX"); }
  function nf(n) { return Number(n || 0).toLocaleString("es-MX"); }
  function fecha(iso) {
    if (!iso) return "";
    try { return new Date(iso).toLocaleString("es-MX", { day: "2-digit", month: "short", year: "numeric" }); }
    catch (e) { return iso; }
  }
  function toast(msg, ok) {
    var t = $("#toast");
    t.textContent = msg;
    t.className = "toast is-on " + (ok === false ? "err" : "ok");
    clearTimeout(t._t);
    t._t = setTimeout(function () { t.classList.remove("is-on"); }, 3200);
  }
  function modal(titulo, body, ancha) {
    var box = $("#modal-box");
    box.innerHTML = '<div class="modal__hd"><h2>' + esc(titulo) + '</h2><button class="close" data-cerrar>&times;</button></div>' + body;
    box.classList.toggle("modal--wide", !!ancha);
    $("#modal").classList.add("is-on");
    $$("[data-cerrar]", box).forEach(function (b) { b.onclick = cerrarModal; });
  }
  function cerrarModal() { $("#modal").classList.remove("is-on"); }
  // El modal NO se cierra al hacer clic fuera (para no perder los cambios del formulario).

  /* ============================== API ============================== */
  var token = localStorage.getItem("ek_admin_token") || "";
  var usuario = null;

  function authHeaders(extra) {
    var h = { "content-type": "application/json" };
    if (token) h.authorization = "Bearer " + token;
    return Object.assign(h, extra || {});
  }
  async function apiLogin(email, pass) {
    var res = await fetch("/api/login", { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ email: email, password: pass }) });
    return res.json();
  }
  // Proxy hacia Supabase (PostgREST / RPC)
  async function supa(method, url, body) {
    var res = await fetch("/api/admin", { method: "POST", headers: authHeaders(), body: JSON.stringify({ method: method, url: url, body: body }) });
    var data = await res.json();
    if (!data.ok) throw new Error(data.error || "Error del servidor");
    return data.data;
  }
  async function publicar() {
    var res = await fetch("/api/publish", { method: "POST", headers: authHeaders() });
    return res.json();
  }

  /* ============================== AUTENTICACIÓN ============================== */
  function mostrarLogin() {
    $("#vista-login").hidden = false;
    $("#vista-app").hidden = true;
  }
  function mostrarApp() {
    $("#vista-login").hidden = true;
    $("#vista-app").hidden = false;
    $("#usuario-nombre").textContent = usuario ? (usuario.nombre + " · " + usuario.rol) : "";
  }
  async function validarSesion() {
    if (!token) { mostrarLogin(); return false; }
    try {
      var res = await fetch("/api/me", { headers: authHeaders() });
      var data = await res.json();
      if (!data.ok) throw new Error();
      usuario = data.usuario;
      mostrarApp();
      return true;
    } catch (e) {
      token = ""; localStorage.removeItem("ek_admin_token");
      mostrarLogin();
      return false;
    }
  }
  $("#form-login").addEventListener("submit", async function (e) {
    e.preventDefault();
    $("#btn-login").disabled = true;
    $("#login-error").textContent = "";
    try {
      var r = await apiLogin($("#login-email").value.trim(), $("#login-pass").value);
      if (!r.ok) throw new Error(r.error || "No autorizado");
      token = r.token; usuario = r.usuario;
      localStorage.setItem("ek_admin_token", token);
      mostrarApp();
      route();
    } catch (err) {
      $("#login-error").textContent = err.message;
    } finally {
      $("#btn-login").disabled = false;
    }
  });
  $("#btn-salir").addEventListener("click", function () {
    token = ""; usuario = null; localStorage.removeItem("ek_admin_token");
    mostrarLogin();
  });
  $("#btn-publicar").addEventListener("click", async function () {
    var b = $("#btn-publicar");
    b.disabled = true;
    try {
      var r = await publicar();
      toast(r.ok ? "Despliegue iniciado. La tienda se actualizará en 1-3 min." : (r.error || "Error"), r.ok !== false);
    } catch (e) { toast(e.message, false); }
    finally { b.disabled = false; }
  });

  /* ============================== ROUTER ============================== */
  var SECCIONES = {
    dashboard: { titulo: "Resumen", render: renderDashboard },
    productos: { titulo: "Productos", render: renderProductos },
    categorias: { titulo: "Categorías", render: renderCategorias },
    subcategorias: { titulo: "Subcategorías", render: renderSubcategorias },
    banners: { titulo: "Banners", render: renderBanners },
    blog: { titulo: "Blog", render: renderBlog },
    resenas: { titulo: "Reseñas", render: renderResenas },
    pedidos: { titulo: "Pedidos", render: renderPedidos },
    cotizaciones: { titulo: "Cotizaciones", render: renderCotizaciones },
    clientes: { titulo: "Clientes", render: renderClientes },
    cupones: { titulo: "Cupones", render: renderCupones },
    constructor: { titulo: "Constructor visual", render: renderConstructor },
    politicas: { titulo: "Políticas", render: renderPoliticas },
    configuracion: { titulo: "Configuración", render: renderConfiguracion },
  };

  function route() {
    var h = (location.hash || "#/dashboard").replace("#/", "");
    var sec = SECCIONES[h] ? h : "dashboard";
    $("#titulo-seccion").textContent = SECCIONES[sec].titulo;
    $$("#nav a").forEach(function (a) { a.classList.toggle("is-on", a.getAttribute("data-sec") === sec); });
    SECCIONES[sec].render();
  }
  window.addEventListener("hashchange", route);

  /* ============================== HELPERS DE LISTAS/FORMULARIOS ============================== */
  function fld(label, inner, hint) {
    return '<div class="field"><label>' + esc(label) + (hint ? ' <span class="hint">' + esc(hint) + "</span>" : "") + "</label>" + inner + "</div>";
  }
  function input(name, val, tipo, ph) {
    return '<input name="' + name + '" type="' + (tipo || "text") + '" value="' + esc(val) + '"' + (ph ? ' placeholder="' + esc(ph) + '"' : "") + ">";
  }
  function area(name, val, rows) {
    return '<textarea name="' + name + '" rows="' + (rows || 4) + '">' + esc(val) + "</textarea>";
  }
  function check(name, val, label) {
    return '<label class="check"><input type="checkbox" name="' + name + '"' + (val ? " checked" : "") + "> " + esc(label) + "</label>";
  }
  function select(name, opciones, val) {
    return '<select name="' + name + '">' + opciones.map(function (o) {
      return '<option value="' + esc(o.v) + '"' + (String(o.v) === String(val) ? " selected" : "") + ">" + esc(o.l) + "</option>";
    }).join("") + "</select>";
  }
  // Entrada de etiquetas (chips): un input + botón "Agregar" en vez de escribir comas.
  function tagInput(name, valores, placeholder) {
    var id = "tag-" + name;
    return '<div class="taginput" data-tag="' + name + '">' +
      '<input type="hidden" name="' + name + '" id="' + id + '" value="' + esc((valores || []).join(", ")) + '">' +
      '<div class="taginput__chips" id="' + id + '-chips"></div>' +
      '<div class="taginput__row"><input type="text" id="' + id + '-inp" placeholder="' + esc(placeholder || "Escribe y presiona Enter") + '">' +
      '<button type="button" class="btn btn--sm btn--ghost" id="' + id + '-add"><i class="bi bi-plus-lg"></i> Agregar</button></div></div>';
  }
  function initTagInput(name) {
    var id = "tag-" + name;
    var hidden = $("#" + id), chips = $("#" + id + "-chips"), inp = $("#" + id + "-inp"), add = $("#" + id + "-add");
    if (!hidden || !chips || !inp) return;
    var lista = (hidden.value || "").split(",").map(function (s) { return s.trim(); }).filter(Boolean);
    function pintar() {
      chips.innerHTML = lista.map(function (v) {
        return '<span class="tag"><i class="bi bi-tag"></i> ' + esc(v) + ' <button type="button" data-quitar="' + esc(v) + '" aria-label="Quitar">&times;</button></span>';
      }).join("");
      hidden.value = lista.join(", ");
    }
    function agregar() {
      var v = inp.value.trim();
      if (v && lista.indexOf(v) === -1) { lista.push(v); inp.value = ""; pintar(); inp.focus(); }
    }
    add.onclick = agregar;
    inp.addEventListener("keydown", function (e) { if (e.key === "Enter") { e.preventDefault(); agregar(); } });
    chips.addEventListener("click", function (e) {
      var b = e.target.closest("[data-quitar]");
      if (b) { lista = lista.filter(function (x) { return x !== b.getAttribute("data-quitar"); }); pintar(); }
    });
    pintar();
  }
  // Galería de imágenes (1-5) con subida a Supabase Storage.
  function initGaleria(urlsIniciales, minisIniciales) {
    var cont = $("#galeria");
    if (!cont) return { getUrls: function () { return []; }, getMinis: function () { return []; } };
    var lista = (urlsIniciales || []).slice(0, 5);
    var minis = (minisIniciales || []).slice(0, 5);
    while (minis.length < lista.length) minis.push(true); // por defecto todas se muestran como miniatura
    function pintar() {
      cont.innerHTML = lista.map(function (u, i) {
        if (!u) return '<div class="gal-item gal-item--vacio" data-subir="' + i + '" title="Subir imagen" style="cursor:pointer"><i class="bi bi-cloud-arrow-up"></i><small>Subir</small></div>' +
          '<input type="file" accept="image/*" data-file="' + i + '" style="display:none">';
        return '<div class="gal-item" data-i="' + i + '"><img src="' + esc(u) + '" alt="Imagen ' + (i + 1) + '" onerror="this.style.opacity=.2">' +
          '<div class="gal-item__ops">' +
            '<button type="button" class="btn btn--sm" data-subir="' + i + '" title="Reemplazar"><i class="bi bi-upload"></i></button>' +
            '<button type="button" class="btn btn--sm ' + (minis[i] !== false ? "btn--ok" : "btn--ghost") + '" data-mini="' + i + '" title="Mostrar como miniatura en la ficha">Mini' + (minis[i] !== false ? " ✓" : "") + "</button>" +
            '<button type="button" class="btn btn--sm" data-quitar="' + i + '" title="Quitar" style="color:var(--rojo)"><i class="bi bi-x-lg"></i></button>' +
          "</div></div>" +
          '<input type="file" accept="image/*" data-file="' + i + '" style="display:none">';
      }).join("") +
      (lista.length < 5 ? '<button type="button" class="btn btn--sm btn--ghost" data-agregar style="grid-column:1/-1"><i class="bi bi-plus-lg"></i> Añadir imagen (' + lista.length + "/5)</button>" : "");
    }
    function subir(fileInput, idx) {
      var file = fileInput.files[0];
      if (!file) return;
      var lector = new FileReader();
      lector.onload = async function () {
        try {
          var res = await fetch("/api/upload", { method: "POST", headers: authHeaders(), body: JSON.stringify({ base64: lector.result, nombre: file.name, tipo: "productos" }) });
          var d = await res.json();
          if (d.ok && d.url) { lista[idx] = d.url; pintar(); }
          else toast(d.error || "Error al subir", false);
        } catch (e) { toast("Error de conexión", false); }
      };
      lector.readAsDataURL(file);
    }
    cont.addEventListener("click", function (e) {
      var subir = e.target.closest("[data-subir]");
      if (subir) { cont.querySelector('[data-file="' + subir.getAttribute("data-subir") + '"]').click(); return; }
      var mini = e.target.closest("[data-mini]");
      if (mini) { var mi = +mini.getAttribute("data-mini"); minis[mi] = minis[mi] === false; pintar(); return; }
      var b = e.target.closest("button");
      if (!b) return;
      if (b.hasAttribute("data-agregar")) { lista.push(""); minis.push(true); pintar(); }
      else if (b.hasAttribute("data-quitar")) { var qi = +b.getAttribute("data-quitar"); lista.splice(qi, 1); minis.splice(qi, 1); pintar(); }
    });
    cont.addEventListener("change", function (e) {
      var f = e.target.closest("[data-file]");
      if (f) subir(f, +f.getAttribute("data-file"));
    });
    pintar();
    return {
      getUrls: function () { return lista.filter(Boolean); },
      getMinis: function () { var out = []; lista.forEach(function (u, i) { if (u) out.push(minis[i] !== false); }); return out; },
    };
  }
  // Editor de variantes (talla | color | stock | precios | foto de muestra).
  // Si el producto es personalizable, cada variante lleva además su propia
  // imagen en blanco y las áreas de impresión por campo (PosicionadorPersonalizacion).
  function initVariantes(variantesIniciales, personalizable, getCampos) {
    var cont = $("#variantes");
    if (!cont) return { getValor: function () { return []; }, refrescarAreas: function () {} };
    var lista = (variantesIniciales || []).map(function (v) {
      return {
        talla: v.talla || "", color: v.color || "", stock: v.stock || 0,
        precio: v.precio || "", precioDistribuidor: v.precioDistribuidor || "",
        imagen: v.imagen || "", imagen_personalizacion: v.imagen_personalizacion || "",
        print_area: v.print_area || null, areas_campos: v.areas_campos || null,
      };
    });
    var posicionadores = [];

    function syncAreas() {
      posicionadores.forEach(function (p, i) { if (p) lista[i].areas_campos = p.getAreas(); });
    }

    function copiarAreas(dest, src) {
      syncAreas();
      var campos = getCampos ? getCampos() : [];
      var origen = (lista[src] && lista[src].areas_campos) || [];
      var nw = campos.map(function (_, k) { return (origen[k] && origen[k].width != null) ? JSON.parse(JSON.stringify(origen[k])) : null; });
      lista[dest].areas_campos = nw;
      if (posicionadores[dest]) posicionadores[dest].setCampos(campos, nw);
      toast("Áreas copiadas de la variante " + (src + 1), true);
    }

    function thumb(url) {
      return url ? '<img src="' + esc(url) + '" style="width:40px;height:40px;object-fit:cover;border-radius:6px" alt="">' : '<i class="bi bi-image" style="font-size:1.2rem"></i>';
    }

    function pintar() {
      // Conserva las áreas dibujadas antes de re-renderizar.
      syncAreas();
      cont.innerHTML = lista.map(function (v, i) {
        return '<div class="var-card" data-i="' + i + '">' +
          '<div class="var-row">' +
            '<div class="var-col"><label>Talla</label><input class="var-talla" placeholder="Ej. 30 cm" value="' + esc(v.talla) + '"></div>' +
            '<div class="var-col"><label>Color</label><input class="var-color" placeholder="Ej. Rojo" value="' + esc(v.color) + '"></div>' +
            '<div class="var-col"><label>Stock</label><input class="var-stock" type="number" placeholder="0" value="' + esc(v.stock) + '"></div>' +
            '<div class="var-col"><label>Precio cliente</label><input class="var-precio" type="number" placeholder="MXN" value="' + esc(v.precio) + '"></div>' +
            '<div class="var-col"><label>P. distribuidor</label><input class="var-pd" type="number" placeholder="MXN" value="' + esc(v.precioDistribuidor) + '"></div>' +
            '<button type="button" class="btn btn--sm btn--ghost" data-quitar="' + i + '" style="color:var(--rojo);align-self:end" title="Quitar"><i class="bi bi-x-lg"></i></button>' +
          "</div>" +
          '<div class="var-media">' +
            '<div class="var-media__i"><small>Foto de muestra (con texto)</small>' +
              '<button type="button" class="btn btn--ghost btn--sm" data-foto="' + i + '">' + thumb(v.imagen) + "</button>" +
              '<input type="file" class="var-file" accept="image/*" data-i="' + i + '" hidden>' +
            "</div>" +
          "</div>" +
          (personalizable ? '<div class="var-area"><label>Personalización de esta variante: sube la imagen en blanco y arrastra cada campo a su lugar</label>' +
            '<div class="var-copy"><select class="var-copy-src" data-i="' + i + '"><option value="">Copiar áreas desde otra variante…</option>' + lista.map(function (ov, k) {
              if (k === i) return "";
              var nombre = "Variante " + (k + 1);
              var det = [ov.talla, ov.color].filter(Boolean).join(" / ");
              return '<option value="' + k + '">' + esc(nombre + (det ? " (" + det + ")" : "")) + "</option>";
            }).join("") + '</select><button type="button" class="btn btn--sm btn--ghost" data-copiar="' + i + '"><i class="bi bi-clipboard"></i> Copiar</button></div>' +
            '<div class="var-pos" data-i="' + i + '"></div></div>' : "") +
        "</div>";
      }).join("") +
        '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar variante</button>';
      // Posicionadores por variante
      posicionadores = [];
      if (personalizable) {
        $$(".var-pos", cont).forEach(function (el, i) {
          if (window.PosicionadorPersonalizacion) {
            posicionadores[i] = window.PosicionadorPersonalizacion({
              container: el,
              campos: getCampos ? getCampos() : [],
              imagen: lista[i].imagen_personalizacion || lista[i].imagen || "",
              areas: lista[i].areas_campos || [],
              onImagen: function (url) { lista[i].imagen_personalizacion = url; },
            });
          }
        });
      }
    }

    function subir(idx, file, campo) {
      if (!file) return;
      var lector = new FileReader();
      lector.onload = async function () {
        try {
          var res = await fetch("/api/upload", { method: "POST", headers: authHeaders(), body: JSON.stringify({ base64: lector.result, nombre: file.name, tipo: "variantes" }) });
          var d = await res.json();
          if (d.ok && d.url) { lista[idx][campo] = d.url; pintar(); }
          else toast(d.error || "Error al subir", false);
        } catch (e) { toast("Error de conexión", false); }
      };
      lector.readAsDataURL(file);
    }
    cont.addEventListener("input", function (e) {
      var card = e.target.closest(".var-card");
      if (!card) return;
      var v = lista[+card.getAttribute("data-i")];
      if (e.target.classList.contains("var-talla")) v.talla = e.target.value;
      else if (e.target.classList.contains("var-color")) v.color = e.target.value;
      else if (e.target.classList.contains("var-stock")) v.stock = Number(e.target.value) || 0;
      else if (e.target.classList.contains("var-precio")) v.precio = e.target.value ? Number(e.target.value) : "";
      else if (e.target.classList.contains("var-pd")) v.precioDistribuidor = e.target.value ? Number(e.target.value) : "";
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button");
      if (!b) return;
      if (b.hasAttribute("data-agregar")) { lista.push({ talla: "", color: "", stock: 0, precio: "", precioDistribuidor: "", imagen: "", imagen_personalizacion: "", print_area: null, areas_campos: null }); pintar(); }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
      else if (b.hasAttribute("data-foto")) { cont.querySelector('.var-file[data-i="' + b.getAttribute("data-foto") + '"]').click(); }
      else if (b.hasAttribute("data-copiar")) {
        var di = +b.getAttribute("data-copiar");
        var sel = cont.querySelector('.var-copy-src[data-i="' + di + '"]');
        var src = sel ? parseInt(sel.value, 10) : NaN;
        if (!isNaN(src) && src >= 0 && src !== di && lista[src]) copiarAreas(di, src);
        else toast("Elige de qué variante copiar las áreas", false);
      }
    });
    cont.addEventListener("change", function (e) {
      var f = e.target.closest(".var-file");
      if (f) { subir(+f.getAttribute("data-i"), f.files[0], "imagen"); f.value = ""; }
    });
    pintar();
    return {
      getValor: function () {
        syncAreas();
        return lista.filter(function (v) { return v.talla || v.color; }).map(function (v) {
          return {
            talla: v.talla || null, color: v.color || null, stock: v.stock || 0,
            precio: v.precio || null, precioDistribuidor: v.precioDistribuidor || null,
            imagen: v.imagen || null, imagen_personalizacion: v.imagen_personalizacion || null,
            print_area: v.print_area || null, areas_campos: v.areas_campos || null,
          };
        });
      },
      refrescarAreas: function () {
        var campos = getCampos ? getCampos() : [];
        posicionadores.forEach(function (p, i) {
          if (!p) return;
          var previas = lista[i].areas_campos || [];
          var nw = campos.map(function (_, k) { return (previas && previas[k]) || null; });
          lista[i].areas_campos = nw;
          p.setCampos(campos, nw);
        });
      },
    };
  }
  // Constructor de campos de personalización (form builder dinámico).
  // Define los campos del producto (texto/texto multilínea/foto); las
  // ÁREAS de cada campo se configuran por variante (PosicionadorPersonalizacion).
  // (La tipografía y el color del texto los elige el cliente en la tienda, de forma global.)
  function initCamposPersonalizacion(inicial, onCambio) {
    var cont = $("#personalizacion-campos");
    if (!cont) return { getValor: function () { return []; } };
    var lista = (inicial || []).map(function (c) {
      var tipo = c.tipo === "select" ? "texto" : (c.tipo || "texto"); // migra el antiguo selector de fuente a texto plano
      return { tipo: tipo, label: c.label || "", max: c.max != null ? c.max : "", opciones: (c.opciones || []).join(", "), obligatorio: !!c.obligatorio, forma: c.forma || "cuadrada" };
    });
    var TIPOS = [{ v: "texto", l: "Texto (1 línea)" }, { v: "textarea", l: "Texto multilínea" }, { v: "foto", l: "Foto del cliente" }];
    var MAX_CAMPOS = 5; // máximo de campos de personalización por producto
    function notificar() { if (onCambio) onCambio(); }
    function pintar() {
      cont.innerHTML = lista.map(function (c, i) {
        var extra = "";
        if (c.tipo === "texto" || c.tipo === "textarea") extra = '<input class="pc-max" placeholder="Máx. caracteres (vacío = sin límite)" value="' + esc(c.max) + '">';
        var forma = c.tipo === "foto"
          ? '<label class="check" style="margin-top:6px">Forma de la foto: <select class="pc-forma"><option value="cuadrada"' + (c.forma !== "redonda" ? " selected" : "") + '>Cuadrada</option><option value="redonda"' + (c.forma === "redonda" ? " selected" : "") + '>Redonda</option></select></label>'
          : "";
        return '<div class="cfg-faq" data-i="' + i + '">' +
          '<div class="row">' +
            '<div class="field"><label>Tipo</label><select class="pc-tipo">' + TIPOS.map(function (t) { return '<option value="' + t.v + '"' + (c.tipo === t.v ? " selected" : "") + '>' + t.l + '</option>'; }).join("") + '</select></div>' +
            '<div class="field"><label>Etiqueta (visible al cliente)</label><input class="pc-label" value="' + esc(c.label) + '" placeholder="Ej. Nombre de la mascota"></div>' +
          '</div>' +
          '<div class="field">' + extra + '</div>' +
          '<label class="check"><input type="checkbox" class="pc-obligatorio"' + (c.obligatorio ? " checked" : "") + '> Obligatorio (*)</label>' +
          forma +
          '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '" style="color:var(--rojo)"><i class="bi bi-x-lg"></i> Quitar campo</button>' +
        '</div>';
      }).join("") + (lista.length < MAX_CAMPOS
        ? '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar campo</button>'
        : '<p class="hint" style="margin-top:6px">Máximo ' + MAX_CAMPOS + ' campos de personalización.</p>');
    }
    cont.addEventListener("input", function (e) {
      var f = e.target.closest(".cfg-faq"); if (!f) return;
      var c = lista[+f.getAttribute("data-i")];
      if (e.target.classList.contains("pc-label")) c.label = e.target.value;
      else if (e.target.classList.contains("pc-max")) c.max = e.target.value;
      else if (e.target.classList.contains("pc-opciones")) c.opciones = e.target.value;
      else if (e.target.classList.contains("pc-obligatorio")) c.obligatorio = e.target.checked;
    });
    cont.addEventListener("change", function (e) {
      var s = e.target.closest(".pc-tipo"); if (s) {
        var f = s.closest(".cfg-faq");
        lista[+f.getAttribute("data-i")].tipo = s.value;
        pintar(); notificar();
        return;
      }
      var fs = e.target.closest(".pc-forma"); if (fs) {
        var f2 = fs.closest(".cfg-faq");
        lista[+f2.getAttribute("data-i")].forma = fs.value;
        notificar();
        return;
      }
      if (e.target.classList.contains("pc-label")) notificar();
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button"); if (!b) return;
      if (b.hasAttribute("data-agregar")) {
        if (lista.length >= MAX_CAMPOS) { toast("Máximo " + MAX_CAMPOS + " campos de personalización", false); return; }
        lista.push({ tipo: "texto", label: "", max: "", opciones: "", obligatorio: false, forma: "cuadrada" }); pintar(); notificar();
      }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); notificar(); }
    });
    pintar();
    return {
      getValor: function () {
        return lista.filter(function (c) { return c.label; }).map(function (c) {
          var out = { tipo: c.tipo, label: c.label, obligatorio: !!c.obligatorio };
          if (c.tipo === "texto" || c.tipo === "textarea") out.max = c.max ? Number(c.max) : null;
          if (c.tipo === "foto") out.forma = c.forma || "cuadrada";
          return out;
        });
      },
    };
  }

  // Editor de imágenes de personalización (varias, cada una con su propia área de impresión)
  function initPersonalizaciones(inicial) {
    var cont = $("#personalizaciones");
    if (!cont) return { getValor: function () { return { imagenes: [], areas: [] }; } };
    var lista = (inicial || []).map(function (x) { return { imagen: x.imagen || "", area: x.area || null }; });
    var editores = [];
    function pintar() {
      cont.innerHTML = lista.map(function (x, i) {
        return '<div class="pa-item" data-i="' + i + '" style="border:1px solid var(--linea);border-radius:10px;padding:12px;margin-bottom:10px;background:#fff">' +
          '<div class="field"><label>Imagen ' + (i + 1) + '</label>' +
            '<input type="file" class="pa-file" accept="image/*" data-i="' + i + '" hidden>' +
            '<button type="button" class="btn btn--sm btn--ghost" data-subir="' + i + '"><i class="bi bi-upload"></i> ' + (x.imagen ? "Reemplazar imagen" : "Subir imagen") + "</button>" +
            (x.imagen ? '<img src="' + esc(x.imagen) + '" style="max-width:120px;max-height:120px;display:block;margin-top:6px;border-radius:8px">' : "") +
          "</div>" +
          '<div class="field"><label>Área de impresión de esta imagen</label><div class="pa-editor" data-i="' + i + '"></div></div>' +
          '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '" style="color:var(--rojo)"><i class="bi bi-x-lg"></i> Quitar imagen</button>' +
        "</div>";
      }).join("") +
        '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar imagen de personalización</button>' +
        '<p class="hint" style="margin-top:6px">Puedes subir todas las que necesites (más de 5). Cada una tiene su propia área de impresión.</p>';
      editores = [];
      $$(".pa-editor", cont).forEach(function (el, i) {
        if (window.PrintAreaEditor) editores[i] = window.PrintAreaEditor({ container: el, imagen: lista[i].imagen || "", valor: lista[i].area });
      });
    }
    function subir(idx, file) {
      if (!file) return;
      var lector = new FileReader();
      lector.onload = async function () {
        try {
          var res = await fetch("/api/upload", { method: "POST", headers: authHeaders(), body: JSON.stringify({ base64: lector.result, nombre: file.name, tipo: "personalizacion" }) });
          var d = await res.json();
          if (d.ok && d.url) { lista[idx].imagen = d.url; pintar(); }
          else toast(d.error || "Error al subir", false);
        } catch (e) { toast("Error de conexión", false); }
      };
      lector.readAsDataURL(file);
    }
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button");
      if (!b) return;
      if (b.hasAttribute("data-agregar")) { lista.push({ imagen: "", area: null }); pintar(); }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
      else if (b.hasAttribute("data-subir")) { cont.querySelector('.pa-file[data-i="' + b.getAttribute("data-subir") + '"]').click(); }
    });
    cont.addEventListener("change", function (e) {
      var f = e.target.closest(".pa-file");
      if (!f) return;
      subir(+f.getAttribute("data-i"), f.files[0]);
      f.value = "";
    });
    pintar();
    return {
      getValor: function () {
        var imagenes = [], areas = [];
        lista.forEach(function (x, i) {
          if (x.imagen) {
            imagenes.push(x.imagen);
            areas.push((editores[i] && editores[i].getValor()) || { x: 30, y: 30, width: 40, height: 30 });
          }
        });
        return { imagenes: imagenes, areas: areas };
      },
    };
  }
  // Constructor por bloques para el blog (texto e imágenes)
  function initBlogBloques(inicial) {
    var cont = $("#blog-bloques");
    if (!cont) return { getHTML: function () { return ""; }, getBloques: function () { return []; } };
    var lista = (inicial || []).map(function (b) { return { tipo: b.tipo || "texto", texto: b.texto || "", url: b.url || "", alt: b.alt || "" }; });
    function pintar() {
      cont.innerHTML = lista.map(function (b, i) {
        var cuerpo = b.tipo === "imagen"
          ? '<div class="row"><div class="field"><label>URL de la imagen</label><input class="blq-url" value="' + esc(b.url) + '"></div>' +
            '<div class="field"><label>Texto alternativo</label><input class="blq-alt" value="' + esc(b.alt) + '"></div></div>' +
            '<div style="display:flex;align-items:center;gap:8px"><input type="file" class="blq-file" accept="image/*" style="display:none" data-i="' + i + '">' +
            '<button type="button" class="btn btn--sm btn--ghost" data-subir="' + i + '"><i class="bi bi-upload"></i> Subir imagen</button></div>' +
            (b.url ? '<img src="' + esc(b.url) + '" style="max-width:160px;max-height:140px;display:block;margin-top:8px;border-radius:8px">' : "")
          : '<textarea class="blq-texto" rows="4" placeholder="Escribe un párrafo…">' + esc(b.texto) + "</textarea>";
        return '<div class="blq" data-i="' + i + '">' +
          '<div class="blq-head"><b>' + (b.tipo === "imagen" ? "🖼 Imagen" : "📝 Texto") + "</b>" +
            '<button type="button" class="btn btn--ghost btn--sm" data-mover="' + i + '" data-dir="-1"><i class="bi bi-arrow-up"></i></button>' +
            '<button type="button" class="btn btn--ghost btn--sm" data-mover="' + i + '" data-dir="1"><i class="bi bi-arrow-down"></i></button>' +
            '<button type="button" class="btn btn--ghost btn--sm" data-del="' + i + '" style="color:var(--rojo)"><i class="bi bi-trash3"></i></button></div>' + cuerpo + "</div>";
      }).join("") +
        '<div style="display:flex;gap:8px;margin-top:10px">' +
          '<button type="button" class="btn btn--sm btn--ghost" data-add="texto"><i class="bi bi-plus-lg"></i> Texto</button>' +
          '<button type="button" class="btn btn--sm btn--ghost" data-add="imagen"><i class="bi bi-plus-lg"></i> Imagen</button>' +
        "</div>";
    }
    function idx(el) { return +el.closest(".blq").getAttribute("data-i"); }
    cont.addEventListener("input", function (e) {
      if (e.target.classList.contains("blq-texto")) lista[idx(e.target)].texto = e.target.value;
      else if (e.target.classList.contains("blq-url")) lista[idx(e.target)].url = e.target.value;
      else if (e.target.classList.contains("blq-alt")) lista[idx(e.target)].alt = e.target.value;
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button");
      if (!b) return;
      if (b.hasAttribute("data-add")) { lista.push({ tipo: b.getAttribute("data-add"), texto: "", url: "", alt: "" }); pintar(); }
      else if (b.hasAttribute("data-del")) { lista.splice(+b.getAttribute("data-del"), 1); pintar(); }
      else if (b.hasAttribute("data-mover")) {
        var i = +b.getAttribute("data-mover"), j = i + (+b.getAttribute("data-dir"));
        if (j >= 0 && j < lista.length) { var t = lista[i]; lista[i] = lista[j]; lista[j] = t; pintar(); }
      }
      else if (b.hasAttribute("data-subir")) { cont.querySelector('.blq-file[data-i="' + b.getAttribute("data-subir") + '"]').click(); }
    });
    cont.addEventListener("change", function (e) {
      var f = e.target.closest(".blq-file");
      if (!f || !f.files[0]) return;
      var i = +f.getAttribute("data-i");
      var lector = new FileReader();
      lector.onload = async function () {
        try {
          var res = await fetch("/api/upload", { method: "POST", headers: authHeaders(), body: JSON.stringify({ base64: lector.result, nombre: f.files[0].name, tipo: "blog" }) });
          var d = await res.json();
          if (d.ok && d.url) { lista[i].url = d.url; pintar(); }
          else toast(d.error || "Error al subir", false);
        } catch (e) { toast("Error de conexión", false); }
      };
      lector.readAsDataURL(f.files[0]);
    });
    pintar();
    return {
      getBloques: function () { return lista; },
      getHTML: function () {
        return lista.map(function (b) {
          if (b.tipo === "imagen") return b.url ? '<p><img src="' + esc(b.url) + '" alt="' + esc(b.alt || "") + '" style="max-width:100%"></p>' : "";
          return String(b.texto || "").split(/\n+/).filter(function (p) { return p.trim(); }).map(function (p) { return "<p>" + p + "</p>"; }).join("");
        }).join("");
      },
    };
  }
  function arrSplit(v) { return (v || []).join(", "); }
  function arrJoin(txt) {
    return String(txt || "").split(",").map(function (x) { return x.trim(); }).filter(Boolean);
  }
  function listSplit(txt) {
    return String(txt || "").split(/\r?\n/).map(function (x) { return x.trim(); }).filter(Boolean);
  }

  /* ============================== DASHBOARD ============================== */
  async function renderDashboard() {
    var cont = $("#contenido");
    cont.innerHTML = '<div class="card"><p class="muted">Cargando…</p></div>';
    try {
      var [prods, peds, res, users, cats, arts, cots, manto] = await Promise.all([
        supa("GET", "/rest/v1/Producto?select=id,nombre,vendidos,precioMinorista&order=vendidos.desc"),
        supa("GET", "/rest/v1/Pedido?select=id,estado,total"),
        supa("GET", "/rest/v1/Resena?select=id,aprobada"),
        supa("GET", "/rest/v1/Usuario?select=id"),
        supa("GET", "/rest/v1/Categoria?select=id"),
        supa("GET", "/rest/v1/Articulo?select=id,publicado"),
        supa("GET", "/rest/v1/Cotizacion?select=id,estado"),
        supa("GET", "/rest/v1/Configuracion?clave=eq.mantenimiento&select=id,clave,valor"),
      ]);
      var mantoRow = (manto && manto[0]) ? manto[0] : null;
      var mantActivo = !!(mantoRow && mantoRow.valor === "true");
      var cotsPend = cots.filter(function (c) { return c.estado === "PENDIENTE"; }).length;
      var pend = peds.filter(function (p) { return p.estado === "PENDIENTE"; }).length;
      var resPend = res.filter(function (r) { return !r.aprobada; }).length;
      var ventas = peds.filter(function (p) { return p.estado !== "CANCELADO"; }).reduce(function (a, p) { return a + (p.total || 0); }, 0);
      var top = prods.slice(0, 5);
      cont.innerHTML =
        '<div class="grid grid--stats">' +
          stat(ventas, "Ventas totales", "bi-cash-stack", "pedidos", true) +
          stat(peds.length, "Pedidos", "bi-receipt", "pedidos") +
          stat(pend, "Pendientes", "bi-hourglass-split", "pedidos") +
          stat(cotsPend, "Cotizaciones pendientes", "bi-file-earmark-text", "cotizaciones") +
          stat(users.length, "Clientes", "bi-people", "clientes") +
          stat(prods.length, "Productos", "bi-box-seam", "productos") +
          stat(resPend, "Reseñas por aprobar", "bi-star", "resenas") +
        "</div>" +
        '<div class="card"><h2>Productos más vendidos</h2><p class="muted">Por piezas vendidas (se actualiza en tiempo real).</p>' +
          '<table><thead><tr><th>Producto</th><th>Vendidos</th><th>Precio</th></tr></thead><tbody>' +
          top.map(function (p) { return "<tr><td>" + esc(p.nombre) + "</td><td>" + nf(p.vendidos) + "</td><td>" + money(p.precioMinorista) + "</td></tr>"; }).join("") +
          (top.length ? "" : '<tr><td colspan="3" class="empty">Sin datos</td></tr>') +
          "</tbody></table></div>" +
        '<div class="card">' +
          "<h2>Cómo funciona</h2>" +
          '<p class="muted">Los cambios se escriben en Supabase. <b>Publicar cambios</b> regenera el catálogo/interfaz y redeploya (1-3 min). Stock, reseñas, calificación, ventas y pedidos se actualizan <b>en tiempo real</b>.</p>' +
          '<button class="btn btn--rojo" id="btn-publicar-2"><i class="bi bi-cloud-arrow-up"></i> Publicar cambios ahora</button>' +
        "</div>" +
        '<div class="card">' +
          "<h2>Mantenimiento</h2>" +
          '<p class="muted">' + (mantActivo
            ? "La tienda pública está en <b>mantenimiento</b>: solo tú (administrador) puedes verla."
            : "La tienda está <b>visible</b> para todos los visitantes.") + "</p>" +
          '<button class="btn ' + (mantActivo ? 'btn--ghost' : 'btn--rojo') + '" id="btn-mantenimiento"><i class="bi ' + (mantActivo ? 'bi-play' : 'bi-pause') + '"></i> ' + (mantActivo ? 'Desactivar mantenimiento' : 'Activar mantenimiento') + "</button>" +
        "</div>";
      $("#btn-publicar-2").onclick = function () { $("#btn-publicar").click(); };
      $("#btn-mantenimiento").onclick = async function () {
        try {
          var nuevo = mantActivo ? "false" : "true";
          if (mantoRow) await supa("PATCH", "/rest/v1/Configuracion?id=eq." + mantoRow.id, { valor: nuevo });
          else await supa("POST", "/rest/v1/Configuracion", { clave: "mantenimiento", valor: nuevo });
          toast(nuevo === "true" ? "Mantenimiento activado. Pulsa 'Publicar cambios' para actualizar la tienda." : "Mantenimiento desactivado. Pulsa 'Publicar cambios' para actualizar la tienda.");
          renderDashboard();
        } catch (e) { toast(e.message, false); }
      };
    } catch (e) {
      cont.innerHTML = '<div class="card"><div class="empty">Error: ' + esc(e.message) + "</div></div>";
    }
  }
  function stat(n, label, ico, sec, esDinero) {
    var val = esDinero ? money(n) : nf(n);
    var inner = "<b>" + val + "</b><span><i class='bi " + ico + "'></i> " + esc(label) + "</span>";
    return sec
      ? '<a class="stat stat--link" href="#/' + sec + '">' + inner + "</a>"
      : '<div class="stat">' + inner + "</div>";
  }

  /* ============================== COTIZACIONES ============================== */
  async function renderCotizaciones() {
    var cont = $("#contenido");
    cont.innerHTML = '<div class="card"><p class="muted">Cargando…</p></div>';
    try {
      var lista = await supa("GET", "/rest/v1/Cotizacion?select=*&order=creadoEn.desc");
      var pend = lista.filter(function (c) { return c.estado === "PENDIENTE"; }).length;
      var badgeEstado = { "PENDIENTE": "badge--pend", "EN_REVISION": "badge--env", "COTIZADA": "badge--on", "ACEPTADA": "badge--on", "RECHAZADA": "badge--off" };
      cont.innerHTML =
        '<div class="card"><div class="toolbar"><span class="muted">Solicitudes recibidas del formulario público de la tienda. Pendientes: <b>' + pend + "</b></span></div>" +
        '<table><thead><tr><th>Fecha</th><th>Cliente</th><th>Producto</th><th>Descripción</th><th>Estado</th><th></th></tr></thead><tbody>' +
        lista.map(function (c) {
          return "<tr><td>" + esc(fecha(c.creadoEn)) + "</td><td><b>" + esc(c.nombre) + "</b><br><small class='muted'>" + esc(c.telefono || "") + (c.email ? " · " + esc(c.email) : "") + "</small></td>" +
            "<td>" + esc(c.producto || "—") + "</td>" +
            "<td><small>" + esc(String(c.descripcion || "").slice(0, 80)) + (c.descripcion && c.descripcion.length > 80 ? "…" : "") + "</small></td>" +
            '<td><span class="badge ' + (badgeEstado[c.estado] || "badge--pend") + '">' + esc(c.estado) + "</span></td>" +
            '<td class="actions"><button class="btn btn--ghost btn--sm" data-ver="' + c.id + '" title="Ver"><i class="bi bi-eye"></i></button>' +
            '<button class="btn btn--ghost btn--sm" data-del="' + c.id + '" style="color:var(--rojo)" title="Eliminar"><i class="bi bi-trash3"></i></button></td></tr>';
        }).join("") + (lista.length ? "" : '<tr><td colspan="6" class="empty">Sin solicitudes de cotización</td></tr>') + "</tbody></table></div>";
      $$("[data-ver]", cont).forEach(function (b) { b.onclick = function () { verCotizacion(b.getAttribute("data-ver"), lista); }; });
      $$("[data-del]", cont).forEach(function (b) {
        b.onclick = async function () {
          if (!confirm("¿Eliminar esta solicitud de cotización?")) return;
          try { await supa("DELETE", "/rest/v1/Cotizacion?id=eq." + b.getAttribute("data-del")); toast("Cotización eliminada"); renderCotizaciones(); }
          catch (e) { toast(e.message, false); }
        };
      });
    } catch (e) { cont.innerHTML = errCard(e); }
  }

  function verCotizacion(id, lista) {
    var c = lista.find(function (x) { return x.id === id; });
    if (!c) return;
    var ESTADOS = ["PENDIENTE", "EN_REVISION", "COTIZADA", "ACEPTADA", "RECHAZADA"];
    var body =
      '<div class="row"><div class="field"><label>Nombre</label><p>' + esc(c.nombre) + "</p></div>" +
      '<div class="field"><label>Contacto</label><p>' + esc(c.telefono || "—") + (c.email ? " · " + esc(c.email) : "") + "</p></div></div>" +
      '<div class="row"><div class="field"><label>Producto / servicio</label><p>' + esc(c.producto || "—") + "</p></div>" +
      '<div class="field"><label>Fecha en que lo necesita</label><p>' + esc(c.fecha || "—") + "</p></div></div>" +
      '<div class="row"><div class="field"><label>Cantidad</label><p>' + esc(c.cantidad || "—") + "</p></div>" +
      '<div class="field"><label>Materiales</label><p>' + esc(c.materiales || "—") + "</p></div></div>" +
      fld("Medidas", "<p>" + esc(c.medidas || "—") + "</p>") +
      fld("Descripción del trabajo", "<p>" + esc(c.descripcion) + "</p>") +
      (c.imagen ? '<p><a href="' + esc(c.imagen) + '" target="_blank" rel="noopener"><img src="' + esc(c.imagen) + '" style="max-width:220px;border-radius:10px;border:1px solid var(--linea)"></a></p>' : "") +
      '<div class="field"><label>Estado</label><select id="cot-estado">' + ESTADOS.map(function (s) { return '<option value="' + s + '"' + (c.estado === s ? " selected" : "") + ">" + s + "</option>"; }).join("") + "</select></div>" +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cerrar</button><button class="btn btn--rojo" id="btn-cot-guardar">Guardar estado</button></div>';
    modal("Cotización de " + c.nombre, body);
    $("#btn-cot-guardar").onclick = async function () {
      try {
        await supa("PATCH", "/rest/v1/Cotizacion?id=eq." + c.id, { estado: $("#cot-estado").value });
        cerrarModal(); toast("Estado actualizado"); renderCotizaciones();
      } catch (e) { toast(e.message, false); }
    };
  }

  /* ============================== PRODUCTOS ============================== */
  var productosCache = [];
  var productosCategorias = [];
  var productosCats = {};   // productoId → [slug de categorías]
  async function renderProductos() {
    var cont = $("#contenido");
    cont.innerHTML = '<div class="card"><p class="muted">Cargando…</p></div>';
    try {
      var [prods, cats, rel] = await Promise.all([
        supa("GET", "/rest/v1/Producto?select=*&order=nombre.asc"),
        supa("GET", "/rest/v1/Categoria?select=id,slug,nombre&order=nombre.asc"),
        supa("GET", "/rest/v1/_CategoriaToProducto?select=A,B"),
      ]);
      productosCache = prods;
      productosCategorias = cats;
      var catIdSlug = {};
      cats.forEach(function (c) { catIdSlug[c.id] = c.slug; });
      productosCats = {};
      prods.forEach(function (p) { productosCats[p.id] = []; });
      rel.forEach(function (r) { var s = catIdSlug[r.A]; if (s && productosCats[r.B]) productosCats[r.B].push(s); });
      pintarProductos("", "TODAS", "TODOS");
    } catch (e) { cont.innerHTML = errCard(e); }
  }
  function pintarProductos(q, cat, estado) {
    var cont = $("#contenido");
    var lista = productosCache.filter(function (p) {
      if (q && (p.nombre + " " + (p.slug || "") + " " + (p.keywords || "")).toLowerCase().indexOf(q.toLowerCase()) === -1) return false;
      if (cat && cat !== "TODAS" && (productosCats[p.id] || []).indexOf(cat) === -1) return false;
      if (estado === "ACTIVOS" && !p.activo) return false;
      if (estado === "OCULTOS" && p.activo) return false;
      return true;
    });
    cont.innerHTML =
      '<div class="card">' +
        '<div class="toolbar">' +
          '<input type="search" id="q-prod" placeholder="Buscar producto…" value="' + esc(q) + '">' +
          '<select id="filtro-cat" style="width:auto"><option value="TODAS">Todas las categorías</option>' +
            productosCategorias.map(function (c) { return '<option value="' + esc(c.slug) + '">' + esc(c.nombre) + "</option>"; }).join("") +
          "</select>" +
          '<select id="filtro-estado" style="width:auto"><option value="TODOS">Todos</option><option value="ACTIVOS">Activos</option><option value="OCULTOS">Ocultos</option></select>' +
          '<button class="btn" id="btn-nuevo-prod"><i class="bi bi-plus-lg"></i> Nuevo producto</button>' +
        "</div>" +
        '<table><thead><tr><th>Producto</th><th>Precio</th><th>Stock</th><th>Estado</th><th></th></tr></thead><tbody>' +
        lista.map(function (p) {
          return "<tr><td><b>" + esc(p.nombre) + '</b><br><small class="muted">' + esc(p.slug) + "</small></td>" +
            "<td>" + money(p.precioMinorista) + (p.precioAnterior ? "<br><s>" + money(p.precioAnterior) + "</s>" : "") + "</td>" +
            "<td>" + nf(p.stock) + "</td>" +
            "<td>" + (p.activo ? '<span class="badge badge--on">Activo</span>' : '<span class="badge badge--off">Oculto</span>') +
              (p.destacado ? " <span class='badge badge--env'>Top</span>" : "") +
              (p.nuevo ? " <span class='badge badge--env'>Nuevo</span>" : "") +
              (p.liquidacion ? " <span class='badge badge--pend'>Oferta</span>" : "") + "</td>" +
            '<td class="actions"><button class="btn btn--ghost btn--sm" data-edit="' + p.id + '"><i class="bi bi-pencil"></i></button>' +
            '<button class="btn btn--ghost btn--sm" data-del="' + p.id + '" style="color:var(--rojo)"><i class="bi bi-trash3"></i></button></td></tr>';
        }).join("") +
        (lista.length ? "" : '<tr><td colspan="5" class="empty">Sin resultados</td></tr>') +
        "</tbody></table></div>";

    var buscador = $("#q-prod"), catSel = $("#filtro-cat"), estSel = $("#filtro-estado");
    function refrescar() { pintarProductos(buscador.value, catSel.value, estSel.value); }
    if (buscador) buscador.addEventListener("input", refrescar);
    if (catSel) { catSel.value = cat; catSel.onchange = refrescar; }
    if (estSel) { estSel.value = estado; estSel.onchange = refrescar; }
    var btnN = $("#btn-nuevo-prod"); if (btnN) btnN.onclick = function () { formProducto(null); };
    $$("[data-edit]", cont).forEach(function (b) { b.onclick = function () { formProducto(b.getAttribute("data-edit")); }; });
    $$("[data-del]", cont).forEach(function (b) {
      b.onclick = async function () {
        if (!confirm("¿Eliminar este producto?")) return;
        try { await supa("DELETE", "/rest/v1/Producto?id=eq." + b.getAttribute("data-del")); toast("Producto eliminado"); renderProductos(); }
        catch (e) { toast(e.message, false); }
      };
    });
  }

  async function formProducto(id) {
    var cats = await supa("GET", "/rest/v1/Categoria?select=id,nombre&order=nombre.asc").catch(function () { return []; });
    var p = id ? productosCache.find(function (x) { return x.id === id; }) : null;
    var actuales = [];
    var actualesSubs = [];
    var variantes = [];
    // Subcategorías y su relación con las categorías (para mostrar solo las que
    // corresponden a las categorías principales marcadas).
    var subcatsRel = await Promise.all([
      supa("GET", "/rest/v1/Subcategoria?select=id,nombre&order=nombre.asc").catch(function () { return []; }),
      supa("GET", "/rest/v1/_CategoriaToSubcategoria?select=A,B").catch(function () { return []; }),
    ]);
    var subcats = subcatsRel[0], relCS = subcatsRel[1];
    if (p) {
      actuales = (await supa("GET", "/rest/v1/_CategoriaToProducto?select=A&B=eq." + p.id).catch(function () { return []; }))
        .map(function (r) { return r.A; });
      actualesSubs = (await supa("GET", "/rest/v1/_ProductoToSubcategoria?select=B&A=eq." + p.id).catch(function () { return []; }))
        .map(function (r) { return r.B; });
      variantes = await supa("GET", "/rest/v1/Variante?select=talla,color,stock,precio,precioDistribuidor,imagen,imagen_personalizacion,print_area,areas_campos&productoId=eq." + p.id).catch(function () { return []; });
    }
    var body =
      '<form id="f-prod">' +
      '<div class="row"><div class="field"><label>Nombre *</label>' + input("nombre", p ? p.nombre : "") + "</div>" +
      '<div class="field"><label>Slug <span class="hint">(se genera solo si lo dejas vacío)</span></label>' + input("slug", p ? p.slug : "") + "</div></div>" +
      fld("Descripción", area("descripcion", p ? p.descripcion : "", 3)) +
      '<div class="row">' +
        '<div class="field"><label></label>' + check("usarVariantes", variantes.length > 0, "Este producto usa variantes (el precio, stock y fotos dependen de la talla/color)") + "</div>" +
        '<div class="field"><label></label>' + check("personalizable", p ? p.personalizable : false, "Producto personalizable (el cliente escribe su texto)") + "</div>" +
      "</div>" +
      '<div id="campos-base">' +
        '<div class="row">' +
          fld("Precio minorista (MXN) <span class=hint>(si usas variantes se toma el menor)</span>", input("precioMinorista", p ? p.precioMinorista : "", "number")) +
          fld("Precio distribuidor (MXN) <span class=hint>(solo distribuidores)</span>", input("precioDistribuidor", p ? (p.precioDistribuidor || "") : "", "number")) +
        "</div>" +
        fld("Precio anterior (oferta)", input("precioAnterior", p ? (p.precioAnterior || "") : "", "number")) +
        fld("Stock <span class=hint>(si usas variantes se suma solo)</span>", input("stock", p ? p.stock : 0, "number")) +
        '<div class="row">' +
          fld("Colores", tagInput("colores", p ? p.colores : [], "Ej. Rojo")) +
          fld("Tallas / tamaños", tagInput("tallas", p ? p.tallas : [], "Ej. 30 cm")) +
        "</div>" +
      "</div>" +
      '<div class="row">' +
        fld("Vendidos", input("vendidos", p ? p.vendidos : 0, "number")) +
        fld("Calificación (0-5) <span class=hint>(deja en blanco para mostrar las calificaciones reales de clientes)</span>", input("calificacion", p ? (p.calificacion || "") : "", "number")) +
      "</div>" +
      fld("Características <span class=hint>(una por línea)</span>", area("caracteristicas", p ? (p.caracteristicas || []).join("\n") : "", 4)) +
      fld("Stock y precio por variante <span class=hint>(opcional: una fila por talla/color. Precio cliente + precio distribuidor + stock + foto de esa variante)</span>", '<div id="variantes"></div>') +
      fld("Campos de personalización <span class=hint>(define los campos que llenará el cliente. La imagen en blanco y la ubicación de cada campo se configuran DENTRO de cada variante)</span>", '<div id="personalizacion-campos"></div>') +
      fld("Palabras clave (imágenes)", input("keywords", p ? p.keywords : "")) +
      fld("Imágenes del producto (1-5) <span class=hint>(la primera es la principal; súbelas desde aquí)</span>",
        '<div id="galeria"></div>') +
      fld("Categorías", '<div class="chips">' + cats.map(function (c) {
        return '<label><input type="checkbox" name="cat" value="' + c.id + '"' + (actuales.indexOf(c.id) > -1 ? " checked" : "") + "> " + esc(c.nombre) + "</label>";
      }).join("") + "</div>") +
      fld("Subcategorías <span class=hint>(aparecen las de las categorías marcadas arriba)</span>", '<div class="chips" id="subcats-chips"></div>') +
      '<div class="row row--3">' +
        check("destacado", p ? p.destacado : false, "Destacado (Top)") +
        check("nuevo", p ? p.nuevo : false, "Nuevo") +
        check("liquidacion", p ? p.liquidacion : false, "En oferta") +
      "</div>" +
      '<div class="row"><div class="field"><label></label>' + check("activo", p ? p.activo !== false : true, "Activo (visible en la tienda)") + "</div></div>" +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cancelar</button><button class="btn btn--rojo" type="submit">Guardar</button></div>' +
      "</form>";
    modal(p ? "Editar producto" : "Nuevo producto", body, true);
    // Toggle: si usa variantes, oculta precio/stock/colores/tallas base (se derivan de las variantes)
    var cbUsarVar = $('input[name="usarVariantes"]');
    function toggleVar() {
      var on = cbUsarVar.checked;
      $("#campos-base").style.display = on ? "none" : "";
    }
    if (cbUsarVar) { cbUsarVar.addEventListener("change", toggleVar); toggleVar(); }
    // Entradas de etiquetas (colores y tallas con chips)
    initTagInput("colores");
    initTagInput("tallas");
    // Galería de imágenes (1-5)
    var imagenesIniciales = p && p.imagenes && p.imagenes.length ? p.imagenes : (p && p.imagen ? [p.imagen] : []);
    var minisIniciales = (p && p.imagenes_mini && p.imagenes_mini.length) ? p.imagenes_mini : [];
    var galeria = initGaleria(imagenesIniciales, minisIniciales);

    // Subcategorías disponibles según las categorías principales marcadas.
    function pintarSubcats() {
      var el = $("#subcats-chips");
      if (!el) return;
      var sel = $$('input[name="cat"]:checked').map(function (c) { return c.value; });
      var disp = subcats.filter(function (s) {
        return relCS.some(function (r) { return sel.indexOf(r.A) > -1 && r.B === s.id; });
      });
      el.innerHTML = disp.length
        ? disp.map(function (s) {
            return '<label><input type="checkbox" name="subcat" value="' + s.id + '"' + (actualesSubs.indexOf(s.id) > -1 ? " checked" : "") + "> " + esc(s.nombre) + "</label>";
          }).join("")
        : '<span class="hint" style="font-size:.8rem">Marca una categoría para ver sus subcategorías.</span>';
    }
    $("#f-prod").addEventListener("change", function (e) { if (e.target && e.target.name === "cat") pintarSubcats(); });
    pintarSubcats();

    // Campos de personalización (definiciones) + variantes (cada una con su
    // imagen en blanco y sus áreas por campo).
    var cbPersonalizable = $('input[name="personalizable"]');
    var variantesEditor = null;
    var camposPersEditor = initCamposPersonalizacion(p ? (p.personalizacion_campos || []) : [], function () {
      if (variantesEditor && variantesEditor.refrescarAreas) variantesEditor.refrescarAreas();
    });
    function crearEditorVariantes() {
      var actuales = variantesEditor ? variantesEditor.getValor() : variantes;
      variantesEditor = initVariantes(actuales, cbPersonalizable ? cbPersonalizable.checked : false, function () { return camposPersEditor.getValor(); });
    }
    crearEditorVariantes();
    function toggleCamposPers() {
      var on = cbPersonalizable ? cbPersonalizable.checked : false;
      var el = $("#personalizacion-campos"); if (el) el.closest(".field").style.display = on ? "" : "none";
    }
    toggleCamposPers();
    if (cbPersonalizable) cbPersonalizable.addEventListener("change", function () { toggleCamposPers(); crearEditorVariantes(); });

    $("#f-prod").addEventListener("submit", async function (e) {
      e.preventDefault();
      var f = new FormData(e.target);
      var varRows = variantesEditor ? variantesEditor.getValor() : [];
      var datos = {
        nombre: f.get("nombre"), slug: f.get("slug") || slugify(f.get("nombre")),
        descripcion: f.get("descripcion") || "",
        precioMinorista: Number(f.get("precioMinorista")) || 0,
        precioDistribuidor: f.get("precioDistribuidor") ? Number(f.get("precioDistribuidor")) : null,
        precioAnterior: f.get("precioAnterior") ? Number(f.get("precioAnterior")) : null,
        stock: Number(f.get("stock")) || 0, vendidos: Number(f.get("vendidos")) || 0,
        calificacion: Number(f.get("calificacion")) || 0,
        colores: arrJoin(f.get("colores")), tallas: arrJoin(f.get("tallas")),
        caracteristicas: listSplit(f.get("caracteristicas")), keywords: f.get("keywords") || null,
        imagenes: galeria ? galeria.getUrls() : [],
        imagenes_mini: galeria ? galeria.getMinis() : [],
        imagen: (galeria && galeria.getUrls()[0]) || null,
        imagen_personalizacion: null,
        imagenes_personalizacion: [],
        personalizable: !!f.get("personalizable"),
        personalizacion_campos: camposPersEditor ? camposPersEditor.getValor() : [],
        print_area: null,
        print_areas: [],
        destacado: !!f.get("destacado"), nuevo: !!f.get("nuevo"), liquidacion: !!f.get("liquidacion"),
        activo: !!f.get("activo"),
      };
      // Auto-sincroniza tallas/colores de las variantes al producto (para que se puedan elegir en la ficha)
      varRows.forEach(function (v) {
        if (v.talla && datos.tallas.indexOf(v.talla) === -1) datos.tallas.push(v.talla);
        if (v.color && datos.colores.indexOf(v.color) === -1) datos.colores.push(v.color);
      });
      // Si usa variantes: stock = suma de las variantes y precio = el menor
      var cbUsar = $('input[name="usarVariantes"]');
      if (cbUsar && cbUsar.checked && varRows.length) {
        var sumStock = 0, minP = null, minPd = null;
        varRows.forEach(function (v) {
          sumStock += (v.stock || 0);
          if (v.precio != null && (minP == null || v.precio < minP)) minP = v.precio;
          if (v.precioDistribuidor != null && (minPd == null || v.precioDistribuidor < minPd)) minPd = v.precioDistribuidor;
        });
        datos.stock = sumStock;
        if (minP != null) datos.precioMinorista = minP;
        datos.precioDistribuidor = minPd;
      }
      if (!datos.nombre) { toast("El nombre es obligatorio", false); return; }
      try {
        var pid;
        if (p) { await supa("PATCH", "/rest/v1/Producto?id=eq." + p.id, datos); pid = p.id; }
        else { var creado = await supa("POST", "/rest/v1/Producto", datos); pid = creado[0].id; }
        // categorías
        await supa("DELETE", "/rest/v1/_CategoriaToProducto?B=eq." + pid).catch(function () {});
        var catsSel = $$('input[name="cat"]:checked').map(function (c) { return c.value; });
        for (var i = 0; i < catsSel.length; i++) {
          await supa("POST", "/rest/v1/_CategoriaToProducto", { A: catsSel[i], B: pid });
        }
        // subcategorías
        await supa("DELETE", "/rest/v1/_ProductoToSubcategoria?A=eq." + pid).catch(function () {});
        var subsSel = $$('input[name="subcat"]:checked').map(function (s) { return s.value; });
        for (var k = 0; k < subsSel.length; k++) {
          await supa("POST", "/rest/v1/_ProductoToSubcategoria", { A: pid, B: subsSel[k] });
        }
        // variantes (desde el editor de filas)
        await supa("DELETE", "/rest/v1/Variante?productoId=eq." + pid).catch(function () {});
        for (var j = 0; j < varRows.length; j++) {
          await supa("POST", "/rest/v1/Variante", { productoId: pid, talla: varRows[j].talla, color: varRows[j].color, stock: varRows[j].stock, precio: varRows[j].precio, precioDistribuidor: varRows[j].precioDistribuidor || null, imagen: varRows[j].imagen || null, imagen_personalizacion: varRows[j].imagen_personalizacion || null, print_area: varRows[j].print_area || null, areas_campos: varRows[j].areas_campos || null });
        }
        cerrarModal(); toast("Producto guardado. Pulsa 'Publicar cambios' para actualizar la tienda.");
        renderProductos();
      } catch (err) { toast(err.message, false); }
    });
  }

  /* ============================== CATEGORÍAS ============================== */
  var categoriasCache = [];
  // La barra lateral tiene "espacios": cada grupo (encabezado) y cada categoría
  // ocupan un espacio. El máximo es 44 sumando grupos + categorías.
  // `categoria` (opcional) proyecta un cambio: { id?, grupo, enSidebar }.
  function espaciosSidebar(categoria) {
    var cats = categoriasCache.filter(function (c) { return c.enSidebar !== false; });
    if (categoria && categoria.id) cats = cats.filter(function (x) { return x.id !== categoria.id; });
    if (categoria && categoria.enSidebar) cats.push(categoria);
    var grupos = {};
    cats.forEach(function (c) { grupos[c.grupo || "producto"] = true; });
    return { categorias: cats.length, grupos: Object.keys(grupos).length, total: cats.length + Object.keys(grupos).length };
  }
  function cabeEnSidebar(categoria) {
    return espaciosSidebar(categoria).total <= 44;
  }
  async function renderCategorias() {
    var cont = $("#contenido");
    try {
      categoriasCache = await supa("GET", "/rest/v1/Categoria?select=*&order=orden.asc");
      var e = espaciosSidebar();
      cont.innerHTML =
        '<div class="card"><div class="toolbar"><button class="btn" id="btn-nueva-cat"><i class="bi bi-plus-lg"></i> Nueva categoría</button>' +
        '<span class="muted">Usa ↑↓ para ordenar; activa "Menú" o "Lateral". En la barra lateral: <b>' + e.total + '</b> / 44 (' + e.categorias + ' categorías + ' + e.grupos + ' grupos)</span></div>' +
        '<table><thead><tr><th>Nombre</th><th>Grupo</th><th>Menú</th><th>Lateral</th><th>Orden</th><th></th></tr></thead><tbody>' +
        categoriasCache.map(function (c) {
          return "<tr><td><b>" + esc(c.nombre) + "</b> " + esc(c.emoji || "") + '<br><small class="muted">' + esc(c.slug) + "</small></td>" +
            "<td>" + esc(c.grupo || "producto") + "</td>" +
            '<td><button class="btn btn--sm ' + (c.enNav ? "btn--ok" : "btn--ghost") + '" data-toggle="enNav" data-id="' + c.id + '">' + (c.enNav ? "Sí" : "No") + "</button></td>" +
            '<td><button class="btn btn--sm ' + (c.enSidebar !== false ? "btn--ok" : "btn--ghost") + '" data-toggle="enSidebar" data-id="' + c.id + '">' + (c.enSidebar !== false ? "Sí" : "No") + "</button></td>" +
            '<td><button class="btn btn--ghost btn--sm" data-mover="' + c.id + '" data-dir="-1"><i class="bi bi-arrow-up"></i></button>' +
            '<button class="btn btn--ghost btn--sm" data-mover="' + c.id + '" data-dir="1"><i class="bi bi-arrow-down"></i></button></td>' +
            '<td class="actions"><button class="btn btn--ghost btn--sm" data-edit="' + c.id + '"><i class="bi bi-pencil"></i></button>' +
            '<button class="btn btn--ghost btn--sm" data-del="' + c.id + '" style="color:var(--rojo)"><i class="bi bi-trash3"></i></button></td></tr>';
        }).join("") + "</tbody></table></div>";
      $("#btn-nueva-cat").onclick = function () { formCategoria(null); };
      $$("[data-edit]", cont).forEach(function (b) { b.onclick = function () { formCategoria(b.getAttribute("data-edit")); }; });
      $$("[data-toggle]", cont).forEach(function (b) {
        b.onclick = async function () {
          var id = b.getAttribute("data-id"), campo = b.getAttribute("data-toggle");
          var c = categoriasCache.find(function (x) { return x.id === id; });
          if (!c) return;
          var nuevo = !(c[campo] !== false);
          // El límite de 44 cuenta grupos + categorías de la barra lateral.
          if (campo === "enSidebar" && nuevo) {
            if (!cabeEnSidebar({ id: c.id, grupo: c.grupo, enSidebar: true })) { toast("Máximo 44 espacios en la barra lateral (grupos + categorías)", false); return; }
          }
          try {
            var d = {}; d[campo] = nuevo;
            await supa("PATCH", "/rest/v1/Categoria?id=eq." + id, d);
            toast("Categoría actualizada"); renderCategorias();
          } catch (e) { toast(e.message, false); }
        };
      });
      $$("[data-mover]", cont).forEach(function (b) {
        b.onclick = async function () {
          var id = b.getAttribute("data-mover"), dir = +b.getAttribute("data-dir");
          var idx = categoriasCache.findIndex(function (x) { return x.id === id; });
          var j = idx + dir;
          if (j < 0 || j >= categoriasCache.length) return;
          var tmp = categoriasCache[idx].orden; categoriasCache[idx].orden = categoriasCache[j].orden; categoriasCache[j].orden = tmp;
          try {
            await supa("PATCH", "/rest/v1/Categoria?id=eq." + categoriasCache[idx].id, { orden: categoriasCache[idx].orden });
            await supa("PATCH", "/rest/v1/Categoria?id=eq." + categoriasCache[j].id, { orden: categoriasCache[j].orden });
            renderCategorias();
          } catch (e) { toast(e.message, false); }
        };
      });
      $$("[data-del]", cont).forEach(function (b) {
        b.onclick = async function () {
          if (!confirm("¿Eliminar esta categoría?")) return;
          try { await supa("DELETE", "/rest/v1/Categoria?id=eq." + b.getAttribute("data-del")); toast("Categoría eliminada"); renderCategorias(); }
          catch (e) { toast(e.message, false); }
        };
      });
    } catch (e) { cont.innerHTML = errCard(e); }
  }
  function formCategoria(id) {
    var c = id ? categoriasCache.find(function (x) { return x.id === id; }) : null;
    var body =
      '<form id="f-cat">' +
      '<div class="row"><div class="field"><label>Nombre *</label>' + input("nombre", c ? c.nombre : "") + "</div>" +
      '<div class="field"><label>Slug</label>' + input("slug", c ? c.slug : "") + "</div></div>" +
      '<div class="row">' +
        '<div class="field"><label>Grupo <span class=hint>(escribe uno nuevo para crear un grupo)</span></label>' +
          '<input name="grupo" list="grupos-lista" value="' + esc(c ? c.grupo : "producto") + '">' +
          '<datalist id="grupos-lista">' + categoriasCache.map(function (x) { return x.grupo; }).filter(Boolean).filter(function (v, i, a) { return a.indexOf(v) === i; }).map(function (g) { return '<option value="' + esc(g) + '">'; }).join("") + "</datalist></div>" +
        '<div class="field"><label>Emoji</label>' + input("emoji", c ? c.emoji : "🎁") + "</div>" +
      "</div>" +
      '<div class="row">' +
        '<div class="field"><label>Época <span class=hint>(elige o escribe)</span></label>' +
          '<input name="epoca" list="epocas-lista" value="' + esc(c ? c.epoca : "") + '">' +
          '<datalist id="epocas-lista">' +
            ["Todo el año", "Navidad · Nov-Dic", "Año Nuevo · Dic-Ene", "Amor y Amistad · Feb", "Día de las Madres · May", "Día del Padre · Jun", "Graduación · Jun-Jul", "Día de Muertos · Oct-Nov", "Primavera", "Verano", "Otoño", "Invierno"].map(function (x) { return '<option value="' + esc(x) + '">'; }).join("") +
          "</datalist></div>" +
        fld("Orden", input("orden", c ? c.orden : 0, "number")) +
      "</div>" +
      fld("Imagen de la categoría <span class=hint>(se muestra al entrar a la categoría)</span>",
        '<input type="file" id="up-cat-img" accept="image/*">' +
        '<input type="hidden" name="imagen" id="cat-imagen" value="' + esc(c ? (c.imagen || "") : "") + '">' +
        '<img id="cat-preview" style="max-width:200px;max-height:120px;margin-top:8px;border-radius:8px;' + (c && c.imagen ? "" : "display:none") + '" src="' + esc(c ? (c.imagen || "") : "") + '">') +
      fld("Descripción", area("descripcion", c ? c.descripcion : "", 2)) +
      fld("Palabras clave (imágenes)", input("keywords", c ? c.keywords : "")) +
      check("enNav", c ? c.enNav !== false : true, "Mostrar en la barra de navegación") +
      check("enSidebar", c ? c.enSidebar !== false : true, "Mostrar en la barra lateral") +
      check("activo", c ? c.activo !== false : true, "Activa") +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cancelar</button><button class="btn btn--rojo" type="submit">Guardar</button></div>' +
      "</form>";
    modal(c ? "Editar categoría" : "Nueva categoría", body);
    $("#up-cat-img").addEventListener("change", function () {
      var file = this.files[0]; if (!file) return;
      var lector = new FileReader();
      lector.onload = async function () {
        try {
          var res = await fetch("/api/upload", { method: "POST", headers: authHeaders(), body: JSON.stringify({ base64: lector.result, nombre: file.name, tipo: "categorias" }) });
          var d = await res.json();
          if (d.ok && d.url) {
            $("#cat-imagen").value = d.url;
            var pv = $("#cat-preview"); if (pv) { pv.src = d.url; pv.style.display = ""; }
          } else toast(d.error || "Error al subir", false);
        } catch (e) { toast("Error de conexión", false); }
      };
      lector.readAsDataURL(file);
    });
    $("#f-cat").addEventListener("submit", async function (e) {
      e.preventDefault();
      var f = new FormData(e.target);
      var datos = {
        nombre: f.get("nombre"), slug: f.get("slug") || slugify(f.get("nombre")),
        descripcion: f.get("descripcion") || null, grupo: f.get("grupo"), emoji: f.get("emoji") || "🎁",
        epoca: f.get("epoca") || null, orden: Number(f.get("orden")) || 0, imagen: f.get("imagen") || null,
        keywords: f.get("keywords") || null, enNav: !!f.get("enNav"), enSidebar: !!f.get("enSidebar"), activo: !!f.get("activo"),
      };
      if (!datos.nombre) { toast("El nombre es obligatorio", false); return; }
      // El límite de 44 cuenta grupos + categorías de la barra lateral.
      if (datos.enSidebar && !cabeEnSidebar({ id: c ? c.id : undefined, grupo: datos.grupo, enSidebar: true })) {
        toast("Máximo 44 espacios en la barra lateral (grupos + categorías)", false); return;
      }
      try {
        if (c) await supa("PATCH", "/rest/v1/Categoria?id=eq." + c.id, datos);
        else await supa("POST", "/rest/v1/Categoria", datos);
        cerrarModal(); toast("Categoría guardada"); renderCategorias();
      } catch (err) { toast(err.message, false); }
    });
  }

  /* ============================== SUBCATEGORÍAS ============================== */
  var ICONOS_BS = ["bi-tag","bi-star","bi-heart","bi-gift","bi-flower1","bi-tree","bi-snow","bi-cup-hot","bi-lamp","bi-house","bi-people","bi-briefcase","bi-backpack","bi-mortarboard","bi-balloon","bi-chat-heart","bi-palette","bi-brush","bi-scissors","bi-tools","bi-truck","bi-box-seam","bi-phone","bi-camera","bi-music-note","bi-controller","bi-trophy","bi-gem","bi-egg","bi-cake2"];
  var subcategoriasCache = [];
  var subcatsCats = [];
  var subcatsRel = {};   // subId → [nombre de categoría]
  async function renderSubcategorias() {
    var cont = $("#contenido");
    cont.innerHTML = '<div class="card"><p class="muted">Cargando…</p></div>';
    try {
      var [subs, cats, rel] = await Promise.all([
        supa("GET", "/rest/v1/Subcategoria?select=*&order=nombre.asc"),
        supa("GET", "/rest/v1/Categoria?select=id,nombre&order=nombre.asc"),
        supa("GET", "/rest/v1/_CategoriaToSubcategoria?select=A,B"),
      ]);
      subcategoriasCache = subs;
      subcatsCats = cats;
      var catNombre = {};
      cats.forEach(function (c) { catNombre[c.id] = c.nombre; });
      subcatsRel = {};
      subs.forEach(function (s) { subcatsRel[s.id] = []; });
      rel.forEach(function (r) { if (subcatsRel[r.B] && catNombre[r.A]) subcatsRel[r.B].push(catNombre[r.A]); });
      pintarSubcategorias("", "TODAS");
    } catch (e) { cont.innerHTML = errCard(e); }
  }
  function pintarSubcategorias(q, catFiltro) {
    var cont = $("#contenido");
    var lista = subcategoriasCache.filter(function (s) {
      if (q && (s.nombre + " " + s.slug).toLowerCase().indexOf(q.toLowerCase()) === -1) return false;
      if (catFiltro !== "TODAS" && (subcatsRel[s.id] || []).indexOf(catFiltro) === -1) return false;
      return true;
    });
    cont.innerHTML =
      '<div class="card"><div class="toolbar">' +
        '<button class="btn" id="btn-nueva-sub"><i class="bi bi-plus-lg"></i> Nueva subcategoría</button>' +
        '<input type="search" id="q-subs" placeholder="Buscar subcategoría…" value="' + esc(q) + '">' +
        '<select id="filtro-subs-cat" style="width:auto"><option value="TODAS">Todas las categorías</option>' +
          subcatsCats.map(function (c) { return '<option value="' + esc(c.nombre) + '">' + esc(c.nombre) + "</option>"; }).join("") +
        "</select>" +
      "</div>" +
      '<table><thead><tr><th>Nombre</th><th>Categorías</th><th>Orden</th><th>Estado</th><th></th></tr></thead><tbody>' +
      lista.map(function (s) {
        var cats = (subcatsRel[s.id] || []).map(function (n) { return '<span class="tag">' + esc(n) + "</span>"; }).join(" ") || '<span class="muted">—</span>';
        return "<tr><td><b>" + esc(s.nombre) + "</b><br><small class='muted'>" + esc(s.slug) + "</small></td>" +
          "<td>" + cats + "</td><td>" + s.orden + "</td>" +
          "<td>" + (s.activo !== false ? '<span class="badge badge--on">Activa</span>' : '<span class="badge badge--off">Inactiva</span>') + "</td>" +
          '<td class="actions"><button class="btn btn--ghost btn--sm" data-edit="' + s.id + '"><i class="bi bi-pencil"></i></button>' +
          '<button class="btn btn--ghost btn--sm" data-del="' + s.id + '" style="color:var(--rojo)"><i class="bi bi-trash3"></i></button></td></tr>';
      }).join("") + (lista.length ? "" : '<tr><td colspan="5" class="empty">Sin resultados</td></tr>') + "</tbody></table></div>";
    $("#btn-nueva-sub").onclick = function () { formSubcategoria(null); };
    var qEl = $("#q-subs"), cEl = $("#filtro-subs-cat");
    function refrescar() { pintarSubcategorias(qEl.value, cEl.value); }
    if (qEl) qEl.addEventListener("input", refrescar);
    if (cEl) { cEl.value = catFiltro; cEl.onchange = refrescar; }
    $$("[data-edit]", cont).forEach(function (b) { b.onclick = function () { formSubcategoria(b.getAttribute("data-edit")); }; });
    $$("[data-del]", cont).forEach(function (b) {
      b.onclick = async function () {
        if (!confirm("¿Eliminar esta subcategoría?")) return;
        try { await supa("DELETE", "/rest/v1/Subcategoria?id=eq." + b.getAttribute("data-del")); toast("Subcategoría eliminada"); renderSubcategorias(); }
        catch (e) { toast(e.message, false); }
      };
    });
  }
  async function formSubcategoria(id) {
    var cats = await supa("GET", "/rest/v1/Categoria?select=id,nombre&order=nombre.asc").catch(function () { return []; });
    var s = id ? subcategoriasCache.find(function (x) { return x.id === id; }) : null;
    var actuales = [];
    if (s) {
      actuales = (await supa("GET", "/rest/v1/_CategoriaToSubcategoria?select=A&B=eq." + s.id).catch(function () { return []; }))
        .map(function (r) { return r.A; });
    }
    var body =
      '<form id="f-sub">' +
      '<div class="row"><div class="field"><label>Nombre *</label>' + input("nombre", s ? s.nombre : "") + "</div>" +
      '<div class="field"><label>Slug</label>' + input("slug", s ? s.slug : "") + "</div></div>" +
      '<div class="row">' +
        '<div class="field"><label>Icono de Bootstrap</label><select name="icono" style="width:100%">' +
          ICONOS_BS.map(function (ico) { return '<option value="' + ico + '"' + ((s ? s.icono : "bi-tag") === ico ? " selected" : "") + ">" + ico + "</option>"; }).join("") +
        "</select></div>" +
        fld("Orden", input("orden", s ? s.orden : 0, "number")) +
      "</div>" +
      fld("O sube tu propio icono <span class=hint>(PNG o SVG · recomendado 64×64 px · fondo transparente · máx 256 px)</span>",
        '<input type="file" id="up-sub-icono" accept="image/png,image/svg+xml">' +
        '<input type="hidden" name="iconoImagen" id="sub-iconoImagen" value="' + esc(s ? (s.iconoImagen || "") : "") + '">' +
        '<img id="sub-icono-preview" style="width:40px;height:40px;object-fit:contain;margin-top:8px;' + (s && s.iconoImagen ? "" : "display:none") + '" src="' + esc(s ? (s.iconoImagen || "") : "") + '">') +
      fld("Categorías donde aparece", '<div class="chips">' + cats.map(function (c) {
        return '<label><input type="checkbox" name="cat" value="' + c.id + '"' + (actuales.indexOf(c.id) > -1 ? " checked" : "") + "> " + esc(c.nombre) + "</label>";
      }).join("") + "</div>") +
      check("activo", s ? s.activo !== false : true, "Activa") +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cancelar</button><button class="btn btn--rojo" type="submit">Guardar</button></div>' +
      "</form>";
    modal(s ? "Editar subcategoría" : "Nueva subcategoría", body);
    $("#up-sub-icono").addEventListener("change", function () {
      var file = this.files[0]; if (!file) return;
      var lector = new FileReader();
      lector.onload = async function () {
        try {
          var res = await fetch("/api/upload", { method: "POST", headers: authHeaders(), body: JSON.stringify({ base64: lector.result, nombre: file.name, tipo: "iconos" }) });
          var d = await res.json();
          if (d.ok && d.url) {
            $("#sub-iconoImagen").value = d.url;
            var pv = $("#sub-icono-preview"); if (pv) { pv.src = d.url; pv.style.display = ""; }
          } else toast(d.error || "Error al subir", false);
        } catch (e) { toast("Error de conexión", false); }
      };
      lector.readAsDataURL(file);
    });
    $("#f-sub").addEventListener("submit", async function (e) {
      e.preventDefault();
      var f = new FormData(e.target);
      var datos = { nombre: f.get("nombre"), slug: f.get("slug") || slugify(f.get("nombre")), icono: f.get("icono") || "bi-tag", iconoImagen: f.get("iconoImagen") || null, orden: Number(f.get("orden")) || 0, activo: !!f.get("activo") };
      if (!datos.nombre) { toast("El nombre es obligatorio", false); return; }
      // Las subcategorías no ocupan espacios en la barra lateral: sin límite de 44.
      try {
        var sid;
        if (s) { await supa("PATCH", "/rest/v1/Subcategoria?id=eq." + s.id, datos); sid = s.id; }
        else { var creado = await supa("POST", "/rest/v1/Subcategoria", datos); sid = creado[0].id; }
        await supa("DELETE", "/rest/v1/_CategoriaToSubcategoria?B=eq." + sid).catch(function () {});
        var catsSel = $$('input[name="cat"]:checked').map(function (c) { return c.value; });
        for (var i = 0; i < catsSel.length; i++) await supa("POST", "/rest/v1/_CategoriaToSubcategoria", { A: catsSel[i], B: sid });
        cerrarModal(); toast("Subcategoría guardada"); renderSubcategorias();
      } catch (err) { toast(err.message, false); }
    });
  }

  /* ============================== BANNERS ============================== */
  var bannersCache = [];
  var bannersCats = [];
  var bannersSubs = [];
  async function renderBanners() {
    var cont = $("#contenido");
    cont.innerHTML = '<div class="card"><p class="muted">Cargando…</p></div>';
    try {
      var [banners, cats, subs] = await Promise.all([
        supa("GET", "/rest/v1/Banner?select=*&order=orden.asc"),
        supa("GET", "/rest/v1/Categoria?select=id,nombre,slug&order=nombre.asc"),
        supa("GET", "/rest/v1/Subcategoria?select=id,nombre,slug&order=nombre.asc"),
      ]);
      bannersCache = banners;
      bannersCats = cats;
      bannersSubs = subs;
      pintarBanners();
    } catch (e) { cont.innerHTML = errCard(e); }
  }
  function nombreBannerEnlace(b) {
    var link = b.enlace || "";
    var catM = /cat=([\w-]+)/.exec(link);
    var subM = /sub=([\w-]+)/.exec(link);
    if (subM) { var s = bannersSubs.find(function (x) { return x.slug === subM[1]; }); if (s) return "Subcategoría: " + s.nombre; }
    if (catM) { var c = bannersCats.find(function (x) { return x.slug === catM[1]; }); if (c) return "Categoría: " + c.nombre; }
    return link || "—";
  }
  function pintarBanners() {
    var cont = $("#contenido");
    var activos = bannersCache.filter(function (b) { return b.activo; }).length;
    cont.innerHTML =
      '<div class="card"><div class="toolbar">' +
        '<button class="btn" id="btn-nuevo-ban"><i class="bi bi-plus-lg"></i> Nuevo banner</button>' +
        '<span class="muted">Activos: <b>' + activos + '</b> / 11 · ↑↓ ordena · clic en el estado para activar/ocultar.</span>' +
      "</div>" +
      '<table><thead><tr><th>Banner</th><th>Enlaza a</th><th>Tema</th><th>Orden</th><th>Estado</th><th></th></tr></thead><tbody>' +
      bannersCache.map(function (b, i) {
        return "<tr><td><b>" + esc(b.titulo) + '</b><br><small class="muted">' + esc(b.boton || "") + "</small></td>" +
          "<td><small>" + esc(nombreBannerEnlace(b)) + "</small></td>" +
          "<td>" + (b.tema === "azul" ? "🔵 Azul" : "🔴 Rojo") + "</td>" +
          '<td><button class="btn btn--ghost btn--sm" data-mover="' + b.id + '" data-dir="-1"' + (i === 0 ? " disabled" : "") + '><i class="bi bi-arrow-up"></i></button>' +
          '<button class="btn btn--ghost btn--sm" data-mover="' + b.id + '" data-dir="1"' + (i === bannersCache.length - 1 ? " disabled" : "") + '><i class="bi bi-arrow-down"></i></button></td>' +
          '<td><button class="btn btn--sm ' + (b.activo ? "btn--ok" : "btn--ghost") + '" data-toggle="' + b.id + '">' + (b.activo ? "Activo" : "Oculto") + "</button></td>" +
          '<td class="actions"><button class="btn btn--ghost btn--sm" data-edit="' + b.id + '"><i class="bi bi-pencil"></i></button>' +
          '<button class="btn btn--ghost btn--sm" data-del="' + b.id + '" style="color:var(--rojo)"><i class="bi bi-trash3"></i></button></td></tr>';
      }).join("") + (bannersCache.length ? "" : '<tr><td colspan="6" class="empty">Sin banners</td></tr>') + "</tbody></table></div>";

    $("#btn-nuevo-ban").onclick = function () { formBanner(null); };
    $$("[data-edit]", cont).forEach(function (b) { b.onclick = function () { formBanner(b.getAttribute("data-edit")); }; });
    $$("[data-toggle]", cont).forEach(function (b) {
      b.onclick = async function () {
        var id = b.getAttribute("data-toggle");
        var ban = bannersCache.find(function (x) { return x.id === id; });
        if (!ban) return;
        if (!ban.activo) {
          var nAct = bannersCache.filter(function (x) { return x.activo; }).length;
          if (nAct >= 11) { toast("Solo puedes tener 11 banners activos. Desactiva uno primero.", false); return; }
        }
        try {
          await supa("PATCH", "/rest/v1/Banner?id=eq." + id, { activo: !ban.activo });
          toast("Banner actualizado"); renderBanners();
        } catch (e) { toast(e.message, false); }
      };
    });
    $$("[data-mover]", cont).forEach(function (b) {
      b.onclick = async function () {
        var id = b.getAttribute("data-mover"), dir = +b.getAttribute("data-dir");
        var idx = bannersCache.findIndex(function (x) { return x.id === id; });
        var j = idx + dir;
        if (j < 0 || j >= bannersCache.length) return;
        var tmp = bannersCache[idx].orden; bannersCache[idx].orden = bannersCache[j].orden; bannersCache[j].orden = tmp;
        try {
          await supa("PATCH", "/rest/v1/Banner?id=eq." + bannersCache[idx].id, { orden: bannersCache[idx].orden });
          await supa("PATCH", "/rest/v1/Banner?id=eq." + bannersCache[j].id, { orden: bannersCache[j].orden });
          renderBanners();
        } catch (e) { toast(e.message, false); }
      };
    });
    $$("[data-del]", cont).forEach(function (b) {
      b.onclick = async function () {
        if (!confirm("¿Eliminar este banner?")) return;
        try { await supa("DELETE", "/rest/v1/Banner?id=eq." + b.getAttribute("data-del")); toast("Banner eliminado"); renderBanners(); }
        catch (e) { toast(e.message, false); }
      };
    });
  }
  async function formBanner(id) {
    var b = id ? bannersCache.find(function (x) { return x.id === id; }) : null;
    var cats = bannersCats.length ? bannersCats : await supa("GET", "/rest/v1/Categoria?select=id,nombre,slug&order=nombre.asc").catch(function () { return []; });
    var subs = bannersSubs.length ? bannersSubs : await supa("GET", "/rest/v1/Subcategoria?select=id,nombre,slug&order=nombre.asc").catch(function () { return []; });
    var link = (b && b.enlace) || "";
    var subM = /sub=([\w-]+)/.exec(link);
    var catM = /cat=([\w-]+)/.exec(link);
    var tipoEnlace = subM ? "sub" : (catM ? "cat" : "ninguno");
    var body =
      '<form id="f-ban">' +
      fld("Título *", input("titulo", b ? b.titulo : "")) +
      fld("Subtítulo", area("subtitulo", b ? b.subtitulo : "", 2)) +
      fld("Imagen del banner <span class=hint>(súbela aquí; si la dejas vacía se usa una foto automática)</span>",
        '<input type="file" id="up-banner-img" accept="image/*">' +
        '<input type="hidden" name="imagen" id="banner-imagen" value="' + esc(b ? (b.imagen || "") : "") + '">' +
        '<img id="banner-preview" style="max-width:200px;max-height:120px;margin-top:8px;border-radius:8px;' + (b && b.imagen ? "" : "display:none") + '" src="' + esc(b ? (b.imagen || "") : "") + '">') +
      '<div class="row">' +
        fld("Texto del botón", input("boton", b ? b.boton : "Ver más")) +
        '<div class="field"><label>Enlaza a</label><select id="banner-tipo" style="width:100%">' +
          '<option value="ninguno"' + (tipoEnlace === "ninguno" ? " selected" : "") + '>Sin enlace</option>' +
          '<option value="cat"' + (tipoEnlace === "cat" ? " selected" : "") + '>Categoría</option>' +
          '<option value="sub"' + (tipoEnlace === "sub" ? " selected" : "") + '>Subcategoría</option>' +
        "</select></div>" +
      "</div>" +
      '<div id="banner-cat" style="display:none"><div class="field"><label>Categoría</label><select name="cat" style="width:100%"><option value="">— Elige —</option>' +
        cats.map(function (c) { return '<option value="' + esc(c.slug) + '"' + (catM && catM[1] === c.slug ? " selected" : "") + '>' + esc(c.nombre) + "</option>"; }).join("") +
      "</select></div></div>" +
      '<div id="banner-sub" style="display:none"><div class="field"><label>Subcategoría</label><select name="sub" style="width:100%"><option value="">— Elige —</option>' +
        subs.map(function (s) { return '<option value="' + esc(s.slug) + '"' + (subM && subM[1] === s.slug ? " selected" : "") + '>' + esc(s.nombre) + "</option>"; }).join("") +
      "</select></div></div>" +
      '<input type="hidden" name="enlace" id="banner-enlace" value="' + esc(link) + '">' +
      '<div class="row">' +
        fld("Etiqueta <span class=hint>(ej. 🎄 Navidad)</span>", input("etiqueta", b ? b.etiqueta : "")) +
        fld("Palabras clave <span class=hint>(solo si no subes imagen)</span>", input("keywords", b ? b.keywords : "")) +
      "</div>" +
      '<div class="row">' +
        fld("Etiqueta de precio <span class=hint>(sello inferior · vacío = automático, ej. Desde $45)</span>", input("chip", b ? (b.chip || "") : "")) +
        check("chipMostrar", b ? b.chipMostrar !== false : true, "Mostrar etiqueta de precio") +
      "</div>" +
      '<div class="row">' +
        fld("Etiqueta de descuento <span class=hint>(esquina superior · vacío = automático, ej. Hasta -18%)</span>", input("off", b ? (b.off || "") : "")) +
        check("offMostrar", b ? b.offMostrar !== false : true, "Mostrar etiqueta de descuento") +
      "</div>" +
      check("trustMostrar", b ? b.trustMostrar !== false : true, "Mostrar confianza del banner") +
      fld("Confianza del banner (máx. 3) <span class=hint>(textos bajo el botón · vacío = por defecto)</span>", '<div id="banner-trust"></div>') +
      '<div class="row">' +
        '<div class="field"><label>Tema</label>' + select("tema", [{ v: "rojo", l: "Rojo" }, { v: "azul", l: "Azul" }], b ? b.tema : "rojo") + "</div>" +
        fld("Orden", input("orden", b ? b.orden : 0, "number")) +
      "</div>" +
      fld("Tipografía <span class=hint>(fuente de los textos del banner)</span>", select("fuente", [
        { v: "", l: "Predeterminada (Fraunces)" },
        { v: "fraunces", l: "Fraunces · serif elegante" },
        { v: "outfit", l: "Outfit · moderna" },
        { v: "serif", l: "Serif clásica (Georgia)" },
        { v: "sans", l: "Sans simple (Arial)" },
        { v: "script", l: "Script · manuscrita" },
        { v: "mono", l: "Monoespaciada" },
      ], b ? (b.fuente || "") : "")) +
      check("activo", b ? b.activo !== false : true, "Activo") +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cancelar</button><button class="btn btn--rojo" type="submit">Guardar</button></div>' +
      "</form>";
    modal(b ? "Editar banner" : "Nuevo banner", body);
    var editorTrust = initBannerTrust(b ? (b.trust || []) : []);

    function actualizarEnlace() {
      var t = $("#banner-tipo").value;
      $("#banner-cat").style.display = t === "cat" ? "" : "none";
      $("#banner-sub").style.display = t === "sub" ? "" : "none";
      var enlace = "";
      if (t === "cat") { var c = $('select[name="cat"]').value; if (c) enlace = "categoria.html?cat=" + c; }
      else if (t === "sub") { var s = $('select[name="sub"]').value; if (s) enlace = "categoria.html?sub=" + s; }
      $("#banner-enlace").value = enlace;
    }
    $("#banner-tipo").onchange = actualizarEnlace;
    $('select[name="cat"]').onchange = actualizarEnlace;
    $('select[name="sub"]').onchange = actualizarEnlace;
    actualizarEnlace();

    // Subir imagen del banner
    $("#up-banner-img").addEventListener("change", function () {
      var file = this.files[0]; if (!file) return;
      var lector = new FileReader();
      lector.onload = async function () {
        try {
          var res = await fetch("/api/upload", { method: "POST", headers: authHeaders(), body: JSON.stringify({ base64: lector.result, nombre: file.name, tipo: "banners" }) });
          var d = await res.json();
          if (d.ok && d.url) {
            $("#banner-imagen").value = d.url;
            var pv = $("#banner-preview"); if (pv) { pv.src = d.url; pv.style.display = ""; }
          } else toast(d.error || "Error al subir", false);
        } catch (e) { toast("Error de conexión", false); }
      };
      lector.readAsDataURL(file);
    });

    $("#f-ban").addEventListener("submit", async function (e) {
      e.preventDefault();
      var f = new FormData(e.target);
      var datos = {
        titulo: f.get("titulo"), subtitulo: f.get("subtitulo") || null, boton: f.get("boton") || "Ver más",
        enlace: f.get("enlace") || null, etiqueta: f.get("etiqueta") || null, keywords: f.get("keywords") || null,
        imagen: f.get("imagen") || null, tema: f.get("tema"), orden: Number(f.get("orden")) || 0, activo: !!f.get("activo"),
        chip: f.get("chip") || null, chipMostrar: !!f.get("chipMostrar"),
        off: f.get("off") || null, offMostrar: !!f.get("offMostrar"),
        trust: editorTrust ? editorTrust.getValor() : [],
        trustMostrar: !!f.get("trustMostrar"),
        fuente: f.get("fuente") || null,
      };
      if (!datos.titulo) { toast("El título es obligatorio", false); return; }
      try {
        if (b) await supa("PATCH", "/rest/v1/Banner?id=eq." + b.id, datos);
        else await supa("POST", "/rest/v1/Banner", datos);
        cerrarModal(); toast("Banner guardado"); renderBanners();
      } catch (err) { toast(err.message, false); }
    });
  }

  /* ============================== BLOG ============================== */
  var blogCache = [];
  async function renderBlog() {
    var cont = $("#contenido");
    try {
      blogCache = await supa("GET", "/rest/v1/Articulo?select=*&order=creadoEn.desc");
      cont.innerHTML =
        '<div class="card"><div class="toolbar"><button class="btn" id="btn-nuevo-blog"><i class="bi bi-plus-lg"></i> Nuevo artículo</button></div>' +
        '<table><thead><tr><th>Título</th><th>Categoría</th><th>Publicado</th><th></th></tr></thead><tbody>' +
        blogCache.map(function (a) {
          return "<tr><td><b>" + esc(a.titulo) + '</b><br><small class="muted">' + esc(a.slug) + "</small></td>" +
            "<td>" + esc(a.categoria || "—") + "</td>" +
            "<td>" + (a.publicado ? '<span class="badge badge--on">Sí</span>' : '<span class="badge badge--off">Borrador</span>') + "</td>" +
            '<td class="actions"><button class="btn btn--ghost btn--sm" data-edit="' + a.id + '"><i class="bi bi-pencil"></i></button>' +
            '<button class="btn btn--ghost btn--sm" data-del="' + a.id + '" style="color:var(--rojo)"><i class="bi bi-trash3"></i></button></td></tr>';
        }).join("") + "</tbody></table></div>";
      $("#btn-nuevo-blog").onclick = function () { formBlog(null); };
      $$("[data-edit]", cont).forEach(function (b) { b.onclick = function () { formBlog(b.getAttribute("data-edit")); }; });
      $$("[data-del]", cont).forEach(function (b) {
        b.onclick = async function () {
          if (!confirm("¿Eliminar este artículo?")) return;
          try { await supa("DELETE", "/rest/v1/Articulo?id=eq." + b.getAttribute("data-del")); toast("Artículo eliminado"); renderBlog(); }
          catch (e) { toast(e.message, false); }
        };
      });
    } catch (e) { cont.innerHTML = errCard(e); }
  }
  function formBlog(id) {
    var a = id ? blogCache.find(function (x) { return x.id === id; }) : null;
    var body =
      '<form id="f-blog">' +
      '<div class="row"><div class="field"><label>Título *</label>' + input("titulo", a ? a.titulo : "") + "</div>" +
      '<div class="field"><label>Slug</label>' + input("slug", a ? a.slug : "") + "</div></div>" +
      fld("Resumen", area("resumen", a ? a.resumen : "", 2)) +
      fld("Contenido <span class=hint>(agrega bloques de texto e imagen)</span>", '<div id="blog-bloques"></div>') +
      '<div class="row row--3">' +
        fld("Autor", input("autor", a ? a.autor : "Taller Creativo EK")) +
        fld("Categoría", input("categoria", a ? a.categoria : "")) +
        fld("Minutos", input("minutos", a ? a.minutos : 5, "number")) +
      "</div>" +
      '<div class="row">' +
        fld("Fecha <span class=hint>(ej. 22 de noviembre de 2025)</span>", input("fecha", a ? a.fecha : "")) +
        fld("Palabras clave", input("keywords", a ? a.keywords : "")) +
      "</div>" +
      check("publicado", a ? a.publicado : true, "Publicado") +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cancelar</button><button class="btn btn--rojo" type="submit">Guardar</button></div>' +
      "</form>";
    modal(a ? "Editar artículo" : "Nuevo artículo", body);
    // Constructor por bloques
    var bloquesIniciales = a && a.bloques && a.bloques.length
      ? a.bloques
      : [{ tipo: "texto", texto: a && a.contenido ? a.contenido.replace(/<[^>]+>/g, "").trim() : "" }];
    var editorBlog = initBlogBloques(bloquesIniciales);
    $("#f-blog").addEventListener("submit", async function (e) {
      e.preventDefault();
      var f = new FormData(e.target);
      var datos = {
        titulo: f.get("titulo"), slug: f.get("slug") || slugify(f.get("titulo")), resumen: f.get("resumen") || null,
        contenido: editorBlog ? editorBlog.getHTML() : "", bloques: editorBlog ? editorBlog.getBloques() : [],
        autor: f.get("autor") || null, categoria: f.get("categoria") || null,
        minutos: Number(f.get("minutos")) || 5, fecha: f.get("fecha") || null, keywords: f.get("keywords") || null,
        publicado: !!f.get("publicado"), actualizadoEn: new Date().toISOString(),
      };
      if (!datos.titulo) { toast("El título es obligatorio", false); return; }
      try {
        if (a) await supa("PATCH", "/rest/v1/Articulo?id=eq." + a.id, datos);
        else await supa("POST", "/rest/v1/Articulo", datos);
        cerrarModal(); toast("Artículo guardado"); renderBlog();
      } catch (err) { toast(err.message, false); }
    });
  }

  /* ============================== RESEÑAS ============================== */
  var resenasCache = [];
  async function renderResenas() {
    var cont = $("#contenido");
    try {
      resenasCache = await supa("GET", "/rest/v1/Resena?select=*,Producto(nombre)&order=creadoEn.desc");
      pintarResenas({ aprobada: "TODAS", estrellas: "TODAS", producto: "TODOS", q: "", desde: "", hasta: "" });
    } catch (e) { cont.innerHTML = errCard(e); }
  }
  function pintarResenas(f) {
    var cont = $("#contenido");
    var productos = [];
    resenasCache.forEach(function (r) {
      var nombre = (r.Producto && r.Producto.nombre) || "—";
      if (productos.indexOf(nombre) === -1) productos.push(nombre);
    });
    var ql = (f.q || "").toLowerCase();
    var lista = resenasCache.filter(function (r) {
      if (f.aprobada === "APROBADAS" && !r.aprobada) return false;
      if (f.aprobada === "PENDIENTES" && r.aprobada) return false;
      if (f.estrellas !== "TODAS" && String(r.estrellas) !== f.estrellas) return false;
      if (f.producto !== "TODOS" && ((r.Producto && r.Producto.nombre) || "—") !== f.producto) return false;
      if (ql && (r.autor + " " + (r.ciudad || "") + " " + (r.comentario || "")).toLowerCase().indexOf(ql) === -1) return false;
      var t = r.creadoEn ? new Date(r.creadoEn).getTime() : 0;
      if (f.desde && t < new Date(f.desde).getTime()) return false;
      if (f.hasta && t > new Date(f.hasta + "T23:59:59").getTime()) return false;
      return true;
    });
    cont.innerHTML =
      '<div class="card"><div class="toolbar">' +
        '<input type="search" id="q-resenas" placeholder="Buscar autor, ciudad o texto…" value="' + esc(f.q) + '">' +
        '<select id="f-prod-resenas" style="width:auto"><option value="TODOS">Todos los productos</option>' +
          productos.map(function (p) { return '<option value="' + esc(p) + '">' + esc(p) + "</option>"; }).join("") +
        "</select>" +
        '<select id="f-estrellas" style="width:auto"><option value="TODAS">Todas las estrellas</option>' +
          [5, 4, 3, 2, 1].map(function (n) { return '<option value="' + n + '">' + "★".repeat(n) + "☆".repeat(5 - n) + "</option>"; }).join("") +
        "</select>" +
        '<select id="f-aprobadas" style="width:auto"><option value="TODAS">Todas</option><option value="APROBADAS">Aprobadas</option><option value="PENDIENTES">Pendientes</option></select>' +
        '<label class="muted" style="margin:0"><i class="bi bi-calendar3"></i> Desde</label><input type="date" id="f-desde-resenas" value="' + esc(f.desde) + '" style="width:auto">' +
        '<label class="muted" style="margin:0">Hasta</label><input type="date" id="f-hasta-resenas" value="' + esc(f.hasta) + '" style="width:auto">' +
      "</div>" +
      '<table><thead><tr><th>Autor</th><th>Producto</th><th>★</th><th>Fecha</th><th>Estado</th><th></th></tr></thead><tbody>' +
      lista.map(function (r) {
        return "<tr><td><b>" + esc(r.autor) + "</b><br><small class='muted'>" + esc(r.ciudad || "") + "</small></td>" +
          "<td>" + esc((r.Producto && r.Producto.nombre) || "—") + "</td>" +
          "<td>" + "★".repeat(r.estrellas) + "☆".repeat(5 - r.estrellas) + "</td>" +
          "<td>" + fecha(r.creadoEn) + "</td>" +
          "<td>" + (r.aprobada ? '<span class="badge badge--on">Aprobada</span>' : '<span class="badge badge--pend">Pendiente</span>') + "</td>" +
          '<td class="actions"><button class="btn btn--ghost btn--sm" data-aprobar="' + r.id + '" data-val="' + (r.aprobada ? "0" : "1") + '">' + (r.aprobada ? "Ocultar" : "Aprobar") + "</button>" +
          '<button class="btn btn--ghost btn--sm" data-del="' + r.id + '" style="color:var(--rojo)"><i class="bi bi-trash3"></i></button></td></tr>';
      }).join("") + (lista.length ? "" : '<tr><td colspan="6" class="empty">Sin reseñas en este filtro</td></tr>') + "</tbody></table></div>";
    var qEl = $("#q-resenas"), prodEl = $("#f-prod-resenas"), estEl = $("#f-estrellas"), aprEl = $("#f-aprobadas"),
        dEl = $("#f-desde-resenas"), hEl = $("#f-hasta-resenas");
    function refrescar() {
      pintarResenas({
        aprobada: aprEl.value, estrellas: estEl.value, producto: prodEl.value,
        q: qEl.value, desde: dEl.value, hasta: hEl.value,
      });
    }
    if (qEl) qEl.addEventListener("input", refrescar);
    if (prodEl) { prodEl.value = f.producto; prodEl.onchange = refrescar; }
    if (estEl) { estEl.value = f.estrellas; estEl.onchange = refrescar; }
    if (aprEl) { aprEl.value = f.aprobada; aprEl.onchange = refrescar; }
    if (dEl) { dEl.value = f.desde; dEl.onchange = refrescar; }
    if (hEl) { hEl.value = f.hasta; hEl.onchange = refrescar; }
    $$("[data-aprobar]", cont).forEach(function (b) {
      b.onclick = async function () {
        try {
          await supa("PATCH", "/rest/v1/Resena?id=eq." + b.getAttribute("data-aprobar"), { aprobada: b.getAttribute("data-val") === "1" });
          toast("Reseña actualizada"); renderResenas();
        } catch (e) { toast(e.message, false); }
      };
    });
    $$("[data-del]", cont).forEach(function (b) {
      b.onclick = async function () {
        if (!confirm("¿Eliminar esta reseña?")) return;
        try { await supa("DELETE", "/rest/v1/Resena?id=eq." + b.getAttribute("data-del")); toast("Reseña eliminada"); renderResenas(); }
        catch (e) { toast(e.message, false); }
      };
    });
  }

  /* ============================== PEDIDOS ============================== */
  var pedidosCache = [];
  var pedidosDetalles = [];
  var pedidosProductos = {};   // productoId → { nombre, personalizable }
  var pedidosUsuarios = {};    // usuarioId → { nombre, telefono }
  var ESTADOS = ["PENDIENTE", "PAGADO", "ENVIADO", "ENTREGADO", "CANCELADO"];

  async function renderPedidos() {
    var cont = $("#contenido");
    cont.innerHTML = '<div class="card"><p class="muted">Cargando…</p></div>';
    try {
      var [peds, dets, prods, users] = await Promise.all([
        supa("GET", "/rest/v1/Pedido?select=*&order=creadoEn.desc"),
        supa("GET", "/rest/v1/DetallePedido?select=pedidoId,productoId,nombreProducto,cantidad,talla"),
        supa("GET", "/rest/v1/Producto?select=id,nombre,personalizable"),
        supa("GET", "/rest/v1/Usuario?select=id,nombre,telefono"),
      ]);
      pedidosCache = peds;
      pedidosDetalles = dets;
      pedidosProductos = {};
      prods.forEach(function (p) { pedidosProductos[p.id] = p; });
      pedidosUsuarios = {};
      users.forEach(function (u) { pedidosUsuarios[u.id] = u; });
      pintarPedidos({ estado: "TODOS", q: "", desde: "", hasta: "", personalizado: "TODOS" });
    } catch (e) { cont.innerHTML = errCard(e); }
  }
  function datosPedido(p) {
    var dets = pedidosDetalles.filter(function (d) { return d.pedidoId === p.id; });
    var personalizado = dets.some(function (d) {
      var pr = pedidosProductos[d.productoId];
      return pr && pr.personalizable;
    });
    var nombres = dets.map(function (d) {
      return d.nombreProducto || (pedidosProductos[d.productoId] && pedidosProductos[d.productoId].nombre) || "Artículo";
    });
    var u = pedidosUsuarios[p.usuarioId];
    var telefono = p.telefono || (u && u.telefono) || "";
    return { dets: dets, personalizado: personalizado, productosTxt: nombres.join(", "), telefono: telefono };
  }
  function pintarPedidos(f) {
    var cont = $("#contenido");
    var ql = (f.q || "").toLowerCase();
    var lista = pedidosCache.filter(function (p) {
      if (f.estado !== "TODOS" && p.estado !== f.estado) return false;
      var d = datosPedido(p);
      if (ql && (p.cliente + " " + d.telefono + " " + d.productosTxt).toLowerCase().indexOf(ql) === -1) return false;
      if (f.desde) { if (new Date(p.creadoEn).getTime() < new Date(f.desde).getTime()) return false; }
      if (f.hasta) { if (new Date(p.creadoEn).getTime() > new Date(f.hasta + "T23:59:59").getTime()) return false; }
      if (f.personalizado === "SI" && !d.personalizado) return false;
      if (f.personalizado === "NO" && d.personalizado) return false;
      return true;
    });
    cont.innerHTML =
      '<div class="card"><div class="toolbar">' +
        '<input type="search" id="q-pedidos" placeholder="Buscar cliente, teléfono o producto…" value="' + esc(f.q) + '">' +
        '<select id="filtro-pedidos" style="width:auto"><option value="TODOS">Todos los estados</option>' +
          ESTADOS.map(function (e) { return '<option value="' + e + '">' + e + "</option>"; }).join("") +
        "</select>" +
        '<label class="muted" style="margin:0"><i class="bi bi-calendar3"></i> Desde</label><input type="date" id="f-desde-pedidos" value="' + esc(f.desde) + '" style="width:auto">' +
        '<label class="muted" style="margin:0">Hasta</label><input type="date" id="f-hasta-pedidos" value="' + esc(f.hasta) + '" style="width:auto">' +
        '<select id="f-perso-pedidos" style="width:auto"><option value="TODOS">Todos</option><option value="SI">Con personalizado</option><option value="NO">Sin personalizado</option></select>' +
      "</div>" +
      '<table><thead><tr><th>Pedido</th><th>Cliente</th><th>Teléfono</th><th>Productos</th><th>Total</th><th>Estado</th><th></th></tr></thead><tbody>' +
      lista.map(function (p) {
        var d = datosPedido(p);
        var prodTxt = d.productosTxt || "—";
        if (prodTxt.length > 70) prodTxt = prodTxt.slice(0, 70) + "…";
        var cls = p.estado === "ENTREGADO" ? "on" : (p.estado === "CANCELADO" ? "off" : (p.estado === "ENVIADO" ? "env" : "pend"));
        return "<tr><td><small class='muted'>" + esc(p.codigo || ("#" + String(p.id).slice(0, 8))) + "</small><br><b>" + fecha(p.creadoEn) + "</b></td>" +
          "<td>" + esc(p.cliente || "—") + "</td>" +
          "<td>" + esc(d.telefono || "—") + "</td>" +
          "<td><small>" + esc(prodTxt) + "</small>" + (d.personalizado ? " <span class='tag'>✨ Personalizado</span>" : "") + "</td>" +
          "<td>" + money(p.total) + "</td>" +
          '<td><span class="badge badge--' + cls + '">' + esc(p.estado) + "</span></td>" +
          '<td class="actions"><button class="btn btn--ghost btn--sm" data-ver="' + p.id + '"><i class="bi bi-eye"></i></button></td></tr>';
      }).join("") + (lista.length ? "" : '<tr><td colspan="7" class="empty">Sin pedidos en este filtro</td></tr>') + "</tbody></table></div>";
    var sel = $("#filtro-pedidos"), busq = $("#q-pedidos"), dEl = $("#f-desde-pedidos"), hEl = $("#f-hasta-pedidos"), pEl = $("#f-perso-pedidos");
    function refrescar() {
      pintarPedidos({ estado: sel.value, q: busq.value, desde: dEl.value, hasta: hEl.value, personalizado: pEl.value });
    }
    if (sel) { sel.value = f.estado; sel.onchange = refrescar; }
    if (busq) busq.addEventListener("input", refrescar);
    if (dEl) { dEl.value = f.desde; dEl.onchange = refrescar; }
    if (hEl) { hEl.value = f.hasta; hEl.onchange = refrescar; }
    if (pEl) { pEl.value = f.personalizado; pEl.onchange = refrescar; }
    $$("[data-ver]", cont).forEach(function (b) { b.onclick = function () { verPedido(b.getAttribute("data-ver")); }; });
  }
  async function verPedido(id) {
    var p = pedidosCache.find(function (x) { return x.id === id; });
    var items = await supa("GET", "/rest/v1/DetallePedido?select=*&pedidoId=eq." + id).catch(function () { return []; });
    var d = datosPedido(p);
    var body =
      '<p class="muted"><b>Pedido ' + esc(p.codigo || ("#" + String(id).slice(0, 8))) + "</b> · " + fecha(p.creadoEn) + "</p>" +
      '<div class="row">' +
        fld("Cliente", input("cliente", p.cliente || "")) +
        '<div class="field"><label>Estado</label>' + select("estado", ESTADOS.map(function (e) { return { v: e, l: e }; }), p.estado) + "</div>" +
      "</div>" +
      '<div class="row">' +
        fld("Teléfono <span class=hint>(de la cuenta del cliente)</span>", '<input value="' + esc(d.telefono || "") + '" disabled>') +
        fld("Método de pago", input("metodo", p.metodoPago || "")) +
      "</div>" +
      fld("Dirección de envío", area("direccion", p.direccionEnvio || "", 2)) +
      (d.personalizado ? '<p style="margin:0 0 10px"><span class="tag">✨ Incluye producto personalizado</span></p>' : "") +
      "<h3>Artículos</h3>" +
      (items.length
        ? '<table><thead><tr><th>Artículo</th><th>Cant.</th><th>Precio</th></tr></thead><tbody>' +
          items.map(function (i) {
            var pers = "";
            if (i.personalizacion) {
              var campos = i.personalizacion.campos || {};
              var textos = Object.keys(campos).map(function (k) { return "<b>" + esc(k) + "</b>: " + esc(campos[k]); }).join(" · ");
              pers = (i.personalizacion.imagen ? '<a href="' + esc(i.personalizacion.imagen) + '" target="_blank" rel="noopener"><img src="' + esc(i.personalizacion.imagen) + '" style="width:60px;height:60px;object-fit:cover;border-radius:8px;display:block;margin:5px 0" alt="Personalización"></a>' : "") +
                (textos ? '<small class="muted">' + textos + "</small>" : "");
            }
            return "<tr><td>" + esc(i.nombreProducto || "—") + (i.talla ? " <span class='tag'>" + esc(i.talla) + "</span>" : "") + pers + "</td><td>" + i.cantidad + "</td><td>" + money(i.precioUnitario) + "</td></tr>";
          }).join("") +
          "</tbody></table>"
        : '<div class="empty">Sin artículos registrados</div>') +
      "<p style='margin-top:14px'><b>Subtotal:</b> " + money(p.subtotal) + " · <b>Envío:</b> " + money(p.envio) + " · <b>Total:</b> <span style='color:var(--rojo)'>" + money(p.total) + "</span></p>" +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cerrar</button><button class="btn btn--rojo" id="btn-guardar-pedido">Guardar</button></div>';
    modal("Detalle del pedido", body);
    $("#btn-guardar-pedido").onclick = async function () {
      try {
        await supa("PATCH", "/rest/v1/Pedido?id=eq." + id, {
          cliente: $("#modal input[name=cliente]").value || null,
          estado: $("#modal select[name=estado]").value,
          direccionEnvio: $("#modal textarea[name=direccion]").value || null,
          metodoPago: $("#modal input[name=metodo]").value || null,
        });
        cerrarModal(); toast("Pedido actualizado"); renderPedidos();
      } catch (e) { toast(e.message, false); }
    };
  }

  /* ============================== CLIENTES (USUARIOS) ============================== */
  var clientesCache = [];
  var clientesPedidos = [];
  var ROLES_CLIENTES = ["DISTRIBUIDOR", "CLIENTE"];
  async function renderClientes() {
    var cont = $("#contenido");
    cont.innerHTML = '<div class="card"><p class="muted">Cargando…</p></div>';
    try {
      var [usuarios, pedidos] = await Promise.all([
        supa("GET", "/rest/v1/Usuario?select=id,nombre,email,rol,telefono,activo&order=creadoEn.desc"),
        supa("GET", "/rest/v1/Pedido?select=id,usuarioId,estado,total,creadoEn,codigo&order=creadoEn.desc"),
      ]);
      // Las cuentas de administrador se gestionan en Configuración, no aquí.
      clientesCache = usuarios.filter(function (u) { return u.rol !== "ADMINISTRADOR"; });
      clientesPedidos = pedidos;
      pintarClientes({ rol: "TODOS", q: "", pedidos: "TODOS" });
    } catch (e) { cont.innerHTML = errCard(e); }
  }
  function resumenPedidosCliente(uid) {
    var pedidos = clientesPedidos.filter(function (p) { return p.usuarioId === uid; });
    return { pedidos: pedidos, total: pedidos.reduce(function (a, p) { return a + (p.total || 0); }, 0) };
  }
  function pintarClientes(f) {
    var cont = $("#contenido");
    var ql = (f.q || "").toLowerCase();
    var lista = clientesCache.filter(function (u) {
      if (f.rol !== "TODOS" && u.rol !== f.rol) return false;
      if (ql && (u.nombre + " " + u.email + " " + (u.telefono || "")).toLowerCase().indexOf(ql) === -1) return false;
      var n = resumenPedidosCliente(u.id).pedidos.length;
      if (f.pedidos === "CON" && n === 0) return false;
      if (f.pedidos === "SIN" && n > 0) return false;
      return true;
    });
    cont.innerHTML =
      '<div class="card"><div class="toolbar">' +
        '<button class="btn" id="btn-nuevo-cli"><i class="bi bi-plus-lg"></i> Nuevo cliente</button>' +
        '<input type="search" id="q-clientes" placeholder="Buscar nombre, correo o teléfono…" value="' + esc(f.q) + '">' +
        '<select id="filtro-clientes" style="width:auto"><option value="TODOS">Todos los roles</option>' +
          '<option value="DISTRIBUIDOR">Distribuidores</option><option value="CLIENTE">Clientes</option>' +
        "</select>" +
        '<select id="filtro-pedidos-cli" style="width:auto"><option value="TODOS">Con o sin pedidos</option><option value="CON">Con pedidos</option><option value="SIN">Sin pedidos</option></select>' +
      "</div>" +
      '<table><thead><tr><th>Nombre</th><th>Teléfono</th><th>Rol</th><th>Pedidos</th><th>Total gastado</th><th>Estado</th><th></th></tr></thead><tbody>' +
      lista.map(function (u) {
        var res = resumenPedidosCliente(u.id);
        return "<tr><td><b>" + esc(u.nombre) + "</b><br><small class='muted'>" + esc(u.email) + "</small></td>" +
          "<td>" + esc(u.telefono || "—") + "</td>" +
          "<td><span class='tag'>" + esc(u.rol) + "</span></td>" +
          '<td><button class="btn btn--ghost btn--sm" data-historial="' + u.id + '" title="Ver historial de pedidos">' + res.pedidos.length + " pedidos</button></td>" +
          "<td>" + money(res.total) + "</td>" +
          "<td>" + (u.activo ? '<span class="badge badge--on">Activo</span>' : '<span class="badge badge--off">Inactivo</span>') + "</td>" +
          '<td class="actions"><button class="btn btn--ghost btn--sm" data-edit="' + u.id + '"><i class="bi bi-pencil"></i></button>' +
          '<button class="btn btn--ghost btn--sm" data-del="' + u.id + '" style="color:var(--rojo)"><i class="bi bi-trash3"></i></button></td></tr>';
      }).join("") + (lista.length ? "" : '<tr><td colspan="7" class="empty">Sin resultados</td></tr>') + "</tbody></table></div>";
    $("#btn-nuevo-cli").onclick = function () { formCliente(null); };
    var sel = $("#filtro-clientes"), busq = $("#q-clientes"), pSel = $("#filtro-pedidos-cli");
    function refrescar() { pintarClientes({ rol: sel.value, q: busq.value, pedidos: pSel.value }); }
    if (sel) { sel.value = f.rol; sel.onchange = refrescar; }
    if (busq) busq.addEventListener("input", refrescar);
    if (pSel) { pSel.value = f.pedidos; pSel.onchange = refrescar; }
    $$("[data-historial]", cont).forEach(function (b) { b.onclick = function () { verHistorialCliente(b.getAttribute("data-historial")); }; });
    $$("[data-edit]", cont).forEach(function (b) { b.onclick = function () { formCliente(b.getAttribute("data-edit")); }; });
    $$("[data-del]", cont).forEach(function (b) {
      b.onclick = async function () {
        if (!confirm("¿Eliminar este usuario?")) return;
        try { await supa("DELETE", "/rest/v1/Usuario?id=eq." + b.getAttribute("data-del")); toast("Usuario eliminado"); renderClientes(); }
        catch (e) { toast(e.message, false); }
      };
    });
  }
  function verHistorialCliente(uid) {
    var u = clientesCache.find(function (x) { return x.id === uid; });
    var res = resumenPedidosCliente(uid);
    var body =
      '<p class="muted">Historial de pedidos de <b>' + esc(u ? u.nombre : "") + "</b> (" + esc(u ? u.email : "") + ")</p>" +
      (res.pedidos.length
        ? '<table><thead><tr><th>Pedido</th><th>Fecha</th><th>Estado</th><th>Total</th><th></th></tr></thead><tbody>' +
          res.pedidos.map(function (p) {
            var cls = p.estado === "ENTREGADO" ? "on" : (p.estado === "CANCELADO" ? "off" : (p.estado === "ENVIADO" ? "env" : "pend"));
            return "<tr><td><small class='muted'>" + esc(p.codigo || ("#" + String(p.id).slice(0, 8))) + "</small></td><td>" + fecha(p.creadoEn) + "</td>" +
              '<td><span class="badge badge--' + cls + '">' + esc(p.estado) + "</span></td><td>" + money(p.total) + "</td>" +
              '<td><button class="btn btn--ghost btn--sm" data-ver-pedido="' + p.id + '"><i class="bi bi-eye"></i></button></td></tr>';
          }).join("") + "</tbody></table>"
        : '<div class="empty">Este cliente aún no tiene pedidos registrados.</div>') +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cerrar</button></div>';
    modal("Historial de pedidos", body);
    $$("#modal [data-ver-pedido]").forEach(function (b) {
      b.onclick = function () { cerrarModal(); verPedido(b.getAttribute("data-ver-pedido")); };
    });
  }
  function formCliente(id) {
    var u = id ? clientesCache.find(function (x) { return x.id === id; }) : null;
    var body =
      '<form id="f-cli">' +
      fld("Nombre *", input("nombre", u ? u.nombre : "")) +
      '<div class="row"><div class="field"><label>Correo *</label>' + input("email", u ? u.email : "", "email") + "</div>" +
      '<div class="field"><label>Rol</label>' + select("rol", ROLES_CLIENTES.map(function (r) { return { v: r, l: r }; }), u ? u.rol : "CLIENTE") + "</div></div>" +
      fld("Teléfono", input("telefono", u ? u.telefono : "")) +
      fld("Contraseña <span class=hint>" + (u ? "Déjala vacía para no cambiarla" : "Requerida al crear") + "</span>", input("password", "", "password")) +
      check("activo", u ? u.activo !== false : true, "Activo") +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cancelar</button><button class="btn btn--rojo" type="submit">Guardar</button></div>' +
      "</form>";
    modal(u ? "Editar cliente" : "Nuevo cliente", body);
    $("#f-cli").addEventListener("submit", async function (e) {
      e.preventDefault();
      var f = new FormData(e.target);
      try {
        await supa("POST", "/rpc/ek_upsert_usuario", {
          p_id: u ? u.id : null, p_nombre: f.get("nombre"), p_email: f.get("email"),
          p_password: f.get("password") || "", p_rol: f.get("rol"), p_telefono: f.get("telefono") || null,
          p_activo: !!f.get("activo"),
        });
        cerrarModal(); toast("Cliente guardado"); renderClientes();
      } catch (err) { toast(err.message, false); }
    });
  }

  /* ============================== CUPONES ============================== */
  var cuponesCache = [];
  async function renderCupones() {
    var cont = $("#contenido");
    try {
      cuponesCache = await supa("GET", "/rest/v1/Cupon?select=*&order=codigo.asc");
      cont.innerHTML =
        '<div class="card"><div class="toolbar"><button class="btn" id="btn-nuevo-cupon"><i class="bi bi-plus-lg"></i> Nuevo cupón</button></div>' +
        '<table><thead><tr><th>Código</th><th>Tipo</th><th>Valor</th><th>Mínimo</th><th>Estado</th><th></th></tr></thead><tbody>' +
        cuponesCache.map(function (c) {
          var tipoTxt = c.tipo === "pct" ? "Porcentaje" : (c.tipo === "monto" ? "Monto fijo" : "Envío gratis");
          return "<tr><td><b>" + esc(c.codigo) + "</b><br><small class='muted'>" + esc(c.texto || "") + "</small></td>" +
            "<td>" + tipoTxt + "</td>" +
            "<td>" + (c.tipo === "envio" ? "—" : (c.tipo === "pct" ? c.valor + "%" : money(c.valor))) + "</td>" +
            "<td>" + (c.minimo ? money(c.minimo) : "—") + "</td>" +
            "<td>" + (c.activo ? '<span class="badge badge--on">Activo</span>' : '<span class="badge badge--off">Inactivo</span>') + "</td>" +
            '<td class="actions"><button class="btn btn--ghost btn--sm" data-edit="' + c.id + '"><i class="bi bi-pencil"></i></button>' +
            '<button class="btn btn--ghost btn--sm" data-del="' + c.id + '" style="color:var(--rojo)"><i class="bi bi-trash3"></i></button></td></tr>';
        }).join("") + (cuponesCache.length ? "" : '<tr><td colspan="6" class="empty">Sin cupones</td></tr>') + "</tbody></table></div>";
      $("#btn-nuevo-cupon").onclick = function () { formCupon(null); };
      $$("[data-edit]", cont).forEach(function (b) { b.onclick = function () { formCupon(b.getAttribute("data-edit")); }; });
      $$("[data-del]", cont).forEach(function (b) {
        b.onclick = async function () {
          if (!confirm("¿Eliminar este cupón?")) return;
          try { await supa("DELETE", "/rest/v1/Cupon?id=eq." + b.getAttribute("data-del")); toast("Cupón eliminado"); renderCupones(); }
          catch (e) { toast(e.message, false); }
        };
      });
    } catch (e) { cont.innerHTML = errCard(e); }
  }
  function formCupon(id) {
    var c = id ? cuponesCache.find(function (x) { return x.id === id; }) : null;
    var body =
      '<form id="f-cupon">' +
      '<div class="row"><div class="field"><label>Código * <span class=hint>(sin espacios)</span></label>' + input("codigo", c ? c.codigo : "") + "</div>" +
      '<div class="field"><label>Tipo</label>' + select("tipo", [{ v: "pct", l: "Porcentaje (%)" }, { v: "monto", l: "Monto fijo ($)" }, { v: "envio", l: "Envío gratis" }], c ? c.tipo : "pct") + "</div></div>" +
      '<div class="row">' +
        fld("Valor <span class=hint>(% o $ según el tipo)</span>", input("valor", c ? c.valor : 0, "number")) +
        fld("Compra mínima <span class=hint>(0 = sin mínimo)</span>", input("minimo", c ? c.minimo : 0, "number")) +
      "</div>" +
      fld("Texto visible", input("texto", c ? c.texto : "")) +
      check("activo", c ? c.activo !== false : true, "Activo") +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cancelar</button><button class="btn btn--rojo" type="submit">Guardar</button></div>' +
      "</form>";
    modal(c ? "Editar cupón" : "Nuevo cupón", body);
    $("#f-cupon").addEventListener("submit", async function (e) {
      e.preventDefault();
      var f = new FormData(e.target);
      var datos = {
        codigo: (f.get("codigo") || "").trim().toUpperCase(), tipo: f.get("tipo"),
        valor: Number(f.get("valor")) || 0, minimo: Number(f.get("minimo")) || 0,
        texto: f.get("texto") || null, activo: !!f.get("activo"),
      };
      if (!datos.codigo) { toast("El código es obligatorio", false); return; }
      try {
        if (c) await supa("PATCH", "/rest/v1/Cupon?id=eq." + c.id, datos);
        else await supa("POST", "/rest/v1/Cupon", datos);
        cerrarModal(); toast("Cupón guardado. Pulsa 'Publicar cambios' para activarlo en la tienda."); renderCupones();
      } catch (err) { toast(err.message, false); }
    });
  }

  /* ============================== CONSTRUCTOR VISUAL ============================== */
  var BLOQUES_TIPOS = [
    { v: "hero", l: "Banner principal (hero)", i: "bi-image" },
    { v: "productos", l: "Carrusel / grilla de productos", i: "bi-grid" },
    { v: "categorias", l: "Cuadrícula de categorías", i: "bi-tags" },
    { v: "texto", l: "Texto enriquecido", i: "bi-text-paragraph" },
    { v: "promo", l: "Banner promocional", i: "bi-megaphone" },
  ];
  function tipoL(v) { for (var i = 0; i < BLOQUES_TIPOS.length; i++) if (BLOQUES_TIPOS[i].v === v) return BLOQUES_TIPOS[i].l; return v; }
  function resumenBloque(b) {
    var c = b.config || {};
    var t = c.titulo || c.subtitulo || c.boton || "";
    return t ? esc(t).slice(0, 60) : "—";
  }
  // Vista previa en miniatura de cada bloque (para verlo antes de editar)
  function previewBloque(b) {
    var c = b.config || {};
    var tema = c.tema || "oscuro";
    function grad() {
      return tema === "azul" ? "#244093,#162a66" : tema === "rojo" ? "#DA1D2A,#a31420" : "#1c2333,#0f1420";
    }
    if (b.tipo === "hero" || b.tipo === "promo") {
      return '<div style="border-radius:10px;padding:16px;color:#fff;background:linear-gradient(120deg,' + grad() + ')">' +
        (c.etiqueta ? '<small style="opacity:.85">' + esc(c.etiqueta) + "</small><br>" : "") +
        '<b style="font-size:1.1rem">' + esc(c.titulo || "Título") + "</b>" +
        (c.subtitulo ? '<div style="font-size:.85rem;opacity:.92;margin-top:2px">' + esc(c.subtitulo) + "</div>" : "") +
        (c.boton ? '<span style="display:inline-block;background:#fff;color:#1c2333;padding:4px 10px;border-radius:6px;font-size:.8rem;margin-top:8px">' + esc(c.boton) + "</span>" : "") +
        "</div>";
    }
    if (b.tipo === "productos") {
      return '<div style="border:1px solid var(--linea);border-radius:10px;padding:12px;background:#fafbfc">' +
        '<b>' + esc(c.titulo || "Destacados") + "</b><br>" +
        '<small class="muted">Muestra ' + (c.limite || 8) + " productos" +
          (c.categoria ? " de <b>" + esc(c.categoria) + "</b>" : "") + (c.subcategoria ? " (" + esc(c.subcategoria) + ")" : "") + "</small></div>";
    }
    if (b.tipo === "categorias") {
      return '<div style="border:1px solid var(--linea);border-radius:10px;padding:12px;background:#fafbfc">' +
        '<b>' + esc(c.titulo || "Categorías") + "</b><br>" +
        '<small class="muted">Grupo <b>' + esc(c.grupo || "todas") + "</b> · " + (c.limite || 10) + " categorías</small></div>";
    }
    return '<div style="border:1px solid var(--linea);border-radius:10px;padding:12px;background:#fafbfc">' +
      (c.titulo ? "<b>" + esc(c.titulo) + "</b><br>" : "") +
      '<small class="muted">' + esc(String(c.contenido || "").replace(/<[^>]+>/g, "").slice(0, 90)) + "</small></div>";
  }

  var constructorVerPreview = true;
  var constructorCats = [];
  var constructorProds = [];
  var constructorProdCats = {};   // productoId → [catSlug]
  var constructorProdSubs = {};   // productoId → [subSlug]
  var constructorCfgRows = [];    // Configuracion (id, clave, valor)
  var constructorCfgMap = {};     // clave → valor

  function previewProducto(p) {
    var img = (p.imagenes && p.imagenes[0]) || p.imagen || "";
    return '<div style="border:1px solid var(--linea);border-radius:10px;overflow:hidden;background:#fff">' +
      (img ? '<div style="aspect-ratio:1;background:#eef0f5"><img src="' + esc(img) + '" alt="" style="width:100%;height:100%;object-fit:cover;display:block" onerror="this.style.display=\'none\'"></div>'
           : '<div style="aspect-ratio:1;display:grid;place-items:center;color:var(--gris);font-size:1.4rem"><i class="bi bi-box-seam"></i></div>') +
      '<div style="padding:8px"><div style="font-size:.78rem;font-weight:600;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">' + esc(p.nombre) + '</div>' +
      '<div style="color:var(--rojo);font-weight:800;font-size:.82rem">$' + Number(p.precioMinorista || 0).toLocaleString("es-MX") + '</div></div></div>';
  }

  // Vista previa en tamaño real de cada bloque (así se verá en la tienda).
  function previewRealBloque(b) {
    var c = b.config || {};
    var tema = c.tema || "oscuro";
    function grad() {
      return tema === "azul" ? "linear-gradient(120deg,#244093,#162a66)" : tema === "rojo" ? "linear-gradient(120deg,#DA1D2A,#a31420)" : "linear-gradient(120deg,#1c2333,#0f1420)";
    }
    if (b.tipo === "hero" || b.tipo === "promo") {
      return '<div style="border-radius:14px;padding:34px 28px;color:#fff;background:' + grad() + '">' +
        (c.etiqueta ? '<span style="display:inline-block;background:rgba(255,255,255,.22);padding:3px 11px;border-radius:20px;font-size:.78rem;font-weight:700;margin-bottom:12px">' + esc(c.etiqueta) + "</span>" : "") +
        '<div style="font-size:1.45rem;font-weight:800;line-height:1.2">' + esc(c.titulo || (b.tipo === "hero" ? "Banner principal" : "Promoción")) + "</div>" +
        (c.subtitulo ? '<div style="opacity:.92;margin-top:8px;max-width:62ch;font-size:.95rem">' + esc(c.subtitulo) + "</div>" : "") +
        (c.boton ? '<span style="display:inline-block;background:#fff;color:#1c2333;padding:9px 18px;border-radius:9px;font-weight:700;margin-top:16px;font-size:.9rem">' + esc(c.boton) + "</span>" : "") +
        "</div>";
    }
    if (b.tipo === "productos") {
      var n = Number(c.limite) || 8;
      var lista = constructorProds.filter(function (p) {
        var cats = constructorProdCats[p.id] || [];
        var subs = constructorProdSubs[p.id] || [];
        if (c.categoria && cats.indexOf(c.categoria) === -1) return false;
        if (c.subcategoria && subs.indexOf(c.subcategoria) === -1) return false;
        return true;
      }).sort(function (a, x) { return (x.vendidos || 0) - (a.vendidos || 0); }).slice(0, Math.min(n, 8));
      var cards = lista.map(previewProducto).join("") ||
        '<div style="grid-column:1/-1;color:var(--gris);font-size:.85rem;padding:10px">Sin productos en este filtro.</div>';
      return '<div style="padding:20px;border:1px solid var(--linea);border-radius:14px;background:#fafbfc">' +
        '<div style="font-weight:800;margin-bottom:14px">' + esc(c.titulo || "Productos") + ' <small class="muted">· ' + lista.length + ' producto(s)</small></div>' +
        '<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(110px,1fr));gap:10px">' + cards + "</div></div>";
    }
    if (b.tipo === "categorias") {
      var n2 = Number(c.limite) || 10;
      var listaC = constructorCats.filter(function (x) {
        return !(c.grupo && c.grupo !== "todas" && x.grupo !== c.grupo);
      }).sort(function (a, x) { return (a.orden || 0) - (x.orden || 0); }).slice(0, Math.min(n2, 6));
      var tiles = listaC.map(function (x) {
        return '<div style="border:1px solid var(--linea);border-radius:10px;overflow:hidden;background:#fff">' +
          (x.imagen ? '<div style="aspect-ratio:16/10;background:#eef0f5"><img src="' + esc(x.imagen) + '" alt="" style="width:100%;height:100%;object-fit:cover;display:block" onerror="this.style.display=\'none\'"></div>' : "") +
          '<div style="padding:8px;text-align:center;font-size:.82rem;font-weight:600">' + esc(x.nombre) + "</div></div>";
      }).join("") || '<div style="grid-column:1/-1;color:var(--gris);font-size:.85rem;padding:10px">Sin categorías.</div>';
      return '<div style="padding:20px;border:1px solid var(--linea);border-radius:14px;background:#fafbfc">' +
        '<div style="font-weight:800;margin-bottom:14px">' + esc(c.titulo || "Categorías") + ' <small class="muted">· grupo ' + esc(c.grupo || "todas") + "</small></div>" +
        '<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(120px,1fr));gap:10px">' + tiles + "</div></div>";
    }
    return '<div style="padding:20px;border:1px solid var(--linea);border-radius:14px;background:#fff">' +
      (c.titulo ? '<div style="font-weight:800;margin-bottom:8px">' + esc(c.titulo) + "</div>" : "") +
      '<div style="color:#374151;line-height:1.75">' + (c.contenido || "") + "</div></div>";
  }
  function previewPagina() {
    var bloques = (paginaCache && paginaCache.bloques) || [];
    if (!bloques.length) return '<div class="empty">La página aún no tiene bloques personalizados. Añade uno abajo.</div>';
    return bloques.map(function (b, i) {
      var ancho = b.config && b.config.ancho ? Math.min(100, Math.max(40, Number(b.config.ancho))) : 100;
      return '<div class="ctor-prevblock" data-editar-preview="' + i + '" title="Clic para editar este bloque">' +
        '<div style="max-width:' + ancho + '%;margin:0 auto">' + previewRealBloque(b) + "</div>" +
        '<div style="text-align:center;font-size:.74rem;color:var(--gris);margin-top:6px">' + esc(tipoL(b.tipo)) + " · ancho " + ancho + "% · clic para editar</div></div>";
    }).join("");
  }

  var paginaCache = null;
  async function renderConstructor() {
    var cont = $("#contenido");
    cont.innerHTML = '<div class="card"><p class="muted">Cargando…</p></div>';
    try {
      var [rows, cats, prods, subs, relCat, relSub, cfgRows] = await Promise.all([
        supa("GET", "/rest/v1/Pagina?slug=eq.inicio&select=*"),
        supa("GET", "/rest/v1/Categoria?select=id,nombre,slug,imagen,grupo,orden&order=orden.asc").catch(function () { return []; }),
        supa("GET", "/rest/v1/Producto?select=id,nombre,slug,imagen,imagenes,precioMinorista,precioAnterior,vendidos").catch(function () { return []; }),
        supa("GET", "/rest/v1/Subcategoria?select=id,slug").catch(function () { return []; }),
        supa("GET", "/rest/v1/_CategoriaToProducto?select=A,B").catch(function () { return []; }),
        supa("GET", "/rest/v1/_ProductoToSubcategoria?select=A,B").catch(function () { return []; }),
        supa("GET", "/rest/v1/Configuracion?select=id,clave,valor").catch(function () { return []; }),
      ]);
      constructorCfgRows = cfgRows || [];
      constructorCfgMap = {};
      constructorCfgRows.forEach(function (c) { constructorCfgMap[c.clave] = c.valor; });
      var pagina = rows && rows[0];
      if (!pagina) {
        var creado = await supa("POST", "/rest/v1/Pagina", { slug: "inicio", nombre: "Página de inicio", bloques: [] });
        pagina = creado[0];
      }
      paginaCache = pagina;
      constructorCats = cats;
      constructorProds = prods;
      var catIdSlug = {}, subIdSlug = {};
      cats.forEach(function (c) { catIdSlug[c.id] = c.slug; });
      subs.forEach(function (s) { subIdSlug[s.id] = s.slug; });
      constructorProdCats = {};
      constructorProdSubs = {};
      prods.forEach(function (p) { constructorProdCats[p.id] = []; constructorProdSubs[p.id] = []; });
      relCat.forEach(function (r) { var s = catIdSlug[r.A]; if (s && constructorProdCats[r.B]) constructorProdCats[r.B].push(s); });
      relSub.forEach(function (r) { var s = subIdSlug[r.B]; if (s && constructorProdSubs[r.A]) constructorProdSubs[r.A].push(s); });
      pintarConstructor();
    } catch (e) { cont.innerHTML = errCard(e); }
  }
  function mapaHome() {
    var filas = [
      ["Cinta de avisos (barra que se mueve)", "constructor", "Constructor (Controles de la portada)"],
      ["Cabecera (logo, buscador, cuenta)", "configuracion", "Configuración"],
      ["Menú de categorías", "categorias", "Categorías"],
      ["Carrusel de banners", "banners", "Banners"],
      ["Beneficios (envío gratis, personalizable…)", null, "Fija (código)"],
      ["Artículos en tendencia", null, "Automático (más vendidos)"],
      ["Oferta del día", null, "Automático (ofertas)"],
      ["Categorías de temporada", "categorias", "Categorías"],
      ["Ofertas de la semana", null, "Automático (ofertas)"],
      ["Más categorías", "categorias", "Categorías"],
      ["Secciones de ideas", null, "Fija (código)"],
      ["Números del taller", null, "Fija (código)"],
      ["Reseñas", "resenas", "Reseñas"],
      ["Blog", "blog", "Blog"],
      ["Preguntas frecuentes", "configuracion", "Configuración (FAQ)"],
      ["Contacto rápido", null, "Fija (código)"],
      ["Bloques personalizados (constructor)", null, "Constructor (aquí)"],
      ["Pie de página y políticas", "politicas", "Políticas"],
    ];
    return '<div class="card"><h2>Mapa completo de la home</h2><p class="muted">Así está formada la página de inicio, en orden. Las secciones "Fijas" viven en el código; el resto se edita en su propio apartado (clic para ir).</p>' +
      '<table><thead><tr><th>#</th><th>Sección</th><th>Dónde se edita</th></tr></thead><tbody>' +
      filas.map(function (f, i) {
        var donde = f[1] ? '<a class="btn btn--ghost btn--sm" href="#/' + f[1] + '">' + esc(f[2]) + ' <i class="bi bi-arrow-right"></i></a>' : '<span class="muted">' + esc(f[2]) + "</span>";
        return "<tr><td>" + (i + 1) + "</td><td>" + esc(f[0]) + "</td><td>" + donde + "</td></tr>";
      }).join("") + "</tbody></table></div>";
  }

  function controlesPortada() {
    return '<div class="card"><h2>Controles de la portada</h2>' +
      '<p class="muted">Avisos de la barra superior, confianza del banner, beneficios y secciones fijas (mostrar/ocultar y editar textos). Los cambios se reflejan al publicar.</p>' +
      '<h3 style="margin:12px 0 4px">Avisos de la barra superior</h3><div id="editor-cinta"></div>' +
      '' +
      '<h3 style="margin:12px 0 4px">Beneficios (debajo del banner)</h3>' +
      '<label class="check" style="margin-bottom:8px;display:block"><input type="checkbox" id="chk-beneficios-mostrar"' + (constructorCfgMap.beneficiosMostrar !== "false" ? " checked" : "") + '> Mostrar beneficios</label>' +
      '<div id="editor-beneficios"></div>' +
      '<h3 style="margin:12px 0 4px">Secciones de la portada</h3><div id="editor-homeSecciones"></div>' +
      '<h3 style="margin:12px 0 4px">Contenido de las secciones</h3><div id="editor-seleccion"></div>' +
      '<h3 style="margin:12px 0 4px">Números del taller</h3><div id="editor-stats"></div>' +
      '<button class="btn btn--rojo" id="btn-guardar-portada" style="margin-top:12px"><i class="bi bi-check-lg"></i> Guardar controles</button>' +
      "</div>";
  }

  async function guardarControlesPortada() {
    try {
      async function guardarClave(k, val) {
        var existe = constructorCfgRows.find(function (c) { return c.clave === k; });
        if (existe) {
          await supa("PATCH", "/rest/v1/Configuracion?id=eq." + existe.id, { valor: val });
          existe.valor = val;
        } else {
          var creado = await supa("POST", "/rest/v1/Configuracion", { clave: k, valor: val });
          var fila = (Array.isArray(creado) ? creado[0] : creado) || {};
          if (fila.id) constructorCfgRows.push({ id: fila.id, clave: k, valor: val });
        }
        constructorCfgMap[k] = val;
      }
      var claves = ["cinta", "beneficios", "homeSecciones", "seleccionHome", "stats"];
      for (var i = 0; i < claves.length; i++) {
        var k = claves[i];
        var val = editoresJSON[k] ? editoresJSON[k].getJSON() : "[]";
        await guardarClave(k, val);
      }
      // Mostrar/ocultar la franja de beneficios
      var chkBen = $("#chk-beneficios-mostrar");
      var mostrarBen = chkBen && chkBen.checked ? "true" : "false";
      await guardarClave("beneficiosMostrar", mostrarBen);
      toast("Controles guardados. Pulsa 'Publicar cambios' para verlos en la tienda.");
    } catch (err) { toast(err.message, false); }
  }

  function pintarConstructor() {
    var cont = $("#contenido");
    var bloques = (paginaCache && paginaCache.bloques) || [];
    cont.innerHTML =
      mapaHome() + controlesPortada() +
      '<div class="card"><div class="toolbar">' +
        '<button class="btn btn--ghost" id="btn-toggle-preview"><i class="bi bi-eye"></i> Vista previa</button>' +
        '<button class="btn" id="btn-add-bloque"><i class="bi bi-plus-lg"></i> Añadir bloque</button>' +
        '<button class="btn btn--rojo" id="btn-guardar-bloques"><i class="bi bi-check-lg"></i> Guardar bloques</button>' +
        '<a class="btn btn--ghost" href="../index.html" target="_blank" rel="noopener"><i class="bi bi-box-arrow-up-right"></i> Ver tienda</a>' +
        '<span class="muted" style="margin-left:auto">Los cambios se ven en la tienda en tiempo real (sin publicar).</span>' +
      "</div></div>" +
      '<div class="card" id="ctor-preview-card"' + (constructorVerPreview ? "" : " hidden") + ">" +
        '<h2>Estructura actual de la página</h2><p class="muted">Así se ven los bloques personalizados dentro de la home, en este orden (el ancho de cada bloque ya está aplicado).</p>' +
        '<div id="ctor-preview">' + previewPagina() + "</div>" +
      "</div>" +
      '<div class="card"><div class="toolbar">' +
        '<button class="btn btn--sm btn--ghost" id="btn-add-bloque2"><i class="bi bi-plus-lg"></i> Añadir bloque</button>' +
        '<span class="muted">Usa ↑↓ para reordenar · ✏ para editar · 🗑 para eliminar.</span>' +
      "</div>" +
      (bloques.length
        ? bloques.map(function (b, i) {
            return '<div class="ctor-item">' +
              '<div class="ctor-preview">' + previewBloque(b) + "</div>" +
              '<div class="ctor-bar">' +
                '<i class="bi ' + (tipoIcono(b.tipo) || "bi-bounding-box") + '" style="color:var(--azul)"></i>' +
                '<div style="flex:1"><b>' + esc(tipoL(b.tipo)) + '</b> <small class="muted">· ' + resumenBloque(b) + "</small></div>" +
                '<button class="btn btn--ghost btn--sm" data-subir="' + i + '"' + (i === 0 ? " disabled" : "") + ' title="Subir"><i class="bi bi-arrow-up"></i></button>' +
                '<button class="btn btn--ghost btn--sm" data-bajar="' + i + '"' + (i === bloques.length - 1 ? " disabled" : "") + ' title="Bajar"><i class="bi bi-arrow-down"></i></button>' +
                '<button class="btn btn--ghost btn--sm" data-editar="' + i + '" title="Editar"><i class="bi bi-pencil"></i></button>' +
                '<button class="btn btn--ghost btn--sm" data-del-bloque="' + i + '" style="color:var(--rojo)" title="Eliminar"><i class="bi bi-trash3"></i></button>' +
              "</div>" +
            "</div>";
          }).join("")
        : '<div class="empty">Sin bloques todavía. Añade uno para empezar a personalizar la home.</div>') +
      "</div>";

    $("#btn-toggle-preview").onclick = function () {
      constructorVerPreview = !constructorVerPreview;
      var pc = $("#ctor-preview-card");
      if (pc) pc.hidden = !constructorVerPreview;
    };
    $("#btn-add-bloque").onclick = function () { elegirTipoBloque(); };
    var btnGB = $("#btn-guardar-bloques"); if (btnGB) btnGB.onclick = function () { guardarPagina(); };
    var btnAdd2 = $("#btn-add-bloque2"); if (btnAdd2) btnAdd2.onclick = function () { elegirTipoBloque(); };
    $$("[data-subir]", cont).forEach(function (b) { b.onclick = function () { moverBloque(+b.getAttribute("data-subir"), -1); }; });
    $$("[data-bajar]", cont).forEach(function (b) { b.onclick = function () { moverBloque(+b.getAttribute("data-bajar"), 1); }; });
    $$("[data-editar]", cont).forEach(function (b) { b.onclick = function () { formBloque(+b.getAttribute("data-editar")); }; });
    $$("[data-editar-preview]", cont).forEach(function (b) { b.onclick = function () { formBloque(+b.getAttribute("data-editar-preview")); }; });
    $$("[data-del-bloque]", cont).forEach(function (b) {
      b.onclick = function () {
        if (!confirm("¿Eliminar este bloque?")) return;
        paginaCache.bloques.splice(+b.getAttribute("data-del-bloque"), 1);
        guardarPagina();
      };
    });

    initEditorCinta(constructorCfgMap);
    initEditorBeneficios(constructorCfgMap);
    initEditorHomeSecciones(constructorCfgMap);
    initEditorSeleccion(constructorCfgMap);
    initEditorStats(constructorCfgMap);
    var btnGP = $("#btn-guardar-portada");
    if (btnGP) btnGP.onclick = guardarControlesPortada;
  }
  function tipoIcono(v) { for (var i = 0; i < BLOQUES_TIPOS.length; i++) if (BLOQUES_TIPOS[i].v === v) return BLOQUES_TIPOS[i].i; return "bi-bounding-box"; }
  function moverBloque(i, dir) {
    var j = i + dir;
    var arr = paginaCache.bloques;
    if (j < 0 || j >= arr.length) return;
    var tmp = arr[i]; arr[i] = arr[j]; arr[j] = tmp;
    guardarPagina();
  }
  async function guardarPagina() {
    try {
      await supa("PATCH", "/rest/v1/Pagina?id=eq." + paginaCache.id, { bloques: paginaCache.bloques, actualizadoEn: new Date().toISOString() });
      toast("Página guardada. Se verá en la tienda en unos segundos.");
      pintarConstructor();
    } catch (e) { toast(e.message, false); }
  }
  function elegirTipoBloque() {
    var body = '<p class="muted">Elige el tipo de bloque a añadir:</p>' +
      BLOQUES_TIPOS.map(function (t) {
        return '<button class="btn btn--ghost" style="display:block;width:100%;margin-bottom:8px;text-align:left" data-tipo="' + t.v + '"><i class="bi ' + t.i + '"></i> ' + esc(t.l) + "</button>";
      }).join("");
    modal("Añadir bloque", body);
    $$("#modal [data-tipo]").forEach(function (b) {
      b.onclick = function () { cerrarModal(); formBloque(null, b.getAttribute("data-tipo")); };
    });
  }
  async function formBloque(index, tipo) {
    var editando = index !== null && index !== undefined;
    var b = editando ? paginaCache.bloques[index] : { tipo: tipo, config: {} };
    var c = b.config || {};
    var cats = await supa("GET", "/rest/v1/Categoria?select=id,nombre,slug&order=nombre.asc").catch(function () { return []; });
    var subs = await supa("GET", "/rest/v1/Subcategoria?select=id,slug,nombre&order=nombre.asc").catch(function () { return []; });
    var cuerpo = "";
    if (b.tipo === "hero") {
      cuerpo = fld("Etiqueta", input("etiqueta", c.etiqueta || "")) +
        fld("Título *", input("titulo", c.titulo || "")) +
        fld("Subtítulo", area("subtitulo", c.subtitulo || "", 2)) +
        '<div class="row">' + fld("Texto del botón", input("boton", c.boton || "")) + fld("Enlace", input("enlace", c.enlace || "")) + "</div>" +
        '<div class="row">' + '<div class="field"><label>Tema</label>' + select("tema", [{ v: "oscuro", l: "Oscuro" }, { v: "rojo", l: "Rojo" }, { v: "azul", l: "Azul" }], c.tema || "oscuro") + "</div>" +
        fld("Imagen de fondo (URL)", input("imagen", c.imagen || "")) + "</div>";
    } else if (b.tipo === "productos") {
      cuerpo = fld("Título", input("titulo", c.titulo || "Destacados")) +
        fld("Subtítulo <span class=hint>(texto debajo del título)</span>", input("subtitulo", c.subtitulo || "")) +
        '<div class="row">' +
        '<div class="field"><label>Categoría</label><select name="categoria"><option value="">— Todas —</option>' + cats.map(function (x) { return '<option value="' + esc(x.slug) + '"' + (c.categoria === x.slug ? " selected" : "") + ">" + esc(x.nombre) + "</option>"; }).join("") + "</select></div>" +
        '<div class="field"><label>Subcategoría</label><select name="subcategoria"><option value="">— Ninguna —</option>' + subs.map(function (x) { return '<option value="' + esc(x.slug) + '"' + (c.subcategoria === x.slug ? " selected" : "") + ">" + esc(x.nombre) + "</option>"; }).join("") + "</select></div>" +
        "</div>" + fld("Cantidad de productos", input("limite", c.limite || 8, "number"));
    } else if (b.tipo === "categorias") {
      cuerpo = fld("Título", input("titulo", c.titulo || "Categorías")) +
        fld("Subtítulo <span class=hint>(texto debajo del título)</span>", input("subtitulo", c.subtitulo || "")) +
        '<div class="row">' +
        '<div class="field"><label>Grupo</label>' + select("grupo", [{ v: "temporada", l: "Temporada" }, { v: "producto", l: "Producto" }, { v: "todas", l: "Todas" }], c.grupo || "todas") + "</div>" +
        fld("Cantidad", input("limite", c.limite || 10, "number")) + "</div>";
    } else if (b.tipo === "texto") {
      cuerpo = fld("Título", input("titulo", c.titulo || "")) +
        fld("Contenido <span class=hint>(acepta HTML)</span>", area("contenido", c.contenido || "", 6));
    } else if (b.tipo === "promo") {
      cuerpo = fld("Título *", input("titulo", c.titulo || "")) +
        fld("Subtítulo", area("subtitulo", c.subtitulo || "", 2)) +
        '<div class="row">' + fld("Texto del botón", input("boton", c.boton || "")) + fld("Enlace", input("enlace", c.enlace || "")) + "</div>" +
        '<div class="field"><label>Tema</label>' + select("tema", [{ v: "rojo", l: "Rojo" }, { v: "azul", l: "Azul" }, { v: "oscuro", l: "Oscuro" }], c.tema || "rojo") + "</div>";
    }
    var body = '<form id="f-bloque">' + cuerpo +
      '<div class="field"><label>Ancho del bloque · <b id="bloque-ancho-val">' + (c.ancho || 100) + '%</b></label>' +
      '<input type="range" name="ancho" id="bloque-ancho" min="40" max="100" step="5" value="' + (c.ancho || 100) + '">' +
      '<span class="hint">Mínimo 40% · Máximo 100% (para que no se rompa la página).</span></div>' +
      fld("Tipografía <span class=hint>(fuente de los textos del bloque)</span>", select("fuente", [
        { v: "", l: "Predeterminada (Fraunces)" },
        { v: "fraunces", l: "Fraunces · serif elegante" },
        { v: "outfit", l: "Outfit · moderna" },
        { v: "serif", l: "Serif clásica (Georgia)" },
        { v: "sans", l: "Sans simple (Arial)" },
        { v: "script", l: "Script · manuscrita" },
        { v: "mono", l: "Monoespaciada" },
      ], c.fuente || "")) +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cancelar</button><button class="btn btn--rojo" type="submit">Guardar bloque</button></div></form>';
    modal((editando ? "Editar bloque · " : "Nuevo bloque · ") + tipoL(b.tipo), body);
    var anchoEl = $("#bloque-ancho");
    if (anchoEl) anchoEl.addEventListener("input", function () { $("#bloque-ancho-val").textContent = anchoEl.value + "%"; });
    $("#f-bloque").addEventListener("submit", function (e) {
      e.preventDefault();
      var f = new FormData(e.target);
      var conf = {};
      if (b.tipo === "hero") conf = { etiqueta: f.get("etiqueta") || null, titulo: f.get("titulo"), subtitulo: f.get("subtitulo") || null, boton: f.get("boton") || null, enlace: f.get("enlace") || null, tema: f.get("tema"), imagen: f.get("imagen") || null };
      if (b.tipo === "productos") conf = { titulo: f.get("titulo") || "Destacados", subtitulo: f.get("subtitulo") || null, categoria: f.get("categoria") || null, subcategoria: f.get("subcategoria") || null, limite: Number(f.get("limite")) || 8 };
      if (b.tipo === "categorias") conf = { titulo: f.get("titulo") || "Categorías", subtitulo: f.get("subtitulo") || null, grupo: f.get("grupo"), limite: Number(f.get("limite")) || 10 };
      if (b.tipo === "texto") conf = { titulo: f.get("titulo") || null, contenido: f.get("contenido") || "" };
      if (b.tipo === "promo") conf = { titulo: f.get("titulo"), subtitulo: f.get("subtitulo") || null, boton: f.get("boton") || null, enlace: f.get("enlace") || null, tema: f.get("tema") };
      conf.ancho = Math.min(100, Math.max(40, Number(f.get("ancho")) || 100));
      conf.fuente = f.get("fuente") || null;
      if (!conf.titulo && (b.tipo === "hero" || b.tipo === "promo")) { toast("El título es obligatorio", false); return; }
      if (editando) paginaCache.bloques[index] = { tipo: b.tipo, config: conf };
      else paginaCache.bloques.push({ tipo: b.tipo, config: conf });
      cerrarModal();
      guardarPagina();
    });
  }

  /* ============================== POLÍTICAS ============================== */
  var POLITICAS = [
    { clave: "politica_privacidad", label: "Política de privacidad" },
    { clave: "politica_envios", label: "Política de envíos" },
    { clave: "politica_devoluciones", label: "Política de devoluciones" },
    { clave: "politica_terminos", label: "Términos y condiciones" },
  ];
  var PLANTILLAS_POLITICAS = {
    politica_privacidad: "<p>Recopilamos tus datos (nombre, correo y teléfono) únicamente para procesar tu pedido y contactarte. No vendemos ni compartimos tu información con terceros, salvo los necesarios para el envío (paquetería) y el cobro.</p>",
    politica_envios: "<p>Enviamos a todo México por paquetería (2 a 5 días hábiles). El envío es gratis en compras desde $999. Las existencias salen en 24-48 h y los personalizados en 3 a 7 días hábiles.</p>",
    politica_devoluciones: "<p>Aceptamos cambios por defecto de fabricación. Avísanos dentro de los 7 días posteriores a la entrega enviando una foto del producto. Los artículos personalizados no tienen devolución salvo defecto de fábrica.</p>",
    politica_terminos: "<p>Al realizar un pedido aceptas los términos y condiciones. Los precios están en pesos mexicanos e incluyen impuestos. Los artículos de temporada están sujetos a disponibilidad.</p>",
  };
  function insertAtCursor(ta, txt) {
    var s = ta.selectionStart || 0, e = ta.selectionEnd || 0;
    ta.value = ta.value.slice(0, s) + txt + ta.value.slice(e);
    ta.focus();
    ta.selectionStart = ta.selectionEnd = s + txt.length;
  }
  function envolver(ta, antes, despues) {
    var s = ta.selectionStart || 0, e = ta.selectionEnd || 0;
    var sel = ta.value.slice(s, e) || "texto";
    ta.value = ta.value.slice(0, s) + antes + sel + despues + ta.value.slice(e);
    ta.focus();
    ta.selectionStart = s + antes.length;
    ta.selectionEnd = s + antes.length + sel.length;
  }
  function subirImagenPolitica(ta, file) {
    var lector = new FileReader();
    lector.onload = async function () {
      try {
        var res = await fetch("/api/upload", { method: "POST", headers: authHeaders(), body: JSON.stringify({ base64: lector.result, nombre: file.name, tipo: "politicas" }) });
        var d = await res.json();
        if (d.ok && d.url) insertAtCursor(ta, '\n<img src="' + d.url + '" alt="" style="max-width:100%;border-radius:8px">\n');
        else toast(d.error || "Error al subir", false);
      } catch (e) { toast("Error de conexión", false); }
    };
    lector.readAsDataURL(file);
  }
  async function renderPoliticas() {
    var cont = $("#contenido");
    cont.innerHTML = '<div class="card"><p class="muted">Cargando…</p></div>';
    try {
      var config = await supa("GET", "/rest/v1/Configuracion?select=id,clave,valor");
      var mapa = {};
      config.forEach(function (c) { mapa[c.clave] = c.valor; });
      var campos = POLITICAS.map(function (p) {
        var activa = mapa[p.clave + "_activa"] !== "false";
        return '<details open class="cfg-grupo"><summary><i class="bi bi-chevron-right"></i> ' + esc(p.label) + '</summary><div>' +
          '<label class="check"><input type="checkbox" name="' + p.clave + '_activa"' + (activa ? " checked" : "") + '> Mostrar esta política en la tienda</label>' +
          '<div class="ph-bar">' +
            '<button type="button" class="btn btn--sm btn--ghost" data-b="<b>|</b>"><i class="bi bi-type-bold"></i></button>' +
            '<button type="button" class="btn btn--sm btn--ghost" data-b="<i>|</i>"><i class="bi bi-type-italic"></i></button>' +
            '<button type="button" class="btn btn--sm btn--ghost" data-b="<p>|</p>"><i class="bi bi-paragraph"></i></button>' +
            '<button type="button" class="btn btn--sm btn--ghost" data-b="<ul><li>|</li></ul>"><i class="bi bi-list-ul"></i></button>' +
            '<button type="button" class="btn btn--sm btn--ghost" data-imagen><i class="bi bi-image"></i> Imagen</button>' +
            '<button type="button" class="btn btn--sm btn--ghost" data-plantilla="' + p.clave + '"><i class="bi bi-magic"></i> Plantilla</button>' +
          "</div>" +
          '<textarea name="' + p.clave + '" rows="9">' + esc(mapa[p.clave] || "") + "</textarea>" +
          '<input type="file" class="ph-file" accept="image/*" style="display:none">' +
        "</div></details>";
      }).join("");
      cont.innerHTML = '<form id="f-politicas"><div class="card"><h2>Políticas de la tienda</h2>' +
        '<p class="muted">Se muestran en <b>/politicas.html</b> (pie de página). Usa los botones para dar formato o insertar imágenes.</p>' + campos +
        '<div class="modal__ft" style="margin-top:18px"><button class="btn btn--rojo" type="submit"><i class="bi bi-check-lg"></i> Guardar políticas</button></div></div></form>';

      cont.addEventListener("click", function (e) {
        var b = e.target.closest("button");
        if (!b) return;
        var det = b.closest("details");
        var ta = det ? det.querySelector("textarea") : null;
        if (b.hasAttribute("data-b") && ta) {
          var partes = b.getAttribute("data-b").split("|");
          envolver(ta, partes[0], partes[1] || "");
        } else if (b.hasAttribute("data-imagen") && det) {
          det.querySelector(".ph-file").click();
        } else if (b.hasAttribute("data-plantilla") && ta) {
          ta.value = PLANTILLAS_POLITICAS[b.getAttribute("data-plantilla")] || "";
        }
      });
      cont.addEventListener("change", function (e) {
        var f = e.target.closest(".ph-file");
        if (!f) return;
        var det = f.closest("details");
        var ta = det ? det.querySelector("textarea") : null;
        if (ta && f.files[0]) { subirImagenPolitica(ta, f.files[0]); f.value = ""; }
      });

      $("#f-politicas").addEventListener("submit", async function (e) {
        e.preventDefault();
        var f = new FormData(e.target);
        try {
          for (var i = 0; i < POLITICAS.length; i++) {
            var p = POLITICAS[i];
            var claves = [p.clave, p.clave + "_activa"];
            for (var j = 0; j < claves.length; j++) {
              var k = claves[j];
              var val = k === p.clave ? (f.get(k) || "") : (f.get(k) ? "true" : "false");
              var existe = config.find(function (c) { return c.clave === k; });
              if (existe) await supa("PATCH", "/rest/v1/Configuracion?id=eq." + existe.id, { valor: val });
              else await supa("POST", "/rest/v1/Configuracion", { clave: k, valor: val });
            }
          }
          toast("Políticas guardadas. Pulsa 'Publicar cambios' para aplicarlas.");
        } catch (err) { toast(err.message, false); }
      });
    } catch (e) { cont.innerHTML = errCard(e); }
  }

  /* ============================== CONFIGURACIÓN ============================== */
  var CFG_META = [
    { clave: "marca", label: "Marca", tipo: "text", g: "Identidad" },
    { clave: "lema", label: "Lema", tipo: "text", g: "Identidad" },
    { clave: "descripcion", label: "Descripción", tipo: "area", g: "Identidad" },
    { clave: "logo", label: "Ruta del logo", tipo: "text", g: "Identidad" },
    { clave: "favicon", label: "Favicon", tipo: "text", g: "Identidad" },
    { clave: "colores", label: "Colores de marca (JSON)", tipo: "json", g: "Identidad" },
    { clave: "whatsapp", label: "WhatsApp (52 + 10 dígitos)", tipo: "text", g: "Contacto" },
    { clave: "whatsappBonito", label: "WhatsApp (formato bonito)", tipo: "text", g: "Contacto" },
    { clave: "email", label: "Correo principal", tipo: "text", g: "Contacto" },
    { clave: "emailAlt", label: "Correo facturación", tipo: "text", g: "Contacto" },
    { clave: "direccion", label: "Dirección", tipo: "text", g: "Contacto" },
    { clave: "horario", label: "Horario", tipo: "text", g: "Contacto" },
    { clave: "facebook", label: "Facebook (URL)", tipo: "text", g: "Redes" },
    { clave: "instagram", label: "Instagram (URL)", tipo: "text", g: "Redes" },
    { clave: "moneda", label: "Moneda", tipo: "text", g: "Precios y envío" },
    { clave: "simbolo", label: "Símbolo de moneda", tipo: "text", g: "Precios y envío" },
    { clave: "impuestos", label: "Impuestos (IVA, ISR, etc.)", tipo: "json", g: "Precios y envío" },
    { clave: "envio", label: "Costo de envío", tipo: "number", g: "Precios y envío" },
    { clave: "envioGratisDesde", label: "Envío gratis desde", tipo: "number", g: "Precios y envío" },
    { clave: "envioGratisActivo", label: "Activar envío gratis", tipo: "bool", g: "Precios y envío" },
    { clave: "mesesSinIntereses", label: "Mensaje de MSI", tipo: "text", g: "Precios y envío" },
    { clave: "msiActivo", label: "Mostrar mensaje de MSI", tipo: "bool", g: "Precios y envío" },
    { clave: "pagos", label: "Pagos (JSON)", tipo: "json", g: "Precios y envío" },
    { clave: "suspension", label: "Suspender ventas en línea (modo catálogo)", tipo: "bool", g: "Ventas y pagos" },
    { clave: "loginDeshabilitado", label: "Desactivar inicio de sesión y usuarios", tipo: "bool", g: "Ventas y pagos" },
    { clave: "mantenimiento", label: "Modo mantenimiento", tipo: "bool", g: "Ventas y pagos" },
    { clave: "talleres", label: "Talleres (JSON)", tipo: "json", g: "Precios y envío" },
    { clave: "porPagina", label: "Artículos por página", tipo: "number", g: "Catálogo e imágenes" },
    { clave: "modoImagenes", label: "Modo de imágenes (auto|hotlink|local)", tipo: "text", g: "Catálogo e imágenes" },
    { clave: "extImagenes", label: "Extensión de imágenes", tipo: "text", g: "Catálogo e imágenes" },
    { clave: "hotlink", label: "Hotlink (JSON)", tipo: "json", g: "Catálogo e imágenes" },
    { clave: "particulas", label: "Partículas activas", tipo: "bool", g: "Animaciones" },
    { clave: "particulasMax", label: "Partículas (máx)", tipo: "number", g: "Animaciones" },
    { clave: "aos", label: "Animaciones AOS", tipo: "bool", g: "Animaciones" },
    { clave: "animaciones", label: "Animaciones", tipo: "bool", g: "Animaciones" },
    { clave: "url", label: "URL del sitio", tipo: "text", g: "SEO" },
    { clave: "titulo", label: "Título SEO", tipo: "text", g: "SEO" },
    { clave: "cache", label: "Versión de caché", tipo: "text", g: "SEO" },
    { clave: "faq", label: "Preguntas frecuentes (JSON)", tipo: "json", g: "FAQ (JSON)" },
  ];
  var CFG_DESC = {
    marca: "Nombre de la marca que se muestra en la tienda y en los correos.",
    lema: "Frase corta que acompaña a la marca.",
    descripcion: "Descripción breve del negocio (se usa en SEO y en la tienda).",
    logo: "Ruta o URL de la imagen del logo.",
    favicon: "Ícono pequeño de la pestaña del navegador.",
    colores: "Colores personalizados de la interfaz (formato JSON).",
    whatsapp: "Número de WhatsApp para contacto y pedidos (con código de país).",
    whatsappBonito: "El mismo WhatsApp, en formato legible para mostrar.",
    email: "Correo de contacto general.",
    emailAlt: "Correo para facturas y comprobantes.",
    direccion: "Domicilio físico del taller.",
    horario: "Horario de atención.",
    facebook: "Enlace a la página de Facebook.",
    instagram: "Enlace al perfil de Instagram.",
    moneda: "Código de moneda (ej. MXN).",
    simbolo: "Símbolo de moneda (ej. $).",
    impuestos: "Lista de impuestos que se suman al total (ej. IVA 16%, ISR 1.25%).",
    envio: "Costo estándar del envío.",
    envioGratisDesde: "Monto a partir del cual el envío es gratis.",
    envioGratisActivo: "Activa o desactiva el envío gratis y sus avisos en la tienda.",
    mesesSinIntereses: "Texto de meses sin intereses mostrado en la tienda.",
    msiActivo: "Muestra u oculta el mensaje de meses sin intereses.",
    pagos: "Métodos de pago y datos bancarios (SPEI, etc.).",
    suspension: "Activa el modo catálogo: oculta los pagos en línea y manda la compra a WhatsApp.",
    loginDeshabilitado: "Desactiva el inicio de sesión y el registro de clientes en la tienda (el administrador sí puede entrar).",
    mantenimiento: "Muestra una pantalla de 'Estamos en mantenimiento' a los visitantes (solo el administrador puede ver la tienda).",
    talleres: "Lista de talleres o sucursales.",
    porPagina: "Cantidad de productos por página en el catálogo.",
    modoImagenes: "De dónde se toman las imágenes (auto, hotlink o local).",
    extImagenes: "Extensión de archivo de las imágenes.",
    hotlink: "Configuración del servicio de imágenes automáticas.",
    particulas: "Activa las partículas decorativas de la portada.",
    particulasMax: "Cantidad máxima de partículas.",
    aos: "Activa las animaciones al hacer scroll.",
    animaciones: "Activa o desactiva las animaciones en general.",
    url: "Dirección pública del sitio (para SEO).",
    titulo: "Título que aparece en los resultados de búsqueda.",
    cache: "Identificador para forzar la recarga de la caché.",
    faq: "Preguntas y respuestas frecuentes.",
  };
  var configCache = [];
  var adminsCache = [];

  function pintarAdmins() {
    var cont = $("#admins-card");
    if (!cont) return;
    var miId = usuario ? (usuario.sub || usuario.id) : null;
    cont.innerHTML =
      '<div class="toolbar"><button class="btn btn--sm" id="btn-nuevo-admin"><i class="bi bi-person-plus"></i> Nuevo administrador</button>' +
      '<span class="muted">Estas cuentas pueden entrar al panel y gestionar la tienda.</span></div>' +
      '<table><thead><tr><th>Nombre</th><th>Correo</th><th>Teléfono</th><th>Estado</th><th></th></tr></thead><tbody>' +
      adminsCache.map(function (u) {
        return "<tr><td><b>" + esc(u.nombre) + "</b></td><td>" + esc(u.email) + "</td><td>" + esc(u.telefono || "—") + "</td>" +
          "<td>" + (u.activo ? '<span class="badge badge--on">Activo</span>' : '<span class="badge badge--off">Inactivo</span>') + "</td>" +
          '<td class="actions"><button class="btn btn--ghost btn--sm" data-edit="' + u.id + '"><i class="bi bi-pencil"></i></button>' +
          (u.id === miId ? "" : '<button class="btn btn--ghost btn--sm" data-del="' + u.id + '" style="color:var(--rojo)"><i class="bi bi-trash3"></i></button>') + "</td></tr>";
      }).join("") + (adminsCache.length ? "" : '<tr><td colspan="5" class="empty">Sin cuentas de administrador</td></tr>') + "</tbody></table>";
    $("#btn-nuevo-admin").onclick = function () { formAdmin(null); };
    $$("[data-edit]", cont).forEach(function (b) { b.onclick = function () { formAdmin(b.getAttribute("data-edit")); }; });
    $$("[data-del]", cont).forEach(function (b) {
      b.onclick = async function () {
        if (!confirm("¿Eliminar esta cuenta de administrador?")) return;
        try { await supa("DELETE", "/rest/v1/Usuario?id=eq." + b.getAttribute("data-del")); toast("Administrador eliminado"); renderConfiguracion(); }
        catch (e) { toast(e.message, false); }
      };
    });
  }
  function formAdmin(id) {
    var u = id ? adminsCache.find(function (x) { return x.id === id; }) : null;
    var body =
      '<form id="f-admin">' +
      fld("Nombre *", input("nombre", u ? u.nombre : "")) +
      '<div class="row"><div class="field"><label>Correo *</label>' + input("email", u ? u.email : "", "email") + "</div>" +
      '<div class="field"><label>Teléfono</label>' + input("telefono", u ? u.telefono : "") + "</div></div>" +
      fld("Contraseña <span class=hint>" + (u ? "Déjala vacía para no cambiarla" : "Requerida al crear") + "</span>", input("password", "", "password")) +
      check("activo", u ? u.activo !== false : true, "Activo") +
      '<div class="modal__ft"><button type="button" class="btn btn--ghost" data-cerrar>Cancelar</button><button class="btn btn--rojo" type="submit">Guardar</button></div>' +
      "</form>";
    modal(u ? "Editar administrador" : "Nuevo administrador", body);
    $("#f-admin").addEventListener("submit", async function (e) {
      e.preventDefault();
      var f = new FormData(e.target);
      try {
        await supa("POST", "/rpc/ek_upsert_usuario", {
          p_id: u ? u.id : null, p_nombre: f.get("nombre"), p_email: f.get("email"),
          p_password: f.get("password") || "", p_rol: "ADMINISTRADOR", p_telefono: f.get("telefono") || null,
          p_activo: !!f.get("activo"),
        });
        cerrarModal(); toast("Administrador guardado"); renderConfiguracion();
      } catch (err) { toast(err.message, false); }
    });
  }

  var editoresJSON = {};

  function initEditorTalleres(mapa) {
    var cont = $("#editor-talleres");
    if (!cont) return;
    var lista = [];
    try { lista = JSON.parse(mapa.talleres || "[]"); } catch (e) { lista = []; }
    if (!Array.isArray(lista)) lista = [];
    function pintar() {
      cont.innerHTML = lista.map(function (v, i) {
        return '<div class="cfg-fila"><input class="talleres-val" data-i="' + i + '" value="' + esc(v) + '" placeholder="Ej. Ciudad de México">' +
          '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '"><i class="bi bi-x-lg"></i></button></div>';
      }).join("") + '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar taller</button>';
    }
    cont.addEventListener("input", function (e) {
      var t = e.target.closest(".talleres-val"); if (t) lista[+t.getAttribute("data-i")] = t.value;
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button"); if (!b) return;
      if (b.hasAttribute("data-agregar")) { lista.push(""); pintar(); }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
    });
    pintar();
    editoresJSON.talleres = { getJSON: function () { return JSON.stringify(lista.filter(function (x) { return String(x).trim() !== ""; })); } };
  }

  function initEditorCinta(mapa) {
    var cont = $("#editor-cinta");
    if (!cont) return;
    var lista = [];
    try { lista = JSON.parse(mapa.cinta || "[]"); } catch (e) { lista = []; }
    if (!Array.isArray(lista)) lista = [];
    if (!lista.length) lista = ["🎄 Navidad · Nov-Dic", "🚚 Envío gratis desde $999", "🎓 Promo graduación: 1 pin gratis por oso", "🎁 Botella personalizada + llavero GRATIS"];
    function pintar() {
      cont.innerHTML = lista.map(function (v, i) {
        return '<div class="cfg-fila"><input class="cinta-val" data-i="' + i + '" value="' + esc(v) + '" placeholder="Ej. 🎄 Navidad · Nov-Dic">' +
          '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '"><i class="bi bi-x-lg"></i></button></div>';
      }).join("") + '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar aviso</button>' +
      '<p class="hint" style="margin-top:6px">Estos textos se muestran deslizándose en la franja superior de la tienda.</p>';
    }
    cont.addEventListener("input", function (e) {
      var t = e.target.closest(".cinta-val"); if (t) lista[+t.getAttribute("data-i")] = t.value;
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button"); if (!b) return;
      if (b.hasAttribute("data-agregar")) { lista.push(""); pintar(); }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
    });
    pintar();
    editoresJSON.cinta = { getJSON: function () { return JSON.stringify(lista.filter(function (x) { return String(x).trim() !== ""; })); } };
  }

  function initEditorHotlink(mapa) {
    var cont = $("#editor-hotlink");
    if (!cont) return;
    var obj = {};
    try { obj = JSON.parse(mapa.hotlink || "{}"); } catch (e) { obj = {}; }
    var campos = [
      { k: "base", l: "Base de imágenes (URL)", ph: "https://loremflickr.com" },
      { k: "respaldo", l: "Respaldo (URL)", ph: "https://placehold.co" },
      { k: "respaldoColor", l: "Color de respaldo", ph: "DA1D2A/FFFFFF" },
      { k: "kwDefault", l: "Palabras clave por defecto", ph: "handmade,craft" },
    ];
    cont.innerHTML = campos.map(function (c) {
      return '<div class="field"><label>' + esc(c.l) + '</label><input name="hotlink-' + c.k + '" value="' + esc(obj[c.k] || "") + '" placeholder="' + esc(c.ph) + '"></div>';
    }).join("");
    editoresJSON.hotlink = { getJSON: function () {
      var out = {};
      campos.forEach(function (c) { var v = cont.querySelector('[name="hotlink-' + c.k + '"]').value.trim(); if (v) out[c.k] = v; });
      return JSON.stringify(out);
    } };
  }

  function initEditorPagos(mapa) {
    var cont = $("#editor-pagos");
    if (!cont) return;
    var obj = {};
    try { obj = JSON.parse(mapa.pagos || "{}"); } catch (e) { obj = {}; }
    var spei = obj.spei || {};
    var metodos = Array.isArray(obj.metodos) ? obj.metodos.slice() : [];
    if (!metodos.length) {
      [["Mercado Pago", obj.mercadopago], ["Clip", obj.clip], ["PayPal", obj.paypal]].forEach(function (m) {
        if (m[1]) metodos.push({ nombre: m[0], url: m[1] });
      });
    }
    function pintar() {
      var h = '<div class="field"><label>SPEI · Banco</label><input name="pagos-spei-banco" value="' + esc(spei.banco || "") + '"></div>' +
        '<div class="row">' +
          '<div class="field"><label>SPEI · Titular</label><input name="pagos-spei-titular" value="' + esc(spei.titular || "") + '"></div>' +
          '<div class="field"><label>SPEI · CLABE</label><input name="pagos-spei-clabe" value="' + esc(spei.clabe || "") + '"></div>' +
        "</div>" +
        '<div class="field"><label>SPEI · Tarjeta</label><input name="pagos-spei-tarjeta" value="' + esc(spei.tarjeta || "") + '"></div>' +
        '<div class="field"><label>Otros métodos de pago</label></div>';
      metodos.forEach(function (m, i) {
        h += '<div class="cfg-fila"><input class="pagos-m-nombre" data-i="' + i + '" value="' + esc(m.nombre || "") + '" placeholder="Nombre">' +
          '<input class="pagos-m-url" data-i="' + i + '" value="' + esc(m.url || "") + '" placeholder="Enlace o descripción">' +
          '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '"><i class="bi bi-x-lg"></i></button></div>';
      });
      h += '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar método</button>';
      cont.innerHTML = h;
    }
    cont.addEventListener("input", function (e) {
      var t = e.target;
      if (t.classList.contains("pagos-m-nombre")) metodos[+t.getAttribute("data-i")].nombre = t.value;
      else if (t.classList.contains("pagos-m-url")) metodos[+t.getAttribute("data-i")].url = t.value;
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button"); if (!b) return;
      if (b.hasAttribute("data-agregar")) { metodos.push({ nombre: "", url: "" }); pintar(); }
      else if (b.hasAttribute("data-quitar")) { metodos.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
    });
    pintar();
    editoresJSON.pagos = { getJSON: function () {
      function g(n) { var el = cont.querySelector('[name="' + n + '"]'); return el ? el.value.trim() : ""; }
      return JSON.stringify({
        spei: { banco: g("pagos-spei-banco"), titular: g("pagos-spei-titular"), clabe: g("pagos-spei-clabe"), tarjeta: g("pagos-spei-tarjeta") },
        metodos: metodos.filter(function (m) { return (m.nombre || "").trim(); }),
      });
    } };
  }

  function initEditorFAQ(mapa) {
    var cont = $("#editor-faq");
    if (!cont) return;
    var lista = [];
    try { lista = JSON.parse(mapa.faq || "[]"); } catch (e) { lista = []; }
    if (!Array.isArray(lista)) lista = [];
    function pintar() {
      cont.innerHTML = lista.map(function (f, i) {
        return '<div class="cfg-faq" data-i="' + i + '">' +
          '<input class="faq-p" data-i="' + i + '" value="' + esc(f.p || "") + '" placeholder="Pregunta">' +
          '<textarea class="faq-r" data-i="' + i + '" rows="2" placeholder="Respuesta">' + esc(f.r || "") + '</textarea>' +
          '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '" style="color:var(--rojo)"><i class="bi bi-x-lg"></i></button></div>';
      }).join("") + '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar pregunta</button>';
    }
    cont.addEventListener("input", function (e) {
      var p = e.target.closest(".faq-p"), r = e.target.closest(".faq-r");
      if (p) lista[+p.getAttribute("data-i")].p = p.value;
      if (r) lista[+r.getAttribute("data-i")].r = r.value;
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button"); if (!b) return;
      if (b.hasAttribute("data-agregar")) { lista.push({ p: "", r: "" }); pintar(); }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
    });
    pintar();
    editoresJSON.faq = { getJSON: function () { return JSON.stringify(lista.filter(function (f) { return (f.p || "").trim(); })); } };
  }

  function initEditorImpuestos(mapa) {
    var cont = $("#editor-impuestos");
    if (!cont) return;
    var lista = [];
    try { lista = JSON.parse(mapa.impuestos || "[]"); } catch (e) { lista = []; }
    if (!Array.isArray(lista)) lista = [];
    function pintar() {
      cont.innerHTML = lista.map(function (im, i) {
        return '<div class="cfg-fila">' +
          '<input class="imp-nombre" data-i="' + i + '" value="' + esc(im.nombre || "") + '" placeholder="Nombre (ej. IVA)">' +
          '<input class="imp-tasa" data-i="' + i + '" type="number" step="0.01" style="flex:0 0 110px" value="' + esc(im.tasa != null ? im.tasa : "") + '" placeholder="% (ej. 16)">' +
          '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '"><i class="bi bi-x-lg"></i></button></div>';
      }).join("") + '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar impuesto</button>' +
        '<p class="hint" style="margin-top:6px">Cada impuesto se calcula sobre el subtotal (después del descuento) y se suma al total. Ejemplo: IVA con tasa 16.</p>';
    }
    cont.addEventListener("input", function (e) {
      var t = e.target;
      if (t.classList.contains("imp-nombre")) lista[+t.getAttribute("data-i")].nombre = t.value;
      else if (t.classList.contains("imp-tasa")) lista[+t.getAttribute("data-i")].tasa = t.value ? Number(t.value) : "";
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button"); if (!b) return;
      if (b.hasAttribute("data-agregar")) { lista.push({ nombre: "", tasa: "" }); pintar(); }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
    });
    pintar();
    editoresJSON.impuestos = { getJSON: function () { return JSON.stringify(lista.filter(function (im) { return (im.nombre || "").trim(); })); } };
  }

  // Sube un icono pequeño y devuelve la URL mediante el callback.
  function subirIcono(callback) {
    var inp = document.createElement("input");
    inp.type = "file"; inp.accept = "image/*"; inp.style.display = "none";
    document.body.appendChild(inp);
    inp.addEventListener("change", function () {
      var file = inp.files[0]; if (!file) return;
      var lector = new FileReader();
      lector.onload = async function () {
        try {
          var res = await fetch("/api/upload", { method: "POST", headers: authHeaders(), body: JSON.stringify({ base64: lector.result, nombre: file.name, tipo: "iconos" }) });
          var d = await res.json();
          if (d.ok && d.url) callback(d.url); else toast(d.error || "Error al subir", false);
        } catch (e) { toast("Error de conexión", false); }
      };
      lector.readAsDataURL(file);
    });
    inp.click();
  }

  // Píldoras de confianza del banner (hasta 3: emoji o icono + texto).
  function initEditorHeroTrust(mapa) {
    var cont = $("#editor-heroTrust");
    if (!cont) return;
    var lista = [];
    try { lista = JSON.parse(mapa.heroTrust || "[]"); } catch (e) { lista = []; }
    if (!Array.isArray(lista)) lista = [];
    function pintar() {
      cont.innerHTML = lista.map(function (it, i) {
        return '<div class="cfg-fila">' +
          '<input class="ht-icono" data-i="' + i + '" value="' + esc(it.icono || "") + '" placeholder="Emoji o URL de icono" style="flex:0 0 150px">' +
          '<input class="ht-texto" data-i="' + i + '" value="' + esc(it.texto || "") + '" placeholder="Texto (ej. Envío gratis desde $999)">' +
          '<button type="button" class="btn btn--ghost btn--sm" data-subir="' + i + '" title="Subir icono"><i class="bi bi-image"></i></button>' +
          '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '"><i class="bi bi-x-lg"></i></button></div>';
      }).join("") +
        (lista.length < 3 ? '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar (máx. 3)</button>' : '') +
        '<p class="hint" style="margin-top:6px">Máximo 3. El icono puede ser un emoji (escríbelo) o una imagen pequeña (botón de subir).</p>';
    }
    cont.addEventListener("input", function (e) {
      var t = e.target;
      if (t.classList.contains("ht-icono")) lista[+t.getAttribute("data-i")].icono = t.value;
      else if (t.classList.contains("ht-texto")) lista[+t.getAttribute("data-i")].texto = t.value;
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button"); if (!b) return;
      if (b.hasAttribute("data-agregar")) { if (lista.length >= 3) return; lista.push({ icono: "", texto: "" }); pintar(); }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
      else if (b.hasAttribute("data-subir")) { var i = +b.getAttribute("data-subir"); subirIcono(function (url) { lista[i].icono = url; pintar(); }); }
    });
    pintar();
    editoresJSON.heroTrust = { getJSON: function () { return JSON.stringify(lista.filter(function (x) { return (x.texto || x.icono || "").trim(); })); } };
  }

  // Confianza del banner, PER BANNER (máx. 3). Devuelve { getValor }.
  function initBannerTrust(inicial) {
    var cont = $("#banner-trust");
    if (!cont) return { getValor: function () { return []; } };
    var lista = (Array.isArray(inicial) ? inicial : []).slice(0, 3).map(function (t) {
      return { icono: (t && t.icono) || "", texto: (t && t.texto) || "" };
    });
    function pintar() {
      cont.innerHTML = lista.map(function (it, i) {
        return '<div class="cfg-fila">' +
          '<input class="bt-icono" data-i="' + i + '" value="' + esc(it.icono) + '" placeholder="Emoji o URL de icono" style="flex:0 0 150px">' +
          '<input class="bt-texto" data-i="' + i + '" value="' + esc(it.texto) + '" placeholder="Texto (ej. Envío gratis desde $999)">' +
          '<button type="button" class="btn btn--ghost btn--sm" data-subir="' + i + '" title="Subir icono"><i class="bi bi-image"></i></button>' +
          '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '"><i class="bi bi-x-lg"></i></button></div>';
      }).join("") +
        (lista.length < 3 ? '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar (máx. 3)</button>' : '') +
        '<p class="hint" style="margin-top:6px">Máximo 3 textos para este banner. Vacío = se usan los textos por defecto.</p>';
    }
    cont.addEventListener("input", function (e) {
      var t = e.target;
      if (t.classList.contains("bt-icono")) lista[+t.getAttribute("data-i")].icono = t.value;
      else if (t.classList.contains("bt-texto")) lista[+t.getAttribute("data-i")].texto = t.value;
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button"); if (!b) return;
      if (b.hasAttribute("data-agregar")) { if (lista.length >= 3) return; lista.push({ icono: "", texto: "" }); pintar(); }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
      else if (b.hasAttribute("data-subir")) { var i = +b.getAttribute("data-subir"); subirIcono(function (url) { lista[i].icono = url; pintar(); }); }
    });
    pintar();
    return { getValor: function () { return lista.filter(function (x) { return (x.texto || x.icono || "").trim(); }); } };
  }

  // Beneficios debajo del banner (icono + título + subtítulo).
  function initEditorBeneficios(mapa) {
    var cont = $("#editor-beneficios");
    if (!cont) return;
    var lista = [];
    try { lista = JSON.parse(mapa.beneficios || "[]"); } catch (e) { lista = []; }
    if (!Array.isArray(lista)) lista = [];
    function pintar() {
      cont.innerHTML = lista.map(function (b, i) {
        return '<div class="cfg-faq" data-i="' + i + '">' +
          '<div class="cfg-fila">' +
            '<input class="bn-icono" data-i="' + i + '" value="' + esc(b.icono || "") + '" placeholder="Emoji o URL de icono" style="flex:0 0 150px">' +
            '<button type="button" class="btn btn--ghost btn--sm" data-subir="' + i + '" title="Subir icono"><i class="bi bi-image"></i></button>' +
            '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '" style="color:var(--rojo)"><i class="bi bi-x-lg"></i></button>' +
          "</div>" +
          '<input class="bn-titulo" data-i="' + i + '" value="' + esc(b.titulo || "") + '" placeholder="Título (ej. 100% personalizable)">' +
          '<input class="bn-sub" data-i="' + i + '" value="' + esc(b.subtitulo || "") + '" placeholder="Subtítulo (ej. Tu nombre, foto o logo)">' +
        "</div>";
      }).join("") + '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar beneficio</button>' +
        '<p class="hint" style="margin-top:6px">Si dejas la lista vacía, la franja de beneficios no se muestra.</p>';
    }
    cont.addEventListener("input", function (e) {
      var t = e.target, i = +t.getAttribute("data-i");
      if (t.classList.contains("bn-icono")) lista[i].icono = t.value;
      else if (t.classList.contains("bn-titulo")) lista[i].titulo = t.value;
      else if (t.classList.contains("bn-sub")) lista[i].subtitulo = t.value;
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button"); if (!b) return;
      if (b.hasAttribute("data-agregar")) { lista.push({ icono: "", titulo: "", subtitulo: "" }); pintar(); }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
      else if (b.hasAttribute("data-subir")) { var i = +b.getAttribute("data-subir"); subirIcono(function (url) { lista[i].icono = url; pintar(); }); }
    });
    pintar();
    editoresJSON.beneficios = { getJSON: function () { return JSON.stringify(lista.filter(function (x) { return (x.titulo || "").trim(); })); } };
  }

  var HOME_SECCIONES = [
    { k: "tendencia", l: "Artículos en tendencia", kicker: "Lo más vendido", titulo: "Artículos en tendencia 🔥", subtitulo: "Los favoritos de nuestros clientes esta temporada. Agrega al carrito o pide tu personalizado por WhatsApp." },
    { k: "dotd", l: "Oferta del día", kicker: "Solo por hoy", titulo: "Oferta del día ⏰", subtitulo: "" },
    { k: "temporada", l: "Categorías de temporada", kicker: "Por temporada", titulo: "Categorías de temporada 🎉", subtitulo: "Preparamos el taller para cada fecha del año. Aparta con anticipación: los personalizados se agotan rápido." },
    { k: "ofertas", l: "Ofertas de la semana", kicker: "Ahorra hoy", titulo: "Ofertas de la semana 💥", subtitulo: "Precios rebajados por tiempo limitado. Mientras haya stock." },
    { k: "categorias", l: "Más categorías", kicker: "Explora el taller", titulo: "Más categorías del catálogo", subtitulo: "MDF, DTF UV, textiles, lámparas LED, bodas, hogar y todo lo que podemos personalizar para ti." },
    { k: "resenas", l: "Reseñas", kicker: "Opiniones reales", titulo: "Lo que dicen nuestros clientes ⭐", subtitulo: "Bodas, graduaciones, escuelas y regalos que ya están en manos de alguien feliz." },
    { k: "blog", l: "Blog", kicker: "Ideas y guías", titulo: "Del blog del taller 📝", subtitulo: "Ideas para decorar, ideas para regalar y todo sobre DTF UV y MDF explicado fácil." },
    { k: "faq", l: "Preguntas frecuentes", kicker: "Antes de comprar", titulo: "Preguntas frecuentes", subtitulo: "" },
    { k: "contacto", l: "Contacto rápido", kicker: "Atención personalizada", titulo: "¿Traes una idea? La hacemos realidad", subtitulo: "" },
    { k: "ideas", l: "Ideas de temporada", kicker: "", titulo: "", subtitulo: "" },
    { k: "stats", l: "Números del taller", kicker: "Taller Creativo EK en números", titulo: "Un taller pequeño con clientes muy felices", subtitulo: "" },
  ];

  function initEditorHomeSecciones(mapa) {
    var cont = $("#editor-homeSecciones");
    if (!cont) return;
    var obj = {};
    try { obj = JSON.parse(mapa.homeSecciones || "{}"); } catch (e) { obj = {}; }
    HOME_SECCIONES.forEach(function (s) {
      if (!obj[s.k]) obj[s.k] = { visible: true, kicker: s.kicker, titulo: s.titulo, subtitulo: s.subtitulo };
    });
    function pintar() {
      cont.innerHTML = HOME_SECCIONES.map(function (s) {
        var c = obj[s.k];
        return '<div class="cfg-faq" data-k="' + s.k + '">' +
          '<div class="cfg-fila"><label class="check" style="margin:0"><input type="checkbox" class="hs-visible" data-k="' + s.k + '"' + (c.visible !== false ? " checked" : "") + '> ' + esc(s.l) + '</label></div>' +
          '<input class="hs-kicker" data-k="' + s.k + '" value="' + esc(c.kicker || "") + '" placeholder="Etiqueta (kicker)">' +
          '<input class="hs-titulo" data-k="' + s.k + '" value="' + esc(c.titulo || "") + '" placeholder="Título">' +
          '<input class="hs-sub" data-k="' + s.k + '" value="' + esc(c.subtitulo || "") + '" placeholder="Subtítulo">' +
        "</div>";
      }).join("");
    }
    cont.addEventListener("change", function (e) {
      var t = e.target;
      if (t.classList.contains("hs-visible")) obj[t.getAttribute("data-k")].visible = t.checked;
    });
    cont.addEventListener("input", function (e) {
      var t = e.target, k = t.getAttribute("data-k");
      if (t.classList.contains("hs-kicker")) obj[k].kicker = t.value;
      else if (t.classList.contains("hs-titulo")) obj[k].titulo = t.value;
      else if (t.classList.contains("hs-sub")) obj[k].subtitulo = t.value;
    });
    pintar();
    editoresJSON.homeSecciones = { getJSON: function () { return JSON.stringify(obj); } };
  }

  // Selección manual del contenido de cada sección de la portada.
  async function initEditorSeleccion(mapa) {
    var cont = $("#editor-seleccion");
    if (!cont) return;
    var sel = {};
    try { sel = JSON.parse(mapa.seleccionHome || "{}"); } catch (e) { sel = {}; }
    var [resenas, posts] = await Promise.all([
      supa("GET", "/rest/v1/Resena?select=nombre,texto&aprobada=eq.true&order=creadoEn.asc").catch(function () { return []; }),
      supa("GET", "/rest/v1/Articulo?select=slug,titulo&publicado=eq.true&order=creadoEn.desc").catch(function () { return []; }),
    ]);
    var prods = (constructorProds || []).slice().sort(function (a, b) { return (a.nombre || "").localeCompare(b.nombre || ""); });
    var cats = (constructorCats || []).slice().sort(function (a, b) { return (a.nombre || "").localeCompare(b.nombre || ""); });

    function chk(name, valor, etiqueta) {
      var arr = sel[name] || [];
      return '<label class="check" style="display:block;margin:3px 0"><input type="checkbox" data-sel="' + name + '" value="' + esc(valor) + '"' + (arr.indexOf(valor) > -1 ? " checked" : "") + '> ' + etiqueta + "</label>";
    }
    function detalle(titulo, html) { return "<details><summary>" + esc(titulo) + "</summary><div class='sel-scroll'>" + html + "</div></details>"; }

    cont.innerHTML =
      '<p class="muted" style="margin:0 0 8px">Marca los artículos/categorías/reseñas/entradas que quieres. Una sección vacía usa la selección automática. Los cambios se ven al publicar.</p>' +
      detalle("Artículos en tendencia (productos)", prods.map(function (p) { return chk("tendencia", p.slug, esc(p.nombre)); }).join("")) +
      detalle("Oferta del día (se usa el primero marcado)", prods.filter(function (p) { return p.precioAnterior && p.precioAnterior > p.precioMinorista; }).map(function (p) { return chk("dotd", p.slug, esc(p.nombre)); }).join("")) +
      detalle("Ofertas de la semana (productos)", prods.filter(function (p) { return p.precioAnterior && p.precioAnterior > p.precioMinorista; }).map(function (p) { return chk("ofertas", p.slug, esc(p.nombre)); }).join("")) +
      detalle("Categorías de temporada", cats.filter(function (c) { return c.grupo === "temporada"; }).map(function (c) { return chk("temporada", c.slug, esc(c.nombre)); }).join("")) +
      detalle("Más categorías del catálogo", cats.filter(function (c) { return c.grupo === "producto"; }).map(function (c) { return chk("categorias", c.slug, esc(c.nombre)); }).join("")) +
      detalle("Ideas de temporada (categorías)", cats.map(function (c) { return chk("ideas", c.slug, esc(c.nombre)); }).join("")) +
      detalle("Reseñas", resenas.map(function (r) { return chk("resenas", r.nombre, esc(r.nombre)); }).join("")) +
      detalle("Blog", posts.map(function (p) { return chk("blog", p.slug, esc(p.titulo)); }).join(""));

    cont.addEventListener("change", function (e) {
      var t = e.target;
      if (!t.hasAttribute("data-sel")) return;
      var k = t.getAttribute("data-sel"), v = t.value;
      if (!sel[k]) sel[k] = [];
      var i = sel[k].indexOf(v);
      if (t.checked && i < 0) sel[k].push(v);
      else if (!t.checked && i > -1) sel[k].splice(i, 1);
    });
    editoresJSON.seleccionHome = { getJSON: function () { return JSON.stringify(sel); } };
  }

  // Números de la sección "Taller Creativo EK en números".
  function initEditorStats(mapa) {
    var cont = $("#editor-stats");
    if (!cont) return;
    var lista = [];
    try { lista = JSON.parse(mapa.stats || "[]"); } catch (e) { lista = []; }
    if (!Array.isArray(lista)) lista = [];
    if (!lista.length) lista = [{ n: 100, t: "Artículos en catálogo" }, { n: 29246, t: "Piezas vendidas" }, { n: 480, t: "Eventos y bodas atendidos" }, { n: 22, t: "Categorías disponibles" }];
    function pintar() {
      cont.innerHTML = lista.map(function (s, i) {
        return '<div class="cfg-fila"><input class="st-n" type="number" data-i="' + i + '" value="' + esc(s.n) + '" placeholder="Número" style="flex:0 0 120px">' +
          '<input class="st-t" data-i="' + i + '" value="' + esc(s.t || "") + '" placeholder="Texto (ej. Artículos en catálogo)">' +
          '<button type="button" class="btn btn--ghost btn--sm" data-quitar="' + i + '" style="color:var(--rojo)"><i class="bi bi-x-lg"></i></button></div>';
      }).join("") + '<button type="button" class="btn btn--sm btn--ghost" data-agregar><i class="bi bi-plus-lg"></i> Agregar número</button>';
    }
    cont.addEventListener("input", function (e) {
      var t = e.target, i = +t.getAttribute("data-i");
      if (t.classList.contains("st-n")) lista[i].n = Number(t.value) || 0;
      else if (t.classList.contains("st-t")) lista[i].t = t.value;
    });
    cont.addEventListener("click", function (e) {
      var b = e.target.closest("button"); if (!b) return;
      if (b.hasAttribute("data-agregar")) { lista.push({ n: 0, t: "" }); pintar(); }
      else if (b.hasAttribute("data-quitar")) { lista.splice(+b.getAttribute("data-quitar"), 1); pintar(); }
    });
    pintar();
    editoresJSON.stats = { getJSON: function () { return JSON.stringify(lista.filter(function (s) { return (s.t || "").trim() !== ""; })); } };
  }

  async function renderConfiguracion() {
    var cont = $("#contenido");
    cont.innerHTML = '<div class="card"><p class="muted">Cargando…</p></div>';
    try {
      var [config, admins] = await Promise.all([
        supa("GET", "/rest/v1/Configuracion?select=id,clave,valor"),
        supa("GET", "/rest/v1/Usuario?select=id,nombre,email,telefono,activo&rol=eq.ADMINISTRADOR&order=creadoEn.asc"),
      ]);
      configCache = config;
      adminsCache = admins;
      var mapa = {};
      configCache.forEach(function (c) { mapa[c.clave] = c.valor; });
      function campoHTML(m) {
        var v = mapa[m.clave] !== undefined ? mapa[m.clave] : "";
        var desc = CFG_DESC[m.clave] ? '<small class="cfg-desc">' + esc(CFG_DESC[m.clave]) + "</small>" : "";
        if (m.tipo === "area") return '<div class="field"><label>' + esc(m.label) + "</label>" + desc + '<textarea name="' + m.clave + '" rows="3">' + esc(v) + "</textarea></div>";
        if (m.tipo === "json") {
          if (["pagos", "talleres", "hotlink", "faq", "cinta", "impuestos"].indexOf(m.clave) > -1) {
            return '<div class="field"><label>' + esc(m.label) + '</label>' + desc + '<div id="editor-' + m.clave + '"></div><input type="hidden" name="' + m.clave + '"></div>';
          }
          return '<div class="field"><label>' + esc(m.label) + ' <span class="hint">(JSON válido)</span></label>' + desc + '<textarea name="' + m.clave + '" rows="5">' + esc(v) + "</textarea></div>";
        }
        if (m.tipo === "bool") return '<div class="field"><label>' + esc(m.label) + "</label>" + desc + check(m.clave, v === "true", "Activado") + "</div>";
        return '<div class="field"><label>' + esc(m.label) + "</label>" + desc + '<input name="' + m.clave + '" type="' + (m.tipo === "number" ? "number" : "text") + '" value="' + esc(v) + '"></div>';
      }
      var grupos = [];
      CFG_META.forEach(function (m) {
        var g = grupos.find(function (x) { return x.nombre === m.g; });
        if (!g) { g = { nombre: m.g, items: [] }; grupos.push(g); }
        g.items.push(m);
      });
      var campos = grupos.map(function (g) {
        return '<details open class="cfg-grupo"><summary><i class="bi bi-chevron-right"></i> ' + esc(g.nombre) + "</summary><div>" +
          g.items.map(campoHTML).join("") + "</div></details>";
      }).join("");
      cont.innerHTML =
        '<div class="card"><h2>👑 Cuentas de administrador</h2><p class="muted">Las cuentas que pueden entrar a este panel se gestionan aquí (no aparecen en Clientes).</p><div id="admins-card"></div></div>' +
        '<form id="f-conf">' +
        '<div class="card"><h2>Logo y favicon</h2><p class="muted">Súbelos desde aquí; se aplican en la tienda al publicar.</p>' +
          '<div class="row">' +
            '<div class="field"><label>Logo</label><input type="file" id="up-logo" accept="image/*"><small class="hint" id="logo-estado"></small></div>' +
            '<div class="field"><label>Favicon (ícono de la pestaña)</label><input type="file" id="up-favicon" accept="image/*"><small class="hint" id="favicon-estado"></small></div>' +
          '</div></div>' +
        '<div class="card"><h2>Datos de la tienda</h2><p class="muted">Estos valores se aplican a la interfaz al publicar.</p>' + campos +
        '<div class="modal__ft" style="margin-top:18px"><button class="btn btn--rojo" type="submit"><i class="bi bi-check-lg"></i> Guardar configuración</button></div></div></form>';
      pintarAdmins();
      initEditorTalleres(mapa);
      initEditorHotlink(mapa);
      initEditorPagos(mapa);
      initEditorFAQ(mapa);
      initEditorImpuestos(mapa);
      $("#f-conf").addEventListener("submit", async function (e) {
        e.preventDefault();
        var f = new FormData(e.target);
        try {
          for (var i = 0; i < CFG_META.length; i++) {
            var m = CFG_META[i];
            var val = f.get(m.clave) || "";
            if (m.tipo === "json") {
              if (editoresJSON[m.clave]) val = editoresJSON[m.clave].getJSON();
              else { try { val = JSON.stringify(JSON.parse(val)); } catch (err) { toast("JSON inválido en: " + m.clave, false); return; } }
            }
            if (m.tipo === "number") val = String(Number(val) || 0);
            if (m.tipo === "bool") val = f.get(m.clave) ? "true" : "false";
            var existe = configCache.find(function (c) { return c.clave === m.clave; });
            if (existe) await supa("PATCH", "/rest/v1/Configuracion?id=eq." + existe.id, { valor: val });
            else await supa("POST", "/rest/v1/Configuracion", { clave: m.clave, valor: val });
          }
          toast("Configuración guardada. Pulsa 'Publicar cambios' para aplicarla a la tienda.");
        } catch (err) { toast(err.message, false); }
      });
      // Subida de logo y favicon
      function subirLogoFavicon(input, estadoId, camposDestino) {
        var file = input.files[0];
        if (!file) return;
        var estado = $("#" + estadoId);
        if (estado) estado.textContent = "Subiendo…";
        var lector = new FileReader();
        lector.onload = async function () {
          try {
            var res = await fetch("/api/upload", { method: "POST", headers: authHeaders(), body: JSON.stringify({ base64: lector.result, nombre: file.name, tipo: "logo" }) });
            var d = await res.json();
            if (d.ok && d.url) {
              camposDestino.forEach(function (n) {
                var inp = document.querySelector('#f-conf [name="' + n + '"]');
                if (inp) inp.value = d.url;
              });
              if (estado) estado.textContent = "✔ Subido";
            } else if (estado) estado.textContent = "Error: " + (d.error || "desconocido");
          } catch (e) { if (estado) estado.textContent = "Error de conexión"; }
        };
        lector.readAsDataURL(file);
      }
      var upLogo = $("#up-logo"), upFav = $("#up-favicon");
      if (upLogo) upLogo.addEventListener("change", function () { subirLogoFavicon(upLogo, "logo-estado", ["logo"]); });
      if (upFav) upFav.addEventListener("change", function () { subirLogoFavicon(upFav, "favicon-estado", ["favicon", "favicon32", "appleIcon"]); });
    } catch (e) { cont.innerHTML = errCard(e); }
  }

  function errCard(e) { return '<div class="card"><div class="empty">Error: ' + esc(e.message) + "</div></div>"; }

  /* ============================== ARRANQUE ============================== */
  validarSesion().then(function (ok) { if (ok) route(); });
})();
