# Práctica 5: Integridad Referencial, DML y Transacciones

## 1. Claves Foráneas y Acciones Referenciales (`ON DELETE`)
| Tabla Hija | Columna FK | Tabla Padre | Acción `ON DELETE` | Regla de Negocio que Protege |
| :--- | :--- | :--- | :---: | :--- |
| `grupos` | `id_docente_titular` | `docentes` | `RESTRICT` | Impide dar de baja a un docente mientras sea titular de un grupo activo. |
| `alumnos` | `id_grupo` | `grupos` | `RESTRICT` | Impide eliminar un grupo que aún tiene alumnos inscritos. |
| `alumno_tutores` | `id_alumno`, `id_tutor` | `alumnos`, `tutores` | `CASCADE` | Elimina automáticamente el vínculo exclusivo si se da de baja el alumno. |
| `horarios` | `id_grupo` | `grupos` | `CASCADE` | Depura la matriz horaria semanal cuando se elimina un grupo. |
| `pagos_colegiatura` | `id_alumno` | `alumnos` | `RESTRICT` | Protege el historial financiero y los recibos emitidos contra borrados accidentales. |
| `recado_respuestas` | `id_recado` | `recados` | `CASCADE` | Elimina las respuestas hijas si se cancela el comunicado original. |
| `usuarios` | `id_docente`, `id_alumno` | `docentes`, `alumnos` | `SET NULL` | Conserva la cuenta para trazabilidad histórica aunque se desvincule el perfil. |

## 2. Verificación de Integridad Referencial (0 Registros Huérfanos)
```sql
SELECT COUNT(*) AS alumnos_sin_grupo FROM alumnos a LEFT JOIN grupos g ON g.id_grupo = a.id_grupo WHERE g.id_grupo IS NULL;
SELECT COUNT(*) AS pagos_sin_alumno FROM pagos_colegiatura p LEFT JOIN alumnos a ON a.id_alumno = p.id_alumno WHERE a.id_alumno IS NULL;
```

## 3. Operaciones DML Avanzadas y Control Transaccional (`SAVEPOINT`)
```sql
-- Insercion/actualizacion idempotente de calificaciones
INSERT INTO calificaciones (id_alumno, id_materia, creditos, calificacion, ciclo_escolar)
SELECT a.id_alumno, 1, 8, 9.20, '2026-2027' FROM alumnos a WHERE a.id_grupo = 1
ON CONFLICT (id_alumno, id_materia, ciclo_escolar) DO UPDATE SET calificacion = EXCLUDED.calificacion;

-- Transaccion con punto de guardado y reversion parcial
BEGIN;
INSERT INTO periodos_colegiatura (nombre_periodo, monto_base, fecha_limite) VALUES ('Enero 2027', 2600.00, '2027-01-10');
SAVEPOINT sp_antes_pago_invalido;
-- Si falla una operacion intermedia se revierte solo hasta el savepoint
ROLLBACK TO SAVEPOINT sp_antes_pago_invalido;
COMMIT;
```

## 4. Integridad Referencial en el Almacén Asignado (`Proyecto_Fork` — Sismos)
* **Tabla de hechos:** `fact_impacto_sismos_imputed` (granularidad atómica: **un evento sísmico registrado en una entidad/zona geográfica, contexto económico e instante temporal específicos**).
* **Dimensiones:** `dim_sismos`, `dim_zonas`, `dim_economia`, `dim_tiempo` con llaves foráneas explícitas declaradas en `Proyecto_Fork/sql/00-datawarehouse_tables.sql` y `0` filas huérfanas comprobadas mediante `LEFT JOIN`.
