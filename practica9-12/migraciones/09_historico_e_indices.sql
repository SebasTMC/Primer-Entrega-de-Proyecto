-- 09_historico_e_indices.sql
-- Tablas e indices para Ejercicio 2.4 (edicion en lote) y Ejercicio 3.3 (rendimiento >=100,000 filas)

CREATE TABLE IF NOT EXISTS reportes_mantenimiento_historico (
    id_reporte INTEGER PRIMARY KEY,
    folio VARCHAR(20) NOT NULL UNIQUE,
    ubicacion VARCHAR(120) NOT NULL,
    descripcion TEXT NOT NULL,
    fecha_reporte DATE NOT NULL,
    estado VARCHAR(20) NOT NULL,
    id_usuario_registra INTEGER,
    fecha_archivado TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS bitacora_accesos_escolares (
    id_acceso BIGSERIAL PRIMARY KEY,
    id_alumno INTEGER NOT NULL REFERENCES alumnos(id_alumno)
        ON UPDATE CASCADE ON DELETE CASCADE,
    fecha_evento DATE NOT NULL,
    hora_evento TIME NOT NULL,
    tipo_evento VARCHAR(10) NOT NULL CHECK (tipo_evento IN ('Entrada', 'Salida')),
    puerta VARCHAR(20) NOT NULL CHECK (puerta IN ('Puerta Norte', 'Puerta Sur', 'Acceso Tutor')),
    observacion VARCHAR(100)
);

CREATE INDEX IF NOT EXISTS idx_pagos_alumno_estatus
    ON pagos_colegiatura (id_alumno, estatus);

CREATE INDEX IF NOT EXISTS idx_calificaciones_alumno_ciclo
    ON calificaciones (id_alumno, ciclo_escolar);