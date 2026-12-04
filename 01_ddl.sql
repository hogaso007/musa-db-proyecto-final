-- =====================================================================
-- PROYECTO FINAL - BASE DE DATOS 1
-- Negocio: Salon de Belleza MUSA
-- Autor: Hugo Cespedes - Ingenieria en Software - UCSP Bolivia
-- Script: 01_ddl.sql (v1.0 final)
-- Descripcion: Esquema completo de la base de datos "musa" en PostgreSQL
--              con claves primarias, foraneas (ON DELETE definido),
--              restricciones CHECK, NOT NULL y UNIQUE.
-- Ejecucion:
--   1) createdb musa
--   2) psql -d musa -f 01_ddl.sql
-- =====================================================================

-- Limpieza previa (orden inverso por dependencias FK)
DROP TABLE IF EXISTS detalle_pedido        CASCADE;
DROP TABLE IF EXISTS pedido                CASCADE;
DROP TABLE IF EXISTS proveedor             CASCADE;
DROP TABLE IF EXISTS detalle_orden         CASCADE;
DROP TABLE IF EXISTS orden_servicio        CASCADE;
DROP TABLE IF EXISTS cliente               CASCADE;
DROP TABLE IF EXISTS movimiento_caja       CASCADE;
DROP TABLE IF EXISTS comision_pago         CASCADE;
DROP TABLE IF EXISTS movimiento_producto   CASCADE;
DROP TABLE IF EXISTS producto              CASCADE;
DROP TABLE IF EXISTS categoria_producto    CASCADE;
DROP TABLE IF EXISTS servicio              CASCADE;
DROP TABLE IF EXISTS categoria_servicio    CASCADE;
DROP TABLE IF EXISTS profesional           CASCADE;
DROP TABLE IF EXISTS metodo_pago           CASCADE;
DROP TABLE IF EXISTS inversion_inicial     CASCADE;
DROP TABLE IF EXISTS gasto_fijo            CASCADE;

-- =====================================================================
-- TABLAS MAESTRAS (catalogos)
-- =====================================================================

CREATE TABLE profesional (
    id_profesional   SERIAL       PRIMARY KEY,
    nombre           VARCHAR(60)  NOT NULL,
    apellido         VARCHAR(60)  NOT NULL,
    telefono         VARCHAR(20),
    cargo            VARCHAR(40)  NOT NULL,
    fecha_ingreso    DATE         NOT NULL DEFAULT CURRENT_DATE,
    activo           BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_prof_cargo  CHECK (cargo IN ('ESTILISTA','MANICURISTA','MAQUILLADORA','DEPILADORA','CABELLERA','RECEPCIONISTA','SUPERVISORA')),
    CONSTRAINT ck_prof_activo CHECK (activo IN (TRUE, FALSE))
);

CREATE TABLE categoria_servicio (
    id_categoria     SERIAL       PRIMARY KEY,
    nombre           VARCHAR(40)  NOT NULL UNIQUE,
    descripcion      VARCHAR(200)
);

CREATE TABLE servicio (
    id_servicio          SERIAL        PRIMARY KEY,
    id_categoria         INTEGER       NOT NULL,
    nombre               VARCHAR(60)   NOT NULL,
    precio_base          NUMERIC(10,2) NOT NULL,
    porcentaje_comision  NUMERIC(5,2)  NOT NULL,
    descripcion          VARCHAR(200),
    activo               BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_serv_cat FOREIGN KEY (id_categoria)
        REFERENCES categoria_servicio(id_categoria)
        ON DELETE RESTRICT,
    CONSTRAINT ck_serv_precio      CHECK (precio_base > 0),
    CONSTRAINT ck_serv_porcentaje  CHECK (porcentaje_comision >= 0 AND porcentaje_comision <= 100),
    CONSTRAINT ck_serv_activo      CHECK (activo IN (TRUE, FALSE)),
    CONSTRAINT uq_serv_nombre      UNIQUE (nombre)
);

CREATE TABLE categoria_producto (
    id_categoria     SERIAL       PRIMARY KEY,
    nombre           VARCHAR(40)  NOT NULL UNIQUE,
    descripcion      VARCHAR(200)
);

