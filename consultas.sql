USE MediSistema;

-- VISTAS requeridas por las consultas 1, 3, 7, 11, 12 y 19
CREATE OR REPLACE VIEW vista_pacientes_medicos AS
SELECT m.id, m.nombre, m.apellido,
       COUNT(p.id) AS CantidadPacientes
FROM medico AS m
LEFT JOIN paciente AS p ON m.id = p.id_medico
GROUP BY m.id, m.nombre, m.apellido;

CREATE OR REPLACE VIEW vista_horas_medicos AS
SELECT m.id, m.nombre, m.apellido,
       SUM(TIME_TO_SEC(TIMEDIFF(h.hora_fin, h.hora_inicio)) / 3600) AS HorasSemanales
FROM medico AS m
INNER JOIN horario_medico AS h ON m.id = h.id_medico
GROUP BY m.id, m.nombre, m.apellido;

CREATE OR REPLACE VIEW vista_supervisores AS
SELECT e.id, e.nombre, e.apellido,
       COUNT(p.id) AS CantidadPacientes
FROM empleado AS e
LEFT JOIN medico AS m ON e.id = m.id_empleado_supervisor
LEFT JOIN paciente AS p ON m.id = p.id_medico
GROUP BY e.id, e.nombre, e.apellido;

-- CONSULTA 1
-- Numero de pacientes atendidos por cada medico

SELECT *
FROM vista_pacientes_medicos;


-- CONSULTA 2
-- Total de dias de vacaciones planificadas
-- y disfrutadas por cada empleado

SELECT e.nombre, e.apellido,
       COALESCE(SUM(
           CASE
               WHEN v.estado = 'Planificada'
               THEN DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1
           END
       ), 0) AS DiasPlanificados,
       COALESCE(SUM(
           CASE
               WHEN v.estado = 'Disfrutada'
               THEN DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1
           END
       ), 0) AS DiasDisfrutados
FROM empleado AS e
LEFT JOIN vacaciones_empleado AS v
ON e.id = v.id_empleado
GROUP BY e.id, e.nombre, e.apellido;


-- CONSULTA 3
-- Medicos con mayor cantidad de horas
-- de consulta en la semana

SELECT *
FROM vista_horas_medicos
WHERE HorasSemanales = (
    SELECT MAX(HorasSemanales)
    FROM vista_horas_medicos
);


-- CONSULTA 4
-- Numero de sustituciones realizadas
-- por cada medico sustituto

SELECT m.nombre, m.apellido,
       COUNT(s.id) AS CantidadSustituciones
FROM medico AS m
LEFT JOIN sustitucion AS s
ON m.id = s.id_medico_sustituto
AND s.fecha_fin < CURDATE()
WHERE m.tipo = 'Sustituto'
GROUP BY m.id, m.nombre, m.apellido;


-- CONSULTA 5
-- Numero de medicos que estan
-- actualmente en sustitucion

SELECT COUNT(DISTINCT id_medico_sustituido)
AS MedicosEnSustitucion
FROM sustitucion
WHERE fecha_inicio <= CURDATE()
AND (fecha_fin >= CURDATE()
OR fecha_fin IS NULL);


-- CONSULTA 6
-- Horas totales de consulta por medico
-- por dia de la semana

SELECT m.nombre, m.apellido, h.dia_semana,
       SUM(TIME_TO_SEC(TIMEDIFF(
           h.hora_fin, h.hora_inicio
       )) / 3600) AS HorasTotales
FROM medico AS m
INNER JOIN horario_medico AS h
ON m.id = h.id_medico
GROUP BY m.id, m.nombre, m.apellido,
         h.dia_semana;


-- CONSULTA 7
-- Medico con mayor cantidad
-- de pacientes asignados

SELECT *
FROM vista_pacientes_medicos
WHERE CantidadPacientes = (
    SELECT MAX(CantidadPacientes)
    FROM vista_pacientes_medicos
);


-- CONSULTA 8
-- Empleados con mas de 10 dias
-- de vacaciones disfrutadas

SELECT e.nombre, e.apellido,
       SUM(DATEDIFF(v.fecha_fin,
           v.fecha_inicio) + 1) AS DiasDisfrutados
FROM empleado AS e
INNER JOIN vacaciones_empleado AS v
ON e.id = v.id_empleado
WHERE v.estado = 'Disfrutada'
GROUP BY e.id, e.nombre, e.apellido
HAVING DiasDisfrutados > 10;


-- CONSULTA 9
-- Medicos que actualmente estan
-- realizando una sustitucion

SELECT DISTINCT m.id, m.nombre,
       m.apellido, m.tipo
FROM medico AS m
INNER JOIN sustitucion AS s
ON m.id = s.id_medico_sustituto
WHERE s.fecha_inicio <= CURDATE()
AND (s.fecha_fin >= CURDATE()
OR s.fecha_fin IS NULL);


-- CONSULTA 10
-- Promedio de horas de consulta
-- por medico por dia de la semana

SELECT m.nombre, m.apellido, h.dia_semana,
       AVG(TIME_TO_SEC(TIMEDIFF(
           h.hora_fin, h.hora_inicio
       )) / 3600) AS PromedioHoras
FROM medico AS m
INNER JOIN horario_medico AS h
ON m.id = h.id_medico
GROUP BY m.id, m.nombre, m.apellido,
         h.dia_semana;


-- CONSULTA 11
-- Empleados con mayor numero de pacientes
-- atendidos por los medicos bajo su supervision

