# Trabajo Individual Prácticas 9–12 — Bryan David Encarnación Lorenzana (`bRYANNDAVID78`)

## 1. Tres Consultas Propias (No Repetidas con el Equipo)
1. **TRC + `EXISTS` (Alumnos atendidos en enfermería con aviso al tutor):**
   * **TRC:** `{ a.curp, a.nombre, a.apellido_paterno | alumnos(a) and exists e (registros_enfermeria(e) and e.id_alumno = a.id_alumno and e.requirio_aviso_tutor = true) }`
   * **SQL:** `SELECT a.curp, a.nombre, a.apellido_paterno FROM alumnos a WHERE EXISTS (SELECT 1 FROM registros_enfermeria e WHERE e.id_alumno = a.id_alumno AND e.requirio_aviso_tutor = TRUE);`
2. **Función de Ventana `RANK()` (Ranking de recados enviados por docente):**
   * **SQL:** `SELECT d.num_empleado, d.nombre, COUNT(r.id_recado) AS envios, RANK() OVER (ORDER BY COUNT(r.id_recado) DESC) AS pos FROM docentes d LEFT JOIN recados r ON r.id_docente = d.id_docente GROUP BY d.id_docente, d.num_empleado, d.nombre;`
3. **Agregación por grado escolar (Colegiaturas cobradas por grado):**
   * **SQL:** `SELECT g.grado, COUNT(DISTINCT a.id_alumno) AS alumnos, COALESCE(SUM(p.monto_pagado),0) AS cobrado FROM grupos g JOIN alumnos a ON a.id_grupo = g.id_grupo LEFT JOIN pagos_colegiatura p ON p.id_alumno = a.id_alumno AND p.estatus = 'Pagado' GROUP BY g.grado ORDER BY g.grado;`

## 2. Explicación Propia de un Disparador (`trg_validar_pago_colegiatura`)
Este disparador `BEFORE INSERT OR UPDATE` consulta el `monto_base` del periodo en `periodos_colegiatura` antes de guardar el pago: si `estatus = 'Pagado'` pero `monto_pagado < monto_base`, bloquea la inserción con `RAISE EXCEPTION` exigiendo registrar el movimiento como `'Parcial'`, garantizando consistencia contable directamente en PostgreSQL.
