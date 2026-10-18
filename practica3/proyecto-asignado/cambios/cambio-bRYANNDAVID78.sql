-- Cambio de esquema individual sobre Sismos (Bryan David Encarnacion Lorenzana)
CREATE TABLE IF NOT EXISTS alertas_sismicas_evaluadas (
    id_alerta SERIAL PRIMARY KEY,
    id_sismo INTEGER NOT NULL REFERENCES dim_sismos(id_sismo) ON UPDATE CASCADE ON DELETE CASCADE,
    id_zonas INTEGER NOT NULL REFERENCES dim_zonas(id_zonas) ON UPDATE CASCADE ON DELETE RESTRICT,
    nivel_severidad VARCHAR(20) NOT NULL CHECK (nivel_severidad IN ('Bajo', 'Moderado', 'Alto', 'Critico')),
    indice_vulnerabilidad NUMERIC(10, 4) NOT NULL CHECK (indice_vulnerabilidad >= 0),
    fecha_evaluacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (id_sismo, id_zonas)
);
