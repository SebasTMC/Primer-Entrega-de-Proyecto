-- 06_vistas_y_roles.sql
-- Ejercicio 2.2 (Vistas) y roles base para control de acceso (Ejercicios 2.2 y 4.4)

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_consulta') THEN
        CREATE ROLE rol_consulta LOGIN PASSWORD 'consulta_dev';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_aplicacion') THEN
        CREATE ROLE rol_aplicacion LOGIN PASSWORD 'app_dev';
    END IF;
END
$$;

GRANT USAGE ON SCHEMA public TO rol_consulta, rol_aplicacion;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM rol_consulta, rol_aplicacion;

CREATE OR REPLACE VIEW vw_expediente_escolar AS
SELECT
    a.id_alumno,
    a.nombre || ' ' || a.apellido_paterno || COALESCE(' ' || a.apellido_materno, '') AS nombre_alumno,
    g.grado || '°' || g.letra AS grupo,
    g.ciclo_escolar,
    COALESCE(s.clave_salon, 'Sin asignar') AS salon,
    d.nombre || ' ' || d.apellido_paterno AS docente_titular,
    t.nombre || ' ' || t.apellido_paterno AS tutor_principal,
    t.telefono AS telefono_tutor
FROM alumnos a
JOIN grupos g ON g.id_grupo = a.id_grupo
JOIN docentes d ON d.id_docente = g.id_docente_titular
LEFT JOIN salones s ON s.id_salon = g.id_salon
JOIN tutores t ON t.id_tutor = a.id_tutor;

CREATE OR REPLACE VIEW vw_directorio_alumnos_seguro AS
SELECT
    a.id_alumno,
    a.nombre,
    a.apellido_paterno,
    a.apellido_materno,
    g.grado,
    g.letra,
    g.ciclo_escolar
FROM alumnos a
JOIN grupos g ON g.id_grupo = a.id_grupo;

REVOKE ALL ON TABLE alumnos FROM rol_consulta;
GRANT SELECT ON vw_directorio_alumnos_seguro TO rol_consulta;
GRANT SELECT ON vw_expediente_escolar TO rol_consulta;

CREATE OR REPLACE VIEW vw_reportes_activos AS
SELECT
    id_reporte,
    folio,
    ubicacion,
    descripcion,
    fecha_reporte,
    estado
FROM reportes_mantenimiento
WHERE estado <> 'Completado';