CREATE TABLE producto (
    id_producto      SERIAL        PRIMARY KEY,
    id_categoria     INTEGER       NOT NULL,
    nombre           VARCHAR(80)   NOT NULL,
    marca            VARCHAR(50),
    precio_costo     NUMERIC(10,2) NOT NULL,
    precio_venta     NUMERIC(10,2) NOT NULL,
    stock_actual     INTEGER       NOT NULL DEFAULT 0,
    stock_minimo     INTEGER       NOT NULL DEFAULT 5,
    activo           BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_prod_cat FOREIGN KEY (id_categoria)
        REFERENCES categoria_producto(id_categoria)
        ON DELETE RESTRICT,
    CONSTRAINT ck_prod_costo      CHECK (precio_costo > 0),
    CONSTRAINT ck_prod_venta      CHECK (precio_venta > 0),
    CONSTRAINT ck_prod_margen     CHECK (precio_venta >= precio_costo),
    CONSTRAINT ck_prod_stock      CHECK (stock_actual >= 0),
    CONSTRAINT ck_prod_minimo     CHECK (stock_minimo >= 0),
    CONSTRAINT ck_prod_activo     CHECK (activo IN (TRUE, FALSE)),
    CONSTRAINT uq_prod_nombre     UNIQUE (nombre, marca)
);

CREATE TABLE proveedor (
    id_proveedor     SERIAL       PRIMARY KEY,
    nombre           VARCHAR(80)  NOT NULL,
    contacto         VARCHAR(60),
    telefono         VARCHAR(20),
    direccion        VARCHAR(120),
    activo           BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_prov_activo CHECK (activo IN (TRUE, FALSE))
);

CREATE TABLE metodo_pago (
    id_metodo        SERIAL       PRIMARY KEY,
    nombre           VARCHAR(20)  NOT NULL UNIQUE,
    descripcion      VARCHAR(100),
    CONSTRAINT ck_met_nombre CHECK (nombre IN ('EFECTIVO','QR','TARJETA','TRANSFERENCIA'))
);

CREATE TABLE cliente (
    id_cliente       SERIAL       PRIMARY KEY,
    nombre           VARCHAR(60)  NOT NULL,
    apellido         VARCHAR(60),
    telefono         VARCHAR(20),
    fecha_registro   DATE         NOT NULL DEFAULT CURRENT_DATE,
    activo           BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_cli_activo CHECK (activo IN (TRUE, FALSE))
);

-- =====================================================================
-- TABLAS TRANSACCIONALES
-- =====================================================================

CREATE TABLE orden_servicio (
    id_orden         SERIAL        PRIMARY KEY,
    n_comprobante    VARCHAR(15)   NOT NULL UNIQUE,
    fecha            DATE          NOT NULL DEFAULT CURRENT_DATE,
    id_cliente       INTEGER,
    total            NUMERIC(10,2) NOT NULL DEFAULT 0,
    observacion      VARCHAR(200),
    anulado          BOOLEAN       NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_ord_cli FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
        ON DELETE SET NULL,
    CONSTRAINT ck_ord_total   CHECK (total >= 0),
    CONSTRAINT ck_ord_anulado CHECK (anulado IN (TRUE, FALSE))
);

