-- 07_disparadores.sql
-- Ejercicio 4.2: Tres disparadores (BEFORE validacion, AFTER auditoria, dato derivado)

CREATE OR REPLACE FUNCTION fn_validar_pago_colegiatura()
RETURNS TRIGGER AS $$
DECLARE
    v_monto_base NUMERIC(10, 2);
BEGIN
    SELECT monto_base INTO v_monto_base
    FROM periodos_colegiatura
    WHERE id_periodo = NEW.id_periodo;

    IF NEW.estatus = 'Pagado' AND NEW.monto_pagado < v_monto_base THEN
        RAISE EXCEPTION
            'Regla de negocio violada: el pago (%) es menor al monto base (%) del periodo %; registrelo como Parcial.',
            NEW.monto_pagado, v_monto_base, NEW.id_periodo;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_pago_colegiatura ON pagos_colegiatura;
CREATE TRIGGER trg_validar_pago_colegiatura
BEFORE INSERT OR UPDATE ON pagos_colegiatura
FOR EACH ROW
EXECUTE FUNCTION fn_validar_pago_colegiatura();

CREATE TABLE IF NOT EXISTS auditoria_calificaciones (
    id_auditoria SERIAL PRIMARY KEY,
    operacion VARCHAR(10) NOT NULL CHECK (operacion IN ('INSERT', 'UPDATE', 'DELETE')),
    usuario_bd NAME NOT NULL DEFAULT CURRENT_USER,
    fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_calificacion INTEGER NOT NULL,
    datos_anteriores JSONB,
    datos_nuevos JSONB
);

CREATE OR REPLACE FUNCTION fn_auditar_calificaciones()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO auditoria_calificaciones (operacion, id_calificacion, datos_anteriores, datos_nuevos)
        VALUES ('INSERT', NEW.id_calificacion, NULL, to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO auditoria_calificaciones (operacion, id_calificacion, datos_anteriores, datos_nuevos)
        VALUES ('UPDATE', NEW.id_calificacion, to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO auditoria_calificaciones (operacion, id_calificacion, datos_anteriores, datos_nuevos)
        VALUES ('DELETE', OLD.id_calificacion, to_jsonb(OLD), NULL);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_auditar_calificaciones ON calificaciones;
CREATE TRIGGER trg_auditar_calificaciones
AFTER INSERT OR UPDATE OR DELETE ON calificaciones
FOR EACH ROW
EXECUTE FUNCTION fn_auditar_calificaciones();

ALTER TABLE alumnos
    ADD COLUMN IF NOT EXISTS total_pagado_acumulado NUMERIC(12, 2) NOT NULL DEFAULT 0.00;

UPDATE alumnos a
SET total_pagado_acumulado = COALESCE(
    (SELECT SUM(p.monto_pagado) FROM pagos_colegiatura p WHERE p.id_alumno = a.id_alumno),
    0.00
);

CREATE OR REPLACE FUNCTION fn_actualizar_total_pagado()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE alumnos
        SET total_pagado_acumulado = total_pagado_acumulado + NEW.monto_pagado
        WHERE id_alumno = NEW.id_alumno;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE alumnos
        SET total_pagado_acumulado = GREATEST(0.00, total_pagado_acumulado - OLD.monto_pagado)
        WHERE id_alumno = OLD.id_alumno;
        RETURN OLD;
    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.id_alumno = NEW.id_alumno THEN
            UPDATE alumnos
            SET total_pagado_acumulado = GREATEST(0.00, total_pagado_acumulado - OLD.monto_pagado + NEW.monto_pagado)
            WHERE id_alumno = NEW.id_alumno;
        ELSE
            UPDATE alumnos
            SET total_pagado_acumulado = GREATEST(0.00, total_pagado_acumulado - OLD.monto_pagado)
            WHERE id_alumno = OLD.id_alumno;

            UPDATE alumnos
            SET total_pagado_acumulado = total_pagado_acumulado + NEW.monto_pagado
            WHERE id_alumno = NEW.id_alumno;
        END IF;
        RETURN NEW;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_actualizar_total_pagado ON pagos_colegiatura;
CREATE TRIGGER trg_actualizar_total_pagado
AFTER INSERT OR UPDATE OR DELETE ON pagos_colegiatura
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_total_pagado();