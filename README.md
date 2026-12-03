# Proyecto Final - Base de Datos 1

## Salon de Belleza MUSA

Sistema de gestión para el Salón de Belleza MUSA (Cochabamba, Bolivia), modelado e implementado en PostgreSQL. Cubre servicios prestados, productos e inventario, caja chica y comisiones a profesionales.

**Autor:** Hugo Céspedes  
**Carrera:** Ingeniería en Software - Universidad Católica San Pablo  
**Asignatura:** Base de Datos 1  
**Gestión:** 2023

---

## Estructura del repositorio

```
musa-db-proyecto-final/
├── 01_ddl.sql                    # Esquema: 17 tablas con PK, FK, CHECK, UNIQUE
├── 02_datos.sql                  # Datos de prueba realistas del salón
├── 03_consultas.sql              # 12 consultas (básicas, JOIN, HAVING, subconsultas)
├── 04_dml.sql                    # INSERT/UPDATE/DELETE con verificación
├── 05_integridad.sql             # 5 intentos de datos inválidos rechazados
├── 06_operaciones_vistas.sql     # 3 operaciones del negocio + 3 vistas
├── modelo_er.png                 # Diagrama entidad-relación
├── Proyecto_Final_Musa.docx      # Documento del proyecto (todas las secciones)
├── Proyecto_Final_Musa.pdf       # Versión PDF del documento
└── README.md                     # Este archivo
```

## Modelo de datos

17 tablas en PostgreSQL:

- **Catálogos maestros (8):** `profesional`, `categoria_servicio`, `servicio`, `categoria_producto`, `producto`, `metodo_pago`, `cliente`, `proveedor`
- **Tablas transaccionales (8):** `orden_servicio`, `detalle_orden` (N:M con atributos propios), `movimiento_caja`, `comision_pago`, `gasto_fijo`, `inversion_inicial`, `pedido`, `detalle_pedido` (N:M)
- **Tabla de historial (1):** `movimiento_producto` (caso especial: trazabilidad de stock)

### Reglas de negocio implementadas

| ID  | Regla | Restricción |
|-----|-------|-------------|
| RN-01 | Toda orden debe tener un profesional válido | `fk_det_pro` RESTRICT + NOT NULL |
| RN-02 | Porcentaje de comisión entre 0 y 100 | `ck_serv_porcentaje` |
| RN-03 | Precio venta >= costo; stock >= 0 | `ck_prod_margen`, `ck_prod_stock` |
| RN-04 | Solo métodos válidos | `ck_met_nombre` CHECK |
| RN-05 | Comprobante único; monto caja > 0 | `uq_ord_comprobante`, `ck_caj_monto` |
| RN-06 | comisión + pelu = precio cobrado | `ck_det_totales` CHECK |
| RN-07 | Comisiones se pagan semanalmente | Tabla `comision_pago` separada |
| RN-08 | Cliente opcional en la orden | `id_cliente` NULL allowed |

## Instalación y ejecución

### Requisitos
- PostgreSQL 13 o superior
- pgAdmin 4 (opcional)

### Pasos

```bash
createdb musa
psql -d musa -f 01_ddl.sql
psql -d musa -f 02_datos.sql
psql -d musa -f 03_consultas.sql
psql -d musa -f 04_dml.sql
psql -d musa -f 05_integridad.sql
psql -d musa -f 06_operaciones_vistas.sql
```

### Desde pgAdmin 4

1. Crear la base de datos `musa` (Databases → Create → Database)
2. Abrir el Query Tool sobre la base `musa`
3. Cargar los scripts en orden: `01_ddl.sql` → `02_datos.sql` → ...

## Consultas destacadas

El archivo `03_consultas.sql` contiene 12 consultas:

- **C-01 a C-03 (Básicas):** últimos servicios, stock bajo, servicios sobre el promedio
- **C-04 a C-07 (JOIN):** recaudación por método, detalle de orden, profesionales sin actividad (LEFT JOIN ... IS NULL), comisiones pagadas
- **C-08 a C-10 (Agregación):** ventas por mes, top 5 servicios, profesionales con >3000 Bs (HAVING)
- **C-11 a C-12 (Subconsultas):** servicios sobre el promedio de su categoría, clasificación de días con CASE

## Vistas creadas

- `v_resumen_caja_diario` - ingresos/egresos por día (rol: dueño)
- `v_profesional_productividad` - ranking de profesionales (rol: supervisora)
- `v_stock_bajo` - productos bajo el mínimo (rol: encargada de inventario)

## Documentación

El archivo `Proyecto_Final_Musa.docx` contiene la documentación completa siguiendo la plantilla de la asignatura:

- Sección 0: Datos generales + checklist de mínimos
- Sección A: Relevamiento (actas, reglas de negocio, alcance)
- Sección B: Diseño (modelo ER, esquema 3FN, DDL, trazabilidad)
- Sección C: Consultas (cobertura, relevancia, calidad)
- Sección D: Interacción (datos, integridad, operaciones, vistas)
- Sección E: Defensa (bitácora de iteraciones)

## Licencia

Proyecto académico para la asignatura Base de Datos 1 - UCSP Bolivia.
