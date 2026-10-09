# Práctica 4: Dominios, Carga de Datos y Permisos por Rol

## 1. Dominios, Tipos de Dato y Restricciones por Columna
| Tabla | Columna | Tipo de Dato | Restricción / Regla de Negocio | Justificación |
| :--- | :--- | :--- | :--- | :--- |
| `alumnos` | `curp` | `CHAR(18)` | `NOT NULL UNIQUE` | Identificador oficial mexicano de longitud exacta de 18 caracteres. |
| `alumnos` | `total_pagado_acumulado` | `NUMERIC(12,2)` | `NOT NULL DEFAULT 0.00` | Evita errores de redondeo binario de `FLOAT` en saldos acumulados. |
| `grupos` | `grado` / `letra` | `SMALLINT` / `CHAR(1)` | `grado BETWEEN 1 AND 6`, `letra ~ '^[A-F]$'` | Limita la oferta académica a los 6 grados de educación primaria. |
| `salones` | `capacidad` / `planta` | `INTEGER` / `VARCHAR(20)` | `capacidad 1..60`, `planta IN ('Planta Baja','Planta Alta')` | Controla el aforo físico y la ubicación en el mapa SVG del plantel. |
| `horarios` | `hora_inicio`, `hora_fin` | `TIME` | `hora_fin > hora_inicio`, `UNIQUE(id_salon,dia_semana,hora_inicio)` | Impide bloques horarios invertidos o traslapes de salón y grupo. |
| `calificaciones` | `calificacion` | `NUMERIC(4,2)` | `calificacion >= 0 AND calificacion <= 10` | Escala oficial de evaluación numérica con dos decimales. |
| `pagos_colegiatura` | `monto_pagado` | `NUMERIC(10,2)` | `monto_pagado > 0`, `UNIQUE(id_alumno,id_periodo)` | Impide pagos en cero o negativos y duplicidad de mensualidad. |
| `recados` | `id_grupo`, `id_alumno` | `INTEGER` | `CHECK (id_grupo IS NOT NULL OR id_alumno IS NOT NULL)` | Garantiza que todo recado tenga al menos un destinatario válido. |
| `usuarios` | `rol` | `VARCHAR(20)` | `CHECK (rol IN (7 roles institucionales))` | Restringe el acceso exclusivamente a los perfiles operativos del plantel. |

## 2. Fuente de Datos y Carga Idempotente
* **Proyecto_Primaria:** 36 alumnos distribuidos en 18 grupos (`1°A` a `6°C`), 65 tutores exclusivos, 22 docentes, 26 espacios físicos y 450 bloques de horario cargados mediante scripts idempotentes (`ON CONFLICT DO NOTHING` / `DO UPDATE`) en `practica9-12/migraciones/05_expansion_abc_tutores_recados.sql`.
* **Proyecto_Fork (Sismos):** Registros oficiales del Servicio Sismológico Nacional (SSN) integrados con los Censos de Población (2020) y Censos Económicos (2019) del INEGI.

## 3. Pruebas de Violación de Dominio (Rechazadas por PostgreSQL)
* `INSERT INTO grupos (grado, letra, ciclo_escolar, id_docente_titular) VALUES (8, 'A', '2026-2027', 1);` -> Rechazado por `grupos_grado_check`.
* `INSERT INTO calificaciones (id_alumno, id_materia, calificacion) VALUES (1, 1, 11.5);` -> Rechazado por `calificaciones_calificacion_check`.
* `INSERT INTO ventas_cafeteria (folio, id_alumno, total) VALUES ('VTA-ERR', 1, -25.00);` -> Rechazado por `ventas_cafeteria_total_check`.

## 4. Matriz de Roles y Privilegios (`06_vistas_y_roles.sql` y `08_procedimientos_y_permisos.sql`)
| Rol de BD | `alumnos` | `vw_directorio_alumnos_seguro` | `pagos_colegiatura` | `registros_enfermeria` | Procedimientos (`SECURITY DEFINER`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `postgres` | `ALL` | `ALL` | `ALL` | `ALL` | `ALL` |
| `rol_aplicacion` | `SELECT` | `SELECT` | `SELECT` *(DML directo revocado)* | `SELECT` | `EXECUTE` (`sp_registrar_pago_con_aviso`, `sp_registrar_atencion_enfermeria`) |
| `rol_consulta` | Denegado (`REVOKE`) | `SELECT` *(oculta CURP y saldos)* | Denegado | Denegado | Denegado |
