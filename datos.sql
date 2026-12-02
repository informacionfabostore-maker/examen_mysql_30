USE MediSistema;

-- Insertar tipos de empleados
INSERT INTO tipo_empleado (id, nombre)
VALUES
(1, 'ATS'),
(2, 'Auxiliar de enfermeria'),
(3, 'Celador'),
(4, 'Administrativo');

-- Insertar especialidades medicas
INSERT INTO especialidad (id, nombre)
VALUES
(1, 'Medicina general'),
(2, 'Pediatria'),
(3, 'Cardiologia');

-- Insertar empleados
INSERT INTO empleado
(id, nombre, apellido, documento, telefono, direccion, id_tipo_empleado)
VALUES
(1, 'Maria', 'Lopez', '2001', '3100000001', 'Calle 12', 1),
(2, 'Ana', 'Perez', '2002', '3100000002', 'Calle 15', 2),
(3, 'Pedro', 'Garcia', '2003', '3100000003', 'Calle 18', 3),
(4, 'Diana', 'Castro', '2004', '3100000004', 'Calle 22', 4),
(5, 'Luisa', 'Moreno', '2005', '3100000005', 'Calle 25', 1);

-- Insertar medicos
INSERT INTO medico
(id, nombre, apellido, documento, telefono, direccion, id_especialidad, tipo, id_empleado_supervisor)
VALUES
(1, 'Carlos', 'Ramirez', '1001', '3000000001', 'Calle 10', 1, 'Titular', 1),
(2, 'Laura', 'Gomez', '1002', '3000000002', 'Calle 20', 2, 'Titular', 1),
(3, 'Andres', 'Torres', '1003', '3000000003', 'Calle 30', 3, 'Interino', 4),
(4, 'Sofia', 'Martinez', '1004', '3000000004', 'Calle 40', 1, 'Sustituto', 4),
(5, 'Daniel', 'Rojas', '1005', '3000000005', 'Calle 50', 2, 'Sustituto', 5);

-- Insertar pacientes
INSERT INTO paciente
(id, nombre, apellido, documento, telefono, direccion, fecha_nacimiento, id_medico)
VALUES
(1, 'Juan', 'Diaz', '3001', '3200000001', 'Calle 5', '1995-03-12', 1),
(2, 'Camila', 'Vargas', '3002', '3200000002', 'Calle 8', '2000-06-15', 1),
(3, 'Mateo', 'Silva', '3003', '3200000003', 'Calle 9', '2018-02-20', 2),
(4, 'Valentina', 'Ruiz', '3004', '3200000004', 'Calle 11', '2015-08-10', 2),
(5, 'Jorge', 'Mendoza', '3005', '3200000005', 'Calle 13', '1980-04-25', 3),
(6, 'Paula', 'Herrera', '3006', '3200000006', 'Calle 16', '1998-09-14', 4),
(7, 'Felipe', 'Ortiz', '3007', '3200000007', 'Calle 19', '2020-07-21', 5),
(8, 'Julian', 'Rojas', '3008', '3200000008', 'Calle 21', '1990-05-10', 1),
(9, 'Andrea', 'Lopez', '3009', '3200000009', 'Calle 23', '1998-04-12', 1),
(10, 'David', 'Perez', '3010', '3200000010', 'Calle 24', '1989-07-15', 1),
(11, 'Sara', 'Torres', '3011', '3200000011', 'Calle 26', '2001-03-20', 1);

-- Insertar horarios
INSERT INTO horario_medico
(id_medico, dia_semana, hora_inicio, hora_fin)
VALUES
(1, 'Lunes', '08:00:00', '12:00:00'),
(1, 'Miercoles', '08:00:00', '14:00:00'),
(1, 'Viernes', '08:00:00', '12:00:00'),
(2, 'Martes', '08:00:00', '13:00:00'),
(2, 'Jueves', '08:00:00', '13:00:00'),
(3, 'Lunes', '07:00:00', '12:00:00'),
(3, 'Viernes', '07:00:00', '12:00:00'),
(4, 'Miercoles', '08:00:00', '16:00:00'),
(5, 'Jueves', '08:00:00', '16:00:00');

-- Insertar sustituciones
INSERT INTO sustitucion
(id_medico_sustituido, id_medico_sustituto, fecha_inicio, fecha_fin)
VALUES
(1, 4, '2026-11-25', '2026-12-05'),
(2, 5, '2026-12-10', '2026-12-20'),
(1, 4, '2026-10-01', '2026-10-10');

-- Insertar vacaciones de medicos
INSERT INTO vacaciones_medico
(id_medico, fecha_inicio, fecha_fin, estado)
VALUES
(1, '2026-11-25', '2026-12-05', 'Planificada'),
(2, '2026-12-10', '2026-12-20', 'Planificada'),
(1, '2026-10-01', '2026-10-10', 'Disfrutada'),
(3, '2026-09-01', '2026-09-15', 'Disfrutada');

-- Insertar vacaciones de empleados
INSERT INTO vacaciones_empleado
(id_empleado, fecha_inicio, fecha_fin, estado)
VALUES
(1, '2026-12-01', '2026-12-15', 'Planificada'),
(2, '2026-10-01', '2026-10-15', 'Disfrutada'),
(3, '2026-12-10', '2026-12-25', 'Planificada'),
(4, '2026-09-01', '2026-09-15', 'Disfrutada');

