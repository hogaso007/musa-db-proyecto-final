-- =====================================================================
-- PROYECTO FINAL - BASE DE DATOS 1 - Salon de Belleza MUSA
-- Script: 03_consultas.sql
-- Descripcion: 12 consultas SQL que responden preguntas reales del dueno.
--              Tipos: 3 basicas, 4 con JOIN (incluye LEFT JOIN ... IS NULL),
--                     3 con agregacion (GROUP BY y HAVING),
--                     2 con subconsultas (una con CASE/fecha).
-- =====================================================================

-- C-01: Ultimos 10 servicios prestados
SELECT d.id_detalle AS nro, o.fecha, s.nombre AS servicio,
       p.nombre || ' ' || p.apellido AS profesional,
       d.precio_cobrado, d.porcentaje_comision AS porc_comision
FROM detalle_orden d
JOIN orden_servicio o ON d.id_orden = o.id_orden
JOIN servicio s ON d.id_servicio = s.id_servicio
JOIN profesional p ON d.id_profesional = p.id_profesional
ORDER BY o.fecha DESC, d.id_detalle DESC LIMIT 10;

-- C-02: Productos con stock por debajo del minimo
SELECT nombre, marca, stock_actual, stock_minimo,
       ROUND((stock_actual::numeric / NULLIF(stock_minimo,0) * 100), 2) AS pct_stock
FROM producto WHERE stock_actual < stock_minimo
ORDER BY pct_stock ASC NULLS LAST;

-- C-03: Servicios con precio mayor al promedio
SELECT nombre, precio_base, porcentaje_comision,
       ROUND(precio_base - (SELECT AVG(precio_base) FROM servicio), 2) AS dif_vs_promedio
FROM servicio WHERE precio_base > (SELECT AVG(precio_base) FROM servicio)
ORDER BY precio_base DESC;

-- C-04: Total recaudado por metodo de pago en julio
SELECT m.nombre AS metodo_pago, COUNT(d.id_detalle) AS cantidad_servicios,
       SUM(d.precio_cobrado) AS total_bs
FROM detalle_orden d
JOIN metodo_pago m ON d.id_metodo = m.id_metodo
JOIN orden_servicio o ON d.id_orden = o.id_orden
WHERE o.fecha >= '2023-07-01' AND o.fecha <= '2023-07-31'
GROUP BY m.nombre ORDER BY total_bs DESC;

-- C-05: Detalle completo de una orden
SELECT d.id_detalle, s.nombre AS servicio, cat.nombre AS categoria,
       pr.nombre || ' ' || pr.apellido AS profesional,
       d.precio_cobrado, d.monto_comision, d.monto_pelu, m.nombre AS metodo_pago
FROM detalle_orden d
JOIN servicio s ON d.id_servicio = s.id_servicio
JOIN categoria_servicio cat ON s.id_categoria = cat.id_categoria
JOIN profesional pr ON d.id_profesional = pr.id_profesional
JOIN metodo_pago m ON d.id_metodo = m.id_metodo
JOIN orden_servicio o ON d.id_orden = o.id_orden
WHERE o.n_comprobante = 'N-2464' ORDER BY d.id_detalle;

-- C-06: LEFT JOIN ... IS NULL - Profesionales que NO registraron servicios en julio
SELECT p.id_profesional, p.nombre || ' ' || p.apellido AS profesional, p.cargo, p.activo
FROM profesional p
LEFT JOIN detalle_orden d ON p.id_profesional = d.id_profesional
     AND EXISTS (SELECT 1 FROM orden_servicio o
                 WHERE o.id_orden = d.id_orden
                   AND o.fecha BETWEEN '2023-07-01' AND '2023-07-31')
WHERE d.id_detalle IS NULL ORDER BY p.nombre;

-- C-07: Comisiones pagadas a cada profesional
SELECT p.nombre || ' ' || p.apellido AS profesional,
       COUNT(c.id_comision) AS pagos_realizados,
       SUM(c.monto) AS total_pagado_bs, MAX(c.fecha_pago) AS ultimo_pago
