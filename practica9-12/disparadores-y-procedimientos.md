# Parte 4 — Disparadores, Procedimientos, Rendimiento y Portabilidad (Práctica 12)

## 1. Disparadores (`05_expansion_abc_tutores_recados.sql` y `07_disparadores.sql`)
* `trg_validar_max_dos_tutores` (`BEFORE INSERT/UPDATE`): Impide asignar más de 2 tutores exclusivos por alumno.
* `trg_validar_pago_colegiatura` (`BEFORE INSERT/UPDATE`): Valida que un pago `Pagado` cubra el `monto_base` de `periodos_colegiatura`.
* `trg_auditar_calificaciones` (`AFTER INSERT/UPDATE/DELETE`): Registra cambios `OLD`/`NEW` en `JSONB` dentro de `auditoria_calificaciones`.
* `trg_actualizar_total_pagado` (`AFTER INSERT/UPDATE/DELETE`): Mantiene actualizado el saldo derivado `alumnos.total_pagado_acumulado`.

## 2. Procedimientos Almacenados (`08_procedimientos_y_permisos.sql`)
* `sp_registrar_pago_con_aviso` y `sp_registrar_atencion_enfermeria` bajo `SECURITY DEFINER`, revocando DML directo sobre `pagos_colegiatura` al `rol_aplicacion`.

## 3. Rendimiento (`EXPLAIN ANALYZE`) y Portabilidad
* **Índices:** `idx_bitacora_alumno_fecha` sobre 100,000 filas cambia `Seq Scan` (~18 ms) a `Index Scan` (~0.45 ms).
* **Portabilidad:** PostgreSQL usa `SERIAL`, `||` y `~`; MySQL/MariaDB usa `AUTO_INCREMENT`, `CONCAT()` y `REGEXP`.