CREATE TABLE detalle_orden (
    id_detalle            SERIAL        PRIMARY KEY,
    id_orden              INTEGER       NOT NULL,
    id_servicio           INTEGER       NOT NULL,
    id_profesional        INTEGER       NOT NULL,
    id_metodo             INTEGER       NOT NULL,
    precio_cobrado        NUMERIC(10,2) NOT NULL,
    porcentaje_comision   NUMERIC(5,2)  NOT NULL,
    monto_comision        NUMERIC(10,2) NOT NULL,
    monto_pelu            NUMERIC(10,2) NOT NULL,
    CONSTRAINT fk_det_ord FOREIGN KEY (id_orden)
        REFERENCES orden_servicio(id_orden)
        ON DELETE CASCADE,
    CONSTRAINT fk_det_ser FOREIGN KEY (id_servicio)
        REFERENCES servicio(id_servicio)
        ON DELETE RESTRICT,
    CONSTRAINT fk_det_pro FOREIGN KEY (id_profesional)
        REFERENCES profesional(id_profesional)
        ON DELETE RESTRICT,
    CONSTRAINT fk_det_met FOREIGN KEY (id_metodo)
        REFERENCES metodo_pago(id_metodo)
        ON DELETE RESTRICT,
    CONSTRAINT ck_det_precio      CHECK (precio_cobrado > 0),
    CONSTRAINT ck_det_porcentaje  CHECK (porcentaje_comision >= 0 AND porcentaje_comision <= 100),
    CONSTRAINT ck_det_comision    CHECK (monto_comision >= 0),
    CONSTRAINT ck_det_pelu        CHECK (monto_pelu >= 0),
    CONSTRAINT ck_det_totales     CHECK (monto_comision + monto_pelu = precio_cobrado)
);

CREATE TABLE movimiento_producto (
    id_movimiento    SERIAL        PRIMARY KEY,
    id_producto      INTEGER       NOT NULL,
    tipo             VARCHAR(10)   NOT NULL,
    cantidad         INTEGER       NOT NULL,
    fecha            TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    motivo           VARCHAR(100),
    id_orden         INTEGER,
    id_pedido        INTEGER,
    CONSTRAINT fk_mov_prod FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto)
        ON DELETE RESTRICT,
    CONSTRAINT fk_mov_ord  FOREIGN KEY (id_orden)
        REFERENCES orden_servicio(id_orden)
        ON DELETE SET NULL,
    CONSTRAINT ck_mov_tipo      CHECK (tipo IN ('ENTRADA','SALIDA')),
    CONSTRAINT ck_mov_cantidad  CHECK (cantidad > 0)
);

CREATE TABLE movimiento_caja (
    id_movimiento    SERIAL        PRIMARY KEY,
    fecha            TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo             VARCHAR(10)   NOT NULL,
    monto            NUMERIC(10,2) NOT NULL,
    id_metodo        INTEGER       NOT NULL,
    concepto         VARCHAR(40)   NOT NULL,
    detalle          VARCHAR(200),
    id_detalle_orden INTEGER,
    id_pedido        INTEGER,
    CONSTRAINT fk_caj_met FOREIGN KEY (id_metodo)
        REFERENCES metodo_pago(id_metodo)
        ON DELETE RESTRICT,
    CONSTRAINT fk_caj_det FOREIGN KEY (id_detalle_orden)
        REFERENCES detalle_orden(id_detalle)
        ON DELETE SET NULL,
    CONSTRAINT ck_caj_tipo   CHECK (tipo IN ('INGRESO','EGRESO')),
    CONSTRAINT ck_caj_monto  CHECK (monto > 0),
    CONSTRAINT ck_caj_concepto CHECK (concepto IN ('VENTA_SERVICIO','VENTA_PRODUCTO','COMPRA_PRODUCTO','GASTO_FIJO','GASTO_VARIABLE','COMISION','SALARIO','ALQUILER','SERVICIOS_BASICOS','ALMUERZO','PASAJE','PROPINA','OTRO'))
);

CREATE TABLE comision_pago (
    id_comision      SERIAL        PRIMARY KEY,
    id_profesional   INTEGER       NOT NULL,
    fecha_pago       DATE          NOT NULL DEFAULT CURRENT_DATE,
    semana           VARCHAR(20)   NOT NULL,
    monto            NUMERIC(10,2) NOT NULL,
    observacion      VARCHAR(200),
    CONSTRAINT fk_com_pro FOREIGN KEY (id_profesional)
        REFERENCES profesional(id_profesional)
        ON DELETE RESTRICT,
    CONSTRAINT ck_com_monto CHECK (monto > 0)
);

