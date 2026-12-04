-- =====================================================================
-- v0.6 (28/10/2023) - Agregar CHECK ck_det_totales (comision + pelu = precio)
-- Cambio: agregar CHECK de coherencia financiera tras detectar errores de calculo en Excel
-- Salon de Belleza MUSA - Hugo Cespedes - UCSP Bolivia
-- =====================================================================

DROP TABLE IF EXISTS comision_pago     CASCADE;
DROP TABLE IF EXISTS movimiento_caja  CASCADE;
DROP TABLE IF EXISTS detalle_orden   CASCADE;
DROP TABLE IF EXISTS orden_servicio  CASCADE;
DROP TABLE IF EXISTS cliente         CASCADE;
DROP TABLE IF EXISTS producto        CASCADE;
DROP TABLE IF EXISTS categoria_producto CASCADE;
DROP TABLE IF EXISTS servicio        CASCADE;
DROP TABLE IF EXISTS categoria_servicio CASCADE;
DROP TABLE IF EXISTS metodo_pago        CASCADE;
DROP TABLE IF EXISTS profesional     CASCADE;

CREATE TABLE profesional (
    id_profesional   SERIAL       PRIMARY KEY,
    nombre           VARCHAR(60)  NOT NULL,
    apellido         VARCHAR(60)  NOT NULL,
    telefono         VARCHAR(20),
    cargo            VARCHAR(40)  NOT NULL,
    fecha_ingreso    DATE         NOT NULL DEFAULT CURRENT_DATE,
    activo           BOOLEAN      NOT NULL DEFAULT TRUE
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
        REFERENCES categoria_servicio(id_categoria) ON DELETE RESTRICT,
    CONSTRAINT ck_serv_precio     CHECK (precio_base > 0),
    CONSTRAINT ck_serv_porcentaje CHECK (porcentaje_comision >= 0 AND porcentaje_comision <= 100)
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
        REFERENCES categoria_producto(id_categoria) ON DELETE RESTRICT,
    CONSTRAINT ck_prod_costo  CHECK (precio_costo > 0),
    CONSTRAINT ck_prod_venta  CHECK (precio_venta > 0),
    CONSTRAINT ck_prod_stock  CHECK (stock_actual >= 0),
    CONSTRAINT ck_prod_margen CHECK (precio_venta >= precio_costo),
    CONSTRAINT ck_prod_minimo CHECK (stock_minimo >= 0)
);

CREATE TABLE cliente (
    id_cliente       SERIAL       PRIMARY KEY,
    nombre           VARCHAR(60)  NOT NULL,
    apellido         VARCHAR(60),
    telefono         VARCHAR(20),
    fecha_registro   DATE         NOT NULL DEFAULT CURRENT_DATE,
    activo           BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE orden_servicio (
    id_orden         SERIAL        PRIMARY KEY,
    n_comprobante    VARCHAR(15)   NOT NULL UNIQUE,
    fecha            DATE          NOT NULL DEFAULT CURRENT_DATE,
    id_cliente       INTEGER,
    total            NUMERIC(10,2) NOT NULL DEFAULT 0,
    observacion      VARCHAR(200),
    anulado          BOOLEAN       NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_ord_cli FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente) ON DELETE SET NULL,
    CONSTRAINT ck_ord_total   CHECK (total >= 0),
    CONSTRAINT ck_ord_anulado CHECK (anulado IN (TRUE, FALSE))
);

CREATE TABLE metodo_pago (
    id_metodo        SERIAL       PRIMARY KEY,
    nombre           VARCHAR(20)  NOT NULL UNIQUE,
    descripcion      VARCHAR(100),
    CONSTRAINT ck_met_nombre CHECK (nombre IN ('EFECTIVO','QR','TARJETA','TRANSFERENCIA'))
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
        REFERENCES orden_servicio(id_orden) ON DELETE CASCADE,
    CONSTRAINT fk_det_ser FOREIGN KEY (id_servicio)
        REFERENCES servicio(id_servicio) ON DELETE RESTRICT,
    CONSTRAINT fk_det_pro FOREIGN KEY (id_profesional)
        REFERENCES profesional(id_profesional) ON DELETE RESTRICT,
    CONSTRAINT fk_det_met FOREIGN KEY (id_metodo)
        REFERENCES metodo_pago(id_metodo) ON DELETE RESTRICT,
    CONSTRAINT ck_det_precio     CHECK (precio_cobrado > 0),
    CONSTRAINT ck_det_porcentaje CHECK (porcentaje_comision >= 0 AND porcentaje_comision <= 100),
    CONSTRAINT ck_det_comision   CHECK (monto_comision >= 0),
    CONSTRAINT ck_det_pelu       CHECK (monto_pelu >= 0),
    CONSTRAINT ck_det_totales    CHECK (monto_comision + monto_pelu = precio_cobrado)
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
    CONSTRAINT fk_caj_met FOREIGN KEY (id_metodo)
        REFERENCES metodo_pago(id_metodo) ON DELETE RESTRICT,
    CONSTRAINT fk_caj_det FOREIGN KEY (id_detalle_orden)
        REFERENCES detalle_orden(id_detalle) ON DELETE SET NULL,
    CONSTRAINT ck_caj_tipo     CHECK (tipo IN ('INGRESO','EGRESO')),
    CONSTRAINT ck_caj_monto    CHECK (monto > 0),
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
        REFERENCES profesional(id_profesional) ON DELETE RESTRICT,
    CONSTRAINT ck_com_monto CHECK (monto > 0)
);

CREATE TABLE movimiento_producto (
    id_movimiento    SERIAL        PRIMARY KEY,
    id_producto      INTEGER       NOT NULL,
    tipo             VARCHAR(10)   NOT NULL,
    cantidad         INTEGER       NOT NULL,
    fecha            TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    motivo           VARCHAR(100),
    id_orden         INTEGER,
    CONSTRAINT fk_mov_prod FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto) ON DELETE RESTRICT,
    CONSTRAINT fk_mov_ord  FOREIGN KEY (id_orden)
        REFERENCES orden_servicio(id_orden) ON DELETE SET NULL,
    CONSTRAINT ck_mov_tipo     CHECK (tipo IN ('ENTRADA','SALIDA')),
    CONSTRAINT ck_mov_cantidad CHECK (cantidad > 0)
);

-- Fin v0.6