FROM profesional p
JOIN comision_pago c ON p.id_profesional = c.id_profesional
GROUP BY p.id_profesional, p.nombre, p.apellido ORDER BY total_pagado_bs DESC;

-- C-08: Ingresos por mes y ano
SELECT EXTRACT(YEAR FROM o.fecha) AS anio, EXTRACT(MONTH FROM o.fecha) AS mes,
       COUNT(DISTINCT o.id_orden) AS ordenes, COUNT(d.id_detalle) AS servicios,
       SUM(d.precio_cobrado) AS ingreso_bs
FROM orden_servicio o
JOIN detalle_orden d ON o.id_orden = d.id_orden
WHERE o.anulado = FALSE
GROUP BY EXTRACT(YEAR FROM o.fecha), EXTRACT(MONTH FROM o.fecha)
ORDER BY anio, mes;

-- C-09: Top 5 servicios mas vendidos
SELECT s.nombre, cat.nombre AS categoria, COUNT(*) AS veces_solicitado,
       SUM(d.precio_cobrado) AS ingreso_total_bs
FROM detalle_orden d
JOIN servicio s ON d.id_servicio = s.id_servicio
JOIN categoria_servicio cat ON s.id_categoria = cat.id_categoria
GROUP BY s.id_servicio, s.nombre, cat.nombre
ORDER BY veces_solicitado DESC LIMIT 5;

-- C-10: Profesionales que generaron mas de 3000 Bs en comisiones (HAVING)
SELECT p.nombre || ' ' || p.apellido AS profesional,
       COUNT(d.id_detalle) AS servicios_realizados,
       SUM(d.monto_comision) AS comision_generada_bs,
       SUM(d.monto_pelu) AS ingreso_peluqueria_bs
FROM detalle_orden d
JOIN profesional p ON d.id_profesional = p.id_profesional
GROUP BY p.id_profesional, p.nombre, p.apellido
HAVING SUM(d.monto_comision) > 3000
ORDER BY comision_generada_bs DESC;

-- C-11: Servicios cuyo precio es mayor al promedio de su categoria
SELECT s.nombre, cat.nombre AS categoria, s.precio_base,
       ROUND(prom.promedio, 2) AS promedio_categoria
FROM servicio s
JOIN categoria_servicio cat ON s.id_categoria = cat.id_categoria
JOIN (SELECT id_categoria, AVG(precio_base) AS promedio
      FROM servicio GROUP BY id_categoria) prom
     ON s.id_categoria = prom.id_categoria
WHERE s.precio_base > prom.promedio
ORDER BY cat.nombre, s.precio_base DESC;

-- C-12: Clasificacion de dias por volumen de ventas (CASE + fecha)
SELECT o.fecha, COUNT(d.id_detalle) AS cantidad_servicios,
       SUM(d.precio_cobrado) AS total_dia_bs,
       CASE WHEN SUM(d.precio_cobrado) >= 1000 THEN 'ALTO'
            WHEN SUM(d.precio_cobrado) >=  300 THEN 'MEDIO'
            ELSE 'BAJO' END AS clasificacion_dia,
       TO_CHAR(o.fecha, 'Day') AS dia_semana
FROM orden_servicio o
JOIN detalle_orden d ON o.id_orden = d.id_orden
WHERE o.anulado = FALSE
GROUP BY o.fecha ORDER BY total_dia_bs DESC;

-- Verificacion cruzada C-08 (movimiento_caja)
SELECT EXTRACT(YEAR FROM fecha) AS anio, EXTRACT(MONTH FROM fecha) AS mes,
       SUM(CASE WHEN tipo='INGRESO' THEN monto ELSE 0 END) AS ingresos_bs,
       SUM(CASE WHEN tipo='EGRESO' THEN monto ELSE 0 END) AS egresos_bs,
       SUM(CASE WHEN tipo='INGRESO' THEN monto ELSE -monto END) AS saldo_bs
FROM movimiento_caja
GROUP BY EXTRACT(YEAR FROM fecha), EXTRACT(MONTH FROM fecha)
ORDER BY anio, mes;

-- Fin del script 03_consultas.sql
