-- =====================================================================
-- PROYECTO FINAL - BASE DE DATOS 1 - Salon de Belleza MUSA
-- Script: 04_dml.sql
-- Descripcion: Operaciones INSERT, UPDATE y DELETE con verificacion
--              (SELECT antes y despues) sobre la base cargada.
-- =====================================================================

-- INSERT: registrar un nuevo cliente
SELECT COUNT(*) AS clientes_antes FROM cliente;
INSERT INTO cliente (nombre, apellido, telefono, fecha_registro)
VALUES ('CAMILA', 'SANDOVAL', '70190000', '2023-11-15');
SELECT id_cliente, nombre, apellido, telefono FROM cliente
WHERE nombre = 'CAMILA' AND apellido = 'SANDOVAL';

-- INSERT: registrar una nueva orden con su detalle
SELECT COUNT(*) AS ordenes_antes FROM orden_servicio;
INSERT INTO orden_servicio (n_comprobante, fecha, id_cliente, total, observacion)
VALUES ('N-2599','2023-11-15',
        (SELECT id_cliente FROM cliente WHERE nombre='CAMILA' AND apellido='SANDOVAL'),
        205.00, 'Nueva cliente - hidratacion + corte');
SELECT id_orden, n_comprobante, fecha, total FROM orden_servicio WHERE n_comprobante = 'N-2599';

INSERT INTO detalle_orden
   (id_orden, id_servicio, id_profesional, id_metodo,
    precio_cobrado, porcentaje_comision, monto_comision, monto_pelu)
VALUES
   ((SELECT id_orden FROM orden_servicio WHERE n_comprobante='N-2599'),
    (SELECT id_servicio FROM servicio WHERE nombre='HIDRATACION LOREAL'),
    1, 2, 180.00, 30.00, 54.00, 126.00),
   ((SELECT id_orden FROM orden_servicio WHERE n_comprobante='N-2599'),
    (SELECT id_servicio FROM servicio WHERE nombre='CORTE'),
    1, 2, 25.00, 40.00, 10.00, 15.00);

SELECT d.id_detalle, s.nombre, d.precio_cobrado, d.monto_comision
FROM detalle_orden d
JOIN servicio s ON d.id_servicio = s.id_servicio
WHERE d.id_orden = (SELECT id_orden FROM orden_servicio WHERE n_comprobante='N-2599');

-- UPDATE con WHERE: ajustar el precio de un servicio
SELECT id_servicio, nombre, precio_base, porcentaje_comision FROM servicio WHERE nombre = 'CORTE';
UPDATE servicio SET precio_base = 90.00 WHERE nombre = 'CORTE';
SELECT id_servicio, nombre, precio_base, porcentaje_comision FROM servicio WHERE nombre = 'CORTE';

-- UPDATE con WHERE: desactivar un profesional inactivo
SELECT id_profesional, nombre, activo FROM profesional WHERE nombre = 'DEVORA';
UPDATE profesional SET activo = FALSE WHERE nombre = 'DEVORA' AND activo = TRUE;
SELECT id_profesional, nombre, activo FROM profesional WHERE nombre = 'DEVORA';

-- DELETE con WHERE: borrar un detalle_orden erroneo
SELECT COUNT(*) AS detalles_antes FROM detalle_orden
WHERE id_orden = (SELECT id_orden FROM orden_servicio WHERE n_comprobante='N-2599');

DELETE FROM detalle_orden
WHERE id_orden = (SELECT id_orden FROM orden_servicio WHERE n_comprobante='N-2599')
  AND id_servicio = (SELECT id_servicio FROM servicio WHERE nombre='CORTE')
RETURNING id_detalle, precio_cobrado;

SELECT d.id_detalle, s.nombre, d.precio_cobrado
FROM detalle_orden d
JOIN servicio s ON d.id_servicio = s.id_servicio
WHERE d.id_orden = (SELECT id_orden FROM orden_servicio WHERE n_comprobante='N-2599');

UPDATE orden_servicio
SET total = (SELECT COALESCE(SUM(precio_cobrado),0) FROM detalle_orden
             WHERE id_orden = orden_servicio.id_orden)
WHERE n_comprobante = 'N-2599';
SELECT n_comprobante, total FROM orden_servicio WHERE n_comprobante = 'N-2599';

-- Casos limite
SELECT 'Cliente sin compras' AS caso, c.nombre, COUNT(o.id_orden) AS ordenes
FROM cliente c LEFT JOIN orden_servicio o ON c.id_cliente = o.id_cliente
GROUP BY c.id_cliente, c.nombre HAVING COUNT(o.id_orden) = 0;
SELECT 'Producto sin stock' AS caso, nombre, marca, stock_actual FROM producto WHERE stock_actual = 0;
SELECT 'Profesional inactivo' AS caso, nombre, cargo, activo FROM profesional WHERE activo = FALSE;

-- Fin del script 04_dml.sql