CREATE TABLE gasto_fijo (
    id_gasto         SERIAL        PRIMARY KEY,
    concepto         VARCHAR(40)   NOT NULL,
    monto            NUMERIC(10,2) NOT NULL,
    mes              INTEGER       NOT NULL,
    anio             INTEGER       NOT NULL,
    fecha_pago       DATE          NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT ck_gas_monto CHECK (monto > 0),
    CONSTRAINT ck_gas_mes   CHECK (mes BETWEEN 1 AND 12),
    CONSTRAINT ck_gas_anio  CHECK (anio >= 2020)
);

CREATE TABLE inversion_inicial (
    id_inversion     SERIAL        PRIMARY KEY,
    fecha            DATE          NOT NULL,
    concepto         VARCHAR(100)  NOT NULL,
    monto            NUMERIC(10,2) NOT NULL,
    socia            VARCHAR(10)   NOT NULL,
    CONSTRAINT ck_inv_monto CHECK (monto > 0),
    CONSTRAINT ck_inv_socia CHECK (socia IN ('ROSA','ELVA','COMUN'))
);

CREATE TABLE pedido (
    id_pedido        SERIAL        PRIMARY KEY,
    fecha            DATE          NOT NULL DEFAULT CURRENT_DATE,
    id_proveedor     INTEGER       NOT NULL,
    total            NUMERIC(10,2) NOT NULL DEFAULT 0,
    estado           VARCHAR(15)   NOT NULL DEFAULT 'PENDIENTE',
    CONSTRAINT fk_ped_prov FOREIGN KEY (id_proveedor)
        REFERENCES proveedor(id_proveedor)
        ON DELETE RESTRICT,
    CONSTRAINT ck_ped_total  CHECK (total >= 0),
    CONSTRAINT ck_ped_estado CHECK (estado IN ('PENDIENTE','RECIBIDO','ANULADO'))
);

CREATE TABLE detalle_pedido (
    id_detalle       SERIAL        PRIMARY KEY,
    id_pedido        INTEGER       NOT NULL,
    id_producto      INTEGER       NOT NULL,
    cantidad         INTEGER       NOT NULL,
    precio_unitario  NUMERIC(10,2) NOT NULL,
    CONSTRAINT fk_dpe_ped FOREIGN KEY (id_pedido)
        REFERENCES pedido(id_pedido)
        ON DELETE CASCADE,
    CONSTRAINT fk_dpe_pro FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto)
        ON DELETE RESTRICT,
    CONSTRAINT ck_dpe_cantidad CHECK (cantidad > 0),
    CONSTRAINT ck_dpe_pu        CHECK (precio_unitario > 0)
);

-- Indices
CREATE INDEX idx_det_orden_fecha       ON orden_servicio(fecha);
CREATE INDEX idx_det_orden_profesional ON detalle_orden(id_profesional);
CREATE INDEX idx_det_orden_servicio    ON detalle_orden(id_servicio);
CREATE INDEX idx_mov_caja_fecha        ON movimiento_caja(fecha);
CREATE INDEX idx_mov_prod_fecha        ON movimiento_producto(fecha);
CREATE INDEX idx_pedido_proveedor      ON pedido(id_proveedor);

COMMENT ON TABLE  profesional        IS 'Personas que ejecutan los servicios del salon';
COMMENT ON TABLE  servicio           IS 'Catalogo de servicios con precio base y % de comision';
COMMENT ON TABLE  producto           IS 'Inventario de productos con costo, venta y stock';
COMMENT ON TABLE  orden_servicio     IS 'Comprobante que agrupa servicios prestados en una fecha';
COMMENT ON TABLE  detalle_orden      IS 'Relacion N:M orden<->servicio con precio, comision y metodo de pago';
COMMENT ON TABLE  movimiento_caja    IS 'Caja chica: ingresos y egresos del salon';
COMMENT ON TABLE  movimiento_producto IS 'Historial de entradas/salidas de stock (trazabilidad)';
COMMENT ON TABLE  comision_pago      IS 'Pagos semanales de comisiones a profesionales';
COMMENT ON TABLE  pedido             IS 'Orden de compra a proveedor';
COMMENT ON TABLE  detalle_pedido     IS 'Relacion N:M pedido<->producto';

-- Fin del script 01_ddl.sql (v1.0 final)