SELECT *
FROM vista_supervisores
WHERE CantidadPacientes = (
    SELECT MAX(CantidadPacientes)
    FROM vista_supervisores
);


-- CONSULTA 12
-- Medicos con mas de 5 pacientes
-- y total de horas de consulta en la semana

SELECT vp.nombre, vp.apellido,
       vp.CantidadPacientes,
       vh.HorasSemanales
FROM vista_pacientes_medicos AS vp
LEFT JOIN vista_horas_medicos AS vh
ON vp.id = vh.id
WHERE vp.CantidadPacientes > 5;
-- CONSULTA 13
-- Total de dias de vacaciones planificadas
-- y disfrutadas por cada tipo de empleado

SELECT te.nombre AS tipo_empleado,
       COALESCE(SUM(
           CASE
               WHEN v.estado = 'Planificada'
               THEN DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1
           END
       ), 0) AS DiasPlanificados,
       COALESCE(SUM(
           CASE
               WHEN v.estado = 'Disfrutada'
               THEN DATEDIFF(v.fecha_fin, v.fecha_inicio) + 1
           END
       ), 0) AS DiasDisfrutados
FROM empleado AS e
INNER JOIN tipo_empleado AS te
ON e.id_tipo_empleado = te.id
LEFT JOIN vacaciones_empleado AS v
ON e.id = v.id_empleado
GROUP BY te.id, te.nombre;


-- CONSULTA 14
-- Total de pacientes por cada tipo de medico

SELECT m.tipo,
       COUNT(p.id) AS TotalPacientes
FROM medico AS m
LEFT JOIN paciente AS p
ON m.id = p.id_medico
GROUP BY m.tipo;


-- CONSULTA 15
-- Total de horas de consulta por medico
-- y dia de la semana

SELECT m.nombre, m.apellido, h.dia_semana,
       SUM(TIME_TO_SEC(TIMEDIFF(
           h.hora_fin, h.hora_inicio
       )) / 3600) AS TotalHoras
FROM medico AS m
INNER JOIN horario_medico AS h
ON m.id = h.id_medico
GROUP BY m.id, m.nombre, m.apellido,
         h.dia_semana;


-- CONSULTA 16
-- Numero de sustituciones por tipo de medico

SELECT m.tipo,
       COUNT(s.id) AS TotalSustituciones
FROM medico AS m
LEFT JOIN sustitucion AS s
ON m.id = s.id_medico_sustituido
GROUP BY m.tipo;


-- CONSULTA 17
-- Total de pacientes por medico
-- y por especialidad

SELECT m.nombre, m.apellido, e.nombre AS especialidad,
       COUNT(p.id) AS TotalPacientes
FROM medico AS m
INNER JOIN especialidad AS e
ON m.id_especialidad = e.id
LEFT JOIN paciente AS p
ON m.id = p.id_medico
GROUP BY m.id, m.nombre, m.apellido,
         e.id, e.nombre;


-- CONSULTA 18
-- Empleados y medicos con mas de
-- 20 dias de vacaciones planificadas

SELECT e.nombre, e.apellido,
       'Empleado' AS TipoPersonal,
       SUM(DATEDIFF(v.fecha_fin,
           v.fecha_inicio) + 1) AS DiasPlanificados
FROM empleado AS e
INNER JOIN vacaciones_empleado AS v
ON e.id = v.id_empleado
WHERE v.estado = 'Planificada'
GROUP BY e.id, e.nombre, e.apellido
HAVING DiasPlanificados > 20

UNION ALL

SELECT m.nombre, m.apellido,
       'Medico' AS TipoPersonal,
       SUM(DATEDIFF(v.fecha_fin,
           v.fecha_inicio) + 1) AS DiasPlanificados
FROM medico AS m
INNER JOIN vacaciones_medico AS v
ON m.id = v.id_medico
WHERE v.estado = 'Planificada'
GROUP BY m.id, m.nombre, m.apellido
HAVING DiasPlanificados > 20;


-- CONSULTA 19
-- Medicos con el mayor numero de pacientes
-- actualmente en sustitucion

SELECT vp.nombre, vp.apellido,
       vp.CantidadPacientes
FROM vista_pacientes_medicos AS vp
WHERE vp.id IN (
    SELECT s.id_medico_sustituido
    FROM sustitucion AS s
    WHERE s.fecha_inicio <= CURDATE()
    AND (s.fecha_fin >= CURDATE()
    OR s.fecha_fin IS NULL)
)
AND vp.CantidadPacientes = (
    SELECT MAX(vp2.CantidadPacientes)
    FROM vista_pacientes_medicos AS vp2
    INNER JOIN sustitucion AS s
    ON vp2.id = s.id_medico_sustituido
    WHERE s.fecha_inicio <= CURDATE()
    AND (s.fecha_fin >= CURDATE()
    OR s.fecha_fin IS NULL)
);


-- CONSULTA 20
-- Total de horas de consulta por
-- especialidad y dia de la semana

SELECT e.nombre AS especialidad, h.dia_semana,
       SUM(TIME_TO_SEC(TIMEDIFF(
           h.hora_fin, h.hora_inicio
       )) / 3600) AS TotalHoras
FROM medico AS m
INNER JOIN especialidad AS e
ON m.id_especialidad = e.id
INNER JOIN horario_medico AS h
ON m.id = h.id_medico
GROUP BY e.id, e.nombre, h.dia_semana;
