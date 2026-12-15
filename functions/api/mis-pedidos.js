/*
 * Propiedad de Taller Creativo EK · diciembre de 2026
 * Desarrollado por Luis Alan Álvarez Ramírez
 */
// GET /api/mis-pedidos  →  historial de pedidos del cliente autenticado
import { json, cors, verifyJwt, tokenDe } from "../_lib/auth.mjs";
import { rest } from "../_lib/db.mjs";

export async function onRequest(context) {
  const env = context.env;
  const payload = await verifyJwt(tokenDe(context.request), env.JWT_SECRET);
  if (!payload) return cors(json({ ok: false, error: "No autorizado" }, 401));

  const uid = payload.sub;
  try {
    const [pedidos, detalles, productos] = await Promise.all([
      rest(env, "/rest/v1/Pedido?select=id,codigo,estado,total,creadoEn,direccionEnvio,metodoPago&usuarioId=eq." + uid + "&order=creadoEn.desc"),
      rest(env, "/rest/v1/DetallePedido?select=pedidoId,productoId,nombreProducto,cantidad,precioUnitario,talla"),
      rest(env, "/rest/v1/Producto?select=id,slug"),
    ]);
    const peds = pedidos.ok ? pedidos.data : [];
    const dets = detalles.ok ? detalles.data : [];
    const prods = productos.ok ? productos.data : [];

    const slugPorId = {};
    (Array.isArray(prods) ? prods : []).forEach((p) => { slugPorId[p.id] = p.slug; });

    const lista = (Array.isArray(peds) ? peds : []).map((p) => {
      const items = (Array.isArray(dets) ? dets : [])
        .filter((d) => d.pedidoId === p.id)
        .map((d) => ({ slug: slugPorId[d.productoId] || "", nombre: d.nombreProducto, cantidad: d.cantidad, precio: d.precioUnitario, talla: d.talla || "" }));
      return { id: p.id, codigo: p.codigo, estado: p.estado, total: p.total, creadoEn: p.creadoEn, direccionEnvio: p.direccionEnvio, metodoPago: p.metodoPago, items };
    });

    return cors(json({ ok: true, pedidos: lista }));
  } catch (e) {
    return cors(json({ ok: false, error: e.message }, 500));
  }
}
