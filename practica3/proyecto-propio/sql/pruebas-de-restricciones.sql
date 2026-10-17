-- Pruebas de rechazo (Practica 3)
INSERT INTO grupos (grado, letra, ciclo_escolar, id_docente_titular) VALUES (9, 'A', '2026-2027', 1);
INSERT INTO horarios (id_grupo, id_materia, id_docente, id_salon, dia_semana, hora_inicio, hora_fin) VALUES (1, 1, 1, 1, 'Lunes', '10:00', '09:00');
INSERT INTO pagos_colegiatura (id_alumno, id_periodo, monto_pagado, metodo_pago, referencia) VALUES (99999, 1, 2500.00, 'Efectivo', 'REF-INVALIDA-999');
