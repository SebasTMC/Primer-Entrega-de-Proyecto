# Parte 1 — Cálculo Relacional (Práctica 9)

## 1. Cinco Consultas en Cálculo Relacional de Tuplas (TRC)
1. **Alumnos en 6° grado (`EXISTS`):** `{ a.curp, a.nombre, a.apellido_paterno | alumnos(a) and exists g (grupos(g) and g.id_grupo = a.id_grupo and g.grado = 6) }`
2. **Alumnos que pagaron TODOS los periodos (División / doble `NOT EXISTS`):** `{ a.id_alumno, a.nombre, a.apellido_paterno | alumnos(a) and not exists p (periodos_colegiatura(p) and not exists pg (pagos_colegiatura(pg) and pg.id_alumno = a.id_alumno and pg.id_periodo = p.id_periodo and pg.estatus = 'Pagado')) }`
3. **Docentes activos en laboratorio `COMP-01`:** `{ d.num_empleado, d.nombre, d.apellido_paterno | docentes(d) and d.activo = true and exists h (horarios(h) and exists s (salones(s) and h.id_docente = d.id_docente and h.id_salon = s.id_salon and s.clave_salon = 'COMP-01')) }`
4. **Tutores de alumnos con calificación >= 9.0:** `{ t.nombre, t.apellido_paterno, t.telefono | tutores(t) and exists a (alumnos(a) and exists c (calificaciones(c) and a.id_tutor = t.id_tutor and c.id_alumno = a.id_alumno and c.calificacion >= 9.0)) }`
5. **Salones en Edificio A sin reportes pendientes:** `{ s.clave_salon, s.capacidad | salones(s) and s.edificio = 'Edificio A (Ala Izquierda)' and not exists r (reportes_mantenimiento(r) and r.ubicacion = s.clave_salon and r.estado <> 'Completado') }`

## 2. DRC vs. TRC y Tres Lenguajes
* **DRC Consulta 1:** `{ <curp, nom, ap> | exists id_a, ap_m, fn, id_t, id_g (alumnos(id_a, curp, nom, ap, ap_m, fn, id_t, id_g) and exists gr, le, ci, id_d, id_s (grupos(id_g, gr, le, ci, id_d, id_s) and gr = 6)) }`
* **Comparación:** TRC opera por nombre de atributo (`a.curp`), evitando errores posicionales del DRC. Álgebra Relacional es procedimental (`pi(pagos) / pi(periodos)`), mientras TRC y SQL son declarativos (`NOT EXISTS`).
