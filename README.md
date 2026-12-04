# Proyecto Final - Base de Datos 1

## Salon de Belleza MUSA

Sistema de gestion para el Salon de Belleza MUSA (Cochabamba, Bolivia), modelado e implementado en PostgreSQL. Cubre servicios prestados, productos e inventario, caja chica y comisiones a profesionales.

**Autor:** Hugo Cespedes  
**Carrera:** Ingenieria en Software - Universidad Catolica San Pablo  
**Asignatura:** Base de Datos 1  
**Gestion:** 2023

---

## Estructura del repositorio

```
musa-db-proyecto-final/
├── 01_ddl.sql                    # Esquema: 17 tablas con PK, FK, CHECK, UNIQUE
├── 02_datos.sql                  # Datos de prueba realistas del salon
├── 03_consultas.sql              # 12 consultas (basicas, JOIN, HAVING, subconsultas)
├── 04_dml.sql                    # INSERT/UPDATE/DELETE con verificacion
├── 05_integridad.sql             # 5 intentos de datos invalidos rechazados
├── 06_operaciones_vistas.sql     # 3 operaciones del negocio + 3 vistas
├── modelo_er.png                 # Diagrama entidad-relacion
├── modelo_er.drawio              # Diagrama ER editable en draw.io
├── Proyecto_Final_Musa.docx      # Documento del proyecto (todas las secciones)
├── Proyecto_Final_Musa.pdf       # Version PDF del documento
└── README.md                     # Este archivo
```

## Modelo de datos

17 tablas en PostgreSQL:

- **Catalogos maestros (8):** profesional, categoria_servicio, servicio, categoria_producto, producto, metodo_pago, cliente, proveedor
- **Tablas transaccionales (8):** orden_servicio, detalle_orden (N:M con atributos propios), movimiento_caja, comision_pago, gasto_fijo, inversion_inicial, pedido, detalle_pedido (N:M)
- **Tabla de historial (1):** movimiento_producto (caso especial: trazabilidad de stock)

### Reglas de negocio implementadas

| ID  | Regla | Restriccion |
|-----|-------|-------------|
| RN-01 | Toda orden debe tener un profesional valido | fk_det_pro RESTRICT + NOT NULL |
| RN-02 | Porcentaje de comision entre 0 y 100 | ck_serv_porcentaje |
| RN-03 | Precio venta >= costo; stock >= 0 | ck_prod_margen, ck_prod_stock |
| RN-04 | Solo metodos validos | ck_met_nombre CHECK |
| RN-05 | Comprobante unico; monto caja > 0 | uq_ord_comprobante, ck_caj_monto |
| RN-06 | comision + pelu = precio cobrado | ck_det_totales CHECK |
| RN-07 | Comisiones se pagan semanalmente | Tabla comision_pago separada |
| RN-08 | Cliente opcional en la orden | id_cliente NULL allowed |

## Instalacion y ejecucion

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

1. Crear la base de datos musa (Databases -> Create -> Database)
2. Abrir el Query Tool sobre la base musa
3. Cargar los scripts en orden: 01_ddl.sql -> 02_datos.sql -> ...

## Consultas destacadas

El archivo 03_consultas.sql contiene 12 consultas:

- **C-01 a C-03 (Basicas):** ultimos servicios, stock bajo, servicios sobre el promedio
- **C-04 a C-07 (JOIN):** recaudacion por metodo, detalle de orden, profesionales sin actividad (LEFT JOIN ... IS NULL), comisiones pagadas
- **C-08 a C-10 (Agregacion):** ventas por mes, top 5 servicios, profesionales con >3000 Bs (HAVING)
- **C-11 a C-12 (Subconsultas):** servicios sobre el promedio de su categoria, clasificacion de dias con CASE

## Vistas creadas

- v_resumen_caja_diario - ingresos/egresos por dia (rol: dueno)
- v_profesional_productividad - ranking de profesionales (rol: supervisora)
- v_stock_bajo - productos bajo el minimo (rol: encargada de inventario)

## Documentacion

El archivo Proyecto_Final_Musa.docx contiene la documentacion completa siguiendo la plantilla de la asignatura:

- Seccion 0: Datos generales + checklist de minimos
- Seccion A: Relevamiento (actas, reglas de negocio, alcance)
- Seccion B: Diseno (modelo ER, esquema 3FN, DDL, trazabilidad)
- Seccion C: Consultas (cobertura, relevancia, calidad)
- Seccion D: Interaccion (datos, integridad, operaciones, vistas)
- Seccion E: Defensa (bitacora de iteraciones)

## Licencia

Proyecto academico para la asignatura Base de Datos 1 - UCSP Bolivia.
