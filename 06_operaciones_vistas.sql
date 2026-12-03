-- =====================================================================
-- PROYECTO FINAL - BASE DE DATOS 1 - Salon de Belleza MUSA
-- Script: 06_operaciones_vistas.sql
-- Descripcion: 3 operaciones habituales del negocio + 3 vistas.
-- =====================================================================

-- OPERACION 1: Registrar una venta completa (orden + servicios + caja)
BEGIN;
INSERT INTO orden_servicio (n_comprobante, fecha, id_cliente, total, observacion)
VALUES ('N-2600','2023-11-20',
        (SELECT id_cliente FROM cliente WHERE nombre='MARIA' LIMIT 1),
        0, 'Operacion: venta con descuento de stock');
INSERT INTO detalle_orden
   (id_orden, id_servicio, id_profesional, id_metodo,
    precio_cobrado, porcentaje_comision, monto_comision, monto_pelu)
VALUES
   ((SELECT id_orden FROM orden_servicio WHERE n_comprobante='N-2600'),
    (SELECT id_servicio FROM servicio WHERE nombre='HIDRATACION LOREAL'),
    1, 2, 180.00, 30.00, 54.00, 126.00),
   ((SELECT id_orden FROM orden_servicio WHERE n_comprobante='N-2600'),
    (SELECT id_servicio FROM servicio WHERE nombre='MANICURE'),
    3, 2, 40.00, 40.00, 16.00, 24.00);
UPDATE orden_servicio
SET total = (SELECT SUM(precio_cobrado) FROM detalle_orden
             WHERE id_orden = orden_servicio.id_orden)
WHERE n_comprobante = 'N-2600';
INSERT INTO movimiento_caja (fecha, tipo, monto, id_metodo, concepto, detalle, id_detalle_orden)
SELECT NOW(), 'INGRESO', SUM(d.precio_cobrado), 2, 'VENTA_SERVICIO',
       'Ingreso orden N-2600', MIN(d.id_detalle)
FROM detalle_orden d
WHERE d.id_orden = (SELECT id_orden FROM orden_servicio WHERE n_comprobante='N-2600');
SELECT 'Orden creada' AS paso, n_comprobante, fecha, total FROM orden_servicio WHERE n_comprobante='N-2600';
SELECT 'Detalles' AS paso, s.nombre, d.precio_cobrado, d.monto_comision
FROM detalle_orden d JOIN servicio s ON d.id_servicio = s.id_servicio
WHERE d.id_orden = (SELECT id_orden FROM orden_servicio WHERE n_comprobante='N-2600');
SELECT 'Caja' AS paso, monto, concepto, detalle FROM movimiento_caja WHERE detalle LIKE '%N-2600%';
COMMIT;

-- OPERACION 2: Anular un pedido
SELECT 'Antes' AS paso, id_pedido, fecha, total, estado FROM pedido WHERE id_pedido = 4;
BEGIN;
UPDATE pedido SET estado = 'ANULADO' WHERE id_pedido = 4;
COMMIT;
SELECT 'Despues' AS paso, id_pedido, fecha, total, estado FROM pedido WHERE id_pedido = 4;

-- OPERACION 3: Actualizar el precio de venta de un producto
SELECT 'Antes' AS paso, nombre, precio_costo, precio_venta, stock_actual FROM producto WHERE nombre = 'ESMALTE IMPALA';
BEGIN;
UPDATE producto SET precio_venta = 25.00 WHERE nombre = 'ESMALTE IMPALA';
COMMIT;
SELECT 'Despues' AS paso, nombre, precio_costo, precio_venta, stock_actual FROM producto WHERE nombre = 'ESMALTE IMPALA';

-- Vista 1: v_resumen_caja_diario (rol: dueno)
CREATE OR REPLACE VIEW v_resumen_caja_diario AS
SELECT fecha::date AS fecha,
       SUM(CASE WHEN tipo='INGRESO' THEN monto ELSE 0 END) AS ingresos_bs,
       SUM(CASE WHEN tipo='EGRESO' THEN monto ELSE 0 END) AS egresos_bs,
       SUM(CASE WHEN tipo='INGRESO' THEN monto ELSE -monto END) AS saldo_dia_bs,
       COUNT(*) AS movimientos
FROM movimiento_caja GROUP BY fecha::date ORDER BY fecha::date DESC;
SELECT * FROM v_resumen_caja_diario LIMIT 10;

-- Vista 2: v_profesional_productividad (rol: supervisora)
CREATE OR REPLACE VIEW v_profesional_productividad AS
SELECT p.id_profesional, p.nombre || ' ' || p.apellido AS profesional, p.cargo,
       COUNT(d.id_detalle) AS servicios_realizados,
       ROUND(SUM(d.precio_cobrado), 2) AS ingreso_generado_bs,
       ROUND(SUM(d.monto_comision), 2) AS comision_generada_bs,
       ROUND(AVG(d.precio_cobrado), 2) AS ticket_promedio_bs
FROM profesional p JOIN detalle_orden d ON p.id_profesional = d.id_profesional
WHERE p.activo = TRUE
GROUP BY p.id_profesional, p.nombre, p.apellido, p.cargo
ORDER BY ingreso_generado_bs DESC;
SELECT * FROM v_profesional_productividad;

-- Vista 3: v_stock_bajo (rol: encargada de inventario)
CREATE OR REPLACE VIEW v_stock_bajo AS
SELECT p.id_producto, p.nombre, p.marca, cp.nombre AS categoria,
       p.stock_actual, p.stock_minimo, p.precio_costo,
       (p.stock_minimo - p.stock_actual) AS unidades_a_comprar
FROM producto p JOIN categoria_producto cp ON p.id_categoria = cp.id_categoria
WHERE p.stock_actual < p.stock_minimo
ORDER BY (p.stock_minimo - p.stock_actual) DESC;
SELECT * FROM v_stock_bajo;

-- Fin del script 06_operaciones_vistas.sql
