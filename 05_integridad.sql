-- =====================================================================
-- PROYECTO FINAL - BASE DE DATOS 1 - Salon de Belleza MUSA
-- Script: 05_integridad.sql
-- Descripcion: Intentos de datos invalidos que la base RECHAZA.
--              Cada intento va comentado con el mensaje de error real
--              que devuelve PostgreSQL y la regla de negocio protegida.
--              Para ejecutarlo, descomentar cada bloque uno a uno.
-- =====================================================================

-- INTENTO 1: FK inexistente (profesional que no existe)
-- Regla protegida: RN-01 - toda orden debe tener un profesional valido
SELECT COUNT(*) AS total_profesionales FROM profesional;
INSERT INTO detalle_orden
   (id_orden, id_servicio, id_profesional, id_metodo,
    precio_cobrado, porcentaje_comision, monto_comision, monto_pelu)
VALUES (1, 1, 999, 1, 80.00, 40.00, 32.00, 48.00);
-- ERROR: insert or update on table "detalle_orden" violates foreign key constraint "fk_det_pro"
-- DETAIL: Key (id_profesional)=(999) is not present in table "profesional".

-- INTENTO 2: CHECK violado (monto negativo en caja)
-- Regla protegida: RN-05 - el monto de caja siempre debe ser positivo
INSERT INTO movimiento_caja (fecha, tipo, monto, id_metodo, concepto, detalle)
VALUES ('2023-11-15', 'INGRESO', -100.00, 1, 'VENTA_SERVICIO', 'monto negativo');
-- ERROR: new row for relation "movimiento_caja" violates check constraint "ck_caj_monto"
-- DETAIL: Failing row contains (..., -100.00, ...).

-- INTENTO 3: UNIQUE violado (n_comprobante duplicado)
-- Regla protegida: RN-05 - cada comprobante tiene un numero unico
INSERT INTO orden_servicio (n_comprobante, fecha, id_cliente, total)
VALUES ('N-2451','2023-11-15', 1, 100.00);
-- ERROR: duplicate key value violates unique constraint "uq_ord_comprobante"
-- DETAIL: Key (n_comprobante)=(N-2451) already exists.

-- INTENTO 4: CHECK de coherencia financiera (comision + pelu != precio)
-- Regla protegida: RN-06 - comision + peluqueria = precio cobrado
INSERT INTO detalle_orden
   (id_orden, id_servicio, id_profesional, id_metodo,
    precio_cobrado, porcentaje_comision, monto_comision, monto_pelu)
VALUES (1, 1, 1, 1, 100.00, 40.00, 30.00, 60.00);
-- ERROR: new row for relation "detalle_orden" violates check constraint "ck_det_totales"
-- DETAIL: Failing row contains (..., 100.00, 30.00, 60.00).

-- INTENTO 5: CHECK de stock no negativo
-- Regla protegida: RN-03 - el stock nunca puede ser negativo
UPDATE producto SET stock_actual = -5 WHERE nombre = 'ALGODON';
-- ERROR: new row for relation "producto" violates check constraint "ck_prod_stock"
-- DETAIL: Failing row contains (..., -5, ...).

-- Fin del script 05_integridad.sql
