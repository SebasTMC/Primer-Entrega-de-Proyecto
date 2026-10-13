# Trabajo Individual Práctica 5 — Bryan David Encarnación Lorenzana (`bRYANNDAVID78`)

## Experimento de Acción Referencial: `pagos_colegiatura.id_alumno -> alumnos.id_alumno`
1. **Comportamiento real (`ON DELETE RESTRICT`):**
   * Al ejecutar `DELETE FROM alumnos WHERE id_alumno = 1;`, PostgreSQL detiene la sentencia con `ERROR: update or delete on table "alumnos" violates foreign key constraint "pagos_colegiatura_id_alumno_fkey"`, protegiendo los 4 comprobantes de colegiatura registrados para ese alumno.
2. **Comparación con `ON DELETE CASCADE`:**
   * Si se configurara en cascada, borrar un alumno eliminaría automáticamente sus pagos históricos y alteraría los cortes financieros mensuales de la escuela.
3. **Conclusión:** `ON DELETE RESTRICT` es indispensable en tablas transaccionales financieras para garantizar auditabilidad e integridad contable.
