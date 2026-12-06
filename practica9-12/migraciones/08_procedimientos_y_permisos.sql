-- 08_procedimientos_y_permisos.sql
-- Ejercicios 4.3 (Procedimientos almacenados) y 4.4 (Permisos SECURITY DEFINER)

CREATE OR REPLACE PROCEDURE sp_registrar_pago_con_aviso(
    p_id_alumno INTEGER,
    p_id_periodo INTEGER,
    p_monto_pagado NUMERIC(10, 2),
    p_metodo_pago VARCHAR(20),
    p_referencia VARCHAR(40)
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_id_tutor INTEGER;
    v_id_docente INTEGER;
    v_monto_base NUMERIC(10, 2);
    v_nombre_periodo VARCHAR(40);
    v_estatus VARCHAR(15);
BEGIN
    IF p_monto_pagado IS NULL OR p_monto_pagado <= 0 THEN
        RAISE EXCEPTION 'El monto pagado debe ser mayor a 0 (recibido: %).', p_monto_pagado;
    END IF;

    IF p_metodo_pago NOT IN ('Tarjeta', 'Transferencia', 'Efectivo') THEN
        RAISE EXCEPTION 'Metodo de pago no valido: %.', p_metodo_pago;
    END IF;

    SELECT a.id_tutor, g.id_docente_titular
    INTO v_id_tutor, v_id_docente
    FROM alumnos a
    JOIN grupos g ON g.id_grupo = a.id_grupo
    WHERE a.id_alumno = p_id_alumno;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe el alumno con id_alumno = %.', p_id_alumno;
    END IF;

    SELECT monto_base, nombre_periodo
    INTO v_monto_base, v_nombre_periodo
    FROM periodos_colegiatura
    WHERE id_periodo = p_id_periodo;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe el periodo de colegiatura con id_periodo = %.', p_id_periodo;
    END IF;

    v_estatus := CASE
        WHEN p_monto_pagado >= v_monto_base THEN 'Pagado'
        ELSE 'Parcial'
    END;

    INSERT INTO pagos_colegiatura (id_alumno, id_periodo, monto_pagado, metodo_pago, estatus, referencia)
    VALUES (p_id_alumno, p_id_periodo, p_monto_pagado, p_metodo_pago, v_estatus, p_referencia);

    INSERT INTO recados (id_tutor, id_alumno, id_docente, tipo, asunto, mensaje, estatus)
    VALUES (
        v_id_tutor,
        p_id_alumno,
        v_id_docente,
        'Aviso',
        'Comprobante de pago: ' || v_nombre_periodo,
        'Se registro un pago por $' || p_monto_pagado || ' (' || v_estatus || ') con referencia ' || p_referencia || '.',
        'Enviado'
    );
END;
$$;

CREATE OR REPLACE PROCEDURE sp_registrar_atencion_enfermeria(
    p_id_alumno INTEGER,
    p_id_usuario_atiende INTEGER,
    p_motivo VARCHAR(120),
    p_observaciones TEXT,
    p_requirio_aviso BOOLEAN,
    p_estatus VARCHAR(20) DEFAULT 'Atendido'
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_id_tutor INTEGER;
    v_id_docente INTEGER;
    v_usuario_activo BOOLEAN;
BEGIN
    SELECT a.id_tutor, g.id_docente_titular
    INTO v_id_tutor, v_id_docente
    FROM alumnos a
    JOIN grupos g ON g.id_grupo = a.id_grupo
    WHERE a.id_alumno = p_id_alumno;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe el alumno con id_alumno = %.', p_id_alumno;
    END IF;

    SELECT activo INTO v_usuario_activo
    FROM usuarios
    WHERE id_usuario = p_id_usuario_atiende;

    IF NOT FOUND OR NOT v_usuario_activo THEN
        RAISE EXCEPTION 'El usuario de enfermeria % no existe o esta inactivo.', p_id_usuario_atiende;
    END IF;

    INSERT INTO registros_enfermeria (
        id_alumno, id_usuario_atiende, motivo, observaciones, requirio_aviso_tutor, estatus
    )
    VALUES (
        p_id_alumno, p_id_usuario_atiende, p_motivo, p_observaciones, p_requirio_aviso, p_estatus
    );

    IF p_requirio_aviso THEN
        INSERT INTO recados (id_tutor, id_alumno, id_docente, tipo, asunto, mensaje, estatus)
        VALUES (
            v_id_tutor,
            p_id_alumno,
            v_id_docente,
            'Aviso',
            'Aviso de Enfermeria: ' || p_motivo,
            'Atencion registrada (' || p_estatus || '): ' || p_observaciones,
            'Enviado'
        );
    END IF;
END;
$$;

GRANT SELECT ON alumnos, grupos, periodos_colegiatura, pagos_colegiatura, recados, registros_enfermeria
    TO rol_aplicacion;

REVOKE INSERT, UPDATE, DELETE ON TABLE pagos_colegiatura FROM rol_aplicacion;

GRANT EXECUTE ON PROCEDURE sp_registrar_pago_con_aviso(INTEGER, INTEGER, NUMERIC, VARCHAR, VARCHAR)
    TO rol_aplicacion;

GRANT EXECUTE ON PROCEDURE sp_registrar_atencion_enfermeria(INTEGER, INTEGER, VARCHAR, TEXT, BOOLEAN, VARCHAR)
    TO rol_aplicacion;