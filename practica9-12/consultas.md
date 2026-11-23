# Parte 3 — Consultas SQL (Prácticas 10 y 11)

## 1. Consultas sobre `Proyecto_Primaria`
1. **`DISTINCT` y `ORDER BY`:** `SELECT DISTINCT edificio, planta, clave_salon FROM salones ORDER BY edificio, clave_salon;`
2. **Agregadas (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`):** `SELECT metodo_pago, COUNT(*), SUM(monto_pagado), ROUND(AVG(monto_pagado),2), MIN(monto_pagado), MAX(monto_pagado) FROM pagos_colegiatura GROUP BY metodo_pago;`
3. **`GROUP BY` + `HAVING`:** `SELECT id_alumno, SUM(monto_pagado) AS total FROM pagos_colegiatura WHERE estatus = 'Pagado' GROUP BY id_alumno HAVING SUM(monto_pagado) > 5000;`
4. **`LEFT JOIN` (alumnos sin atención en enfermería):** `SELECT a.id_alumno, a.nombre, a.apellido_paterno FROM alumnos a LEFT JOIN registros_enfermeria e ON e.id_alumno = a.id_alumno WHERE e.id_atencion IS NULL;`
5. **Conjuntos (`INTERSECT`):** `SELECT id_alumno FROM pagos_colegiatura INTERSECT SELECT id_alumno FROM calificaciones;`
6. **Subconsulta `ALL`:** `SELECT DISTINCT id_alumno, calificacion FROM calificaciones WHERE calificacion >= ALL (SELECT c.calificacion FROM calificaciones c JOIN alumnos a ON a.id_alumno = c.id_alumno WHERE a.id_grupo = 1);`
7. **Subconsulta correlacionada (`NOT EXISTS`):** `SELECT t.id_tutor, t.nombre FROM tutores t WHERE NOT EXISTS (SELECT 1 FROM recado_respuestas rr WHERE rr.id_tutor = t.id_tutor);`
8. **CTE + Ventana (`DENSE_RANK`):** `WITH p AS (SELECT g.grado, a.nombre, ROUND(AVG(c.calificacion),2) AS prom FROM alumnos a JOIN grupos g ON g.id_grupo=a.id_grupo JOIN calificaciones c ON c.id_alumno=a.id_alumno GROUP BY g.grado, a.nombre) SELECT grado, nombre, prom, DENSE_RANK() OVER (PARTITION BY grado ORDER BY prom DESC) FROM p;`

## 2. Consultas Analíticas sobre Almacén Sísmico (`Proyecto_Fork`)
Implementadas en [`consultas/sismos-analiticas.sql`](./consultas/sismos-analiticas.sql) usando `CTE`, `DENSE_RANK()`, `ROW_NUMBER()` y `SUM() OVER (ORDER BY t.anio)`.
