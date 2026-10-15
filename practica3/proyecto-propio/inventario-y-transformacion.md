# Reglas de Transformación y Diccionario de Datos (18 Tablas Reales)

## 1. Reglas de Transformación Aplicadas
* **Regla 1 (Entidades fuertes):** `tutores`, `docentes`, `salones`, `grupos`, `alumnos`, `materias`, `periodos_colegiatura`, `personal`.
* **Regla 2 (Atributos compuestos):** Descomposición en `nombre`, `apellido_paterno` y `apellido_materno` en `alumnos` y `tutores`.
* **Regla 4 (Relaciones 1:N):** `docentes (1) -> grupos (N)` (`id_docente_titular`), `grupos (1) -> alumnos (N)` (`id_grupo`).
* **Regla 5 y 8 (N:M y entidades débiles):** `alumno_tutores` (`PK(id_alumno, id_tutor)` + `UNIQUE(id_tutor)`), `calificaciones` (`UNIQUE(id_alumno, id_materia, ciclo_escolar)`), `pagos_colegiatura` (`UNIQUE(id_alumno, id_periodo)`), `recado_respuestas` (`UNIQUE(id_recado, id_alumno)`).
* **Regla 6 (1:1):** `salones (1) <-> grupos (1)` mediante `id_salon UNIQUE`.
* **Regla 7 (Cuaternaria):** `horarios` une `grupos`, `materias`, `docentes` y `salones` sin empalmes por grupo ni salón.
* **Regla 9 (Jerarquía ISA — Estrategia B):** `usuarios` concentra los 7 roles (`Director`, `Administrativo`, `Docente`, `Enfermeria`, `Cafeteria`, `Mantenimiento`, `Alumno`) con discriminador `rol` y FKs únicas `id_docente` e `id_alumno`.

## 2. Diccionario de Datos (18 Tablas)
| Tabla | Clave Primaria / Únicas | Claves Foráneas | Restricciones Clave |
| :--- | :--- | :--- | :--- |
| `tutores` | `id_tutor` (PK), `correo` (UK) | — | `parentesco CHECK` |
| `docentes` | `id_docente` (PK), `num_empleado` (UK), `correo` (UK) | — | `activo BOOLEAN` |
| `salones` | `id_salon` (PK), `clave_salon` (UK), `codigo_svg` (UK) | — | `capacidad 1..60`, `planta CHECK` |
| `grupos` | `id_grupo` (PK), `UNIQUE(grado,letra,ciclo_escolar)` | `id_docente_titular`, `id_salon` (UK) | `grado 1..6`, `letra ~ '^[A-F]$'` |
| `alumnos` | `id_alumno` (PK), `curp` (UK) | `id_tutor`, `id_grupo` | `curp CHAR(18)`, `total_pagado_acumulado` |
| `alumno_tutores` | `(id_alumno, id_tutor)` (PK), `id_tutor` (UK) | `id_alumno`, `id_tutor` | Máx. 2 tutores por alumno (trigger) |
| `materias` | `id_materia` (PK), `clave_materia` (UK) | — | `grado_sugerido 1..6` |
| `horarios` | `id_horario` (PK) | `id_grupo`, `id_materia`, `id_docente`, `id_salon` | `hora_fin > hora_inicio`, sin traslapes |
| `periodos_colegiatura` | `id_periodo` (PK), `nombre_periodo` (UK) | — | `monto_base > 0` |
| `pagos_colegiatura` | `id_pago` (PK), `referencia` (UK), `UNIQUE(id_alumno,id_periodo)` | `id_alumno`, `id_periodo` | `monto_pagado > 0`, `metodo_pago CHECK` |
| `calificaciones` | `id_calificacion` (PK), `UNIQUE(id_alumno,id_materia,ciclo_escolar)` | `id_alumno`, `id_materia` | `calificacion 0..10` |
| `recados` | `id_recado` (PK) | `id_tutor`, `id_alumno`, `id_grupo`, `id_docente` | `id_grupo IS NOT NULL OR id_alumno IS NOT NULL` |
| `recado_respuestas` | `id_respuesta` (PK), `UNIQUE(id_recado,id_alumno)` | `id_recado`, `id_alumno`, `id_tutor` | `estado_respuesta CHECK` |
| `usuarios` | `id_usuario` (PK), `usuario` (UK), `correo` (UK) | `id_docente` (UK), `id_alumno` (UK) | `password_hash CHAR(64)`, `rol CHECK` |
| `personal` | `id_empleado` (PK), `clave_empleado` (UK) | — | `salario > 0`, `puesto CHECK` |
| `registros_enfermeria` | `id_atencion` (PK) | `id_alumno`, `id_usuario_atiende` | `estatus CHECK` |
| `ventas_cafeteria` | `id_venta` (PK), `folio` (UK) | `id_alumno`, `id_usuario_registra` | `total > 0` |
| `reportes_mantenimiento` | `id_reporte` (PK), `folio` (UK) | `id_usuario_registra` | `estado CHECK` |
