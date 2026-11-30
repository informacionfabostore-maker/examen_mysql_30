USE MediSistema;

-- Agregar relacion de supervision
ALTER TABLE medico
ADD COLUMN id_empleado_supervisor INT,
ADD FOREIGN KEY (id_empleado_supervisor)
REFERENCES empleado(id);

-- Asignar supervisores
UPDATE medico SET id_empleado_supervisor = 1 WHERE id = 1;
UPDATE medico SET id_empleado_supervisor = 1 WHERE id = 2;
UPDATE medico SET id_empleado_supervisor = 4 WHERE id = 3;
UPDATE medico SET id_empleado_supervisor = 4 WHERE id = 4;
UPDATE medico SET id_empleado_supervisor = 5 WHERE id = 5;

-- Agregar pacientes adicionales
INSERT INTO paciente
(id, nombre, apellido, documento, telefono, direccion, fecha_nacimiento, id_medico)
VALUES
(8, 'Julian', 'Rojas', '3008', '3200000008', 'Calle 21', '1990-05-10', 1),
(9, 'Andrea', 'Lopez', '3009', '3200000009', 'Calle 23', '1998-04-12', 1),
(10, 'David', 'Perez', '3010', '3200000010', 'Calle 24', '1989-07-15', 1),
(11, 'Sara', 'Torres', '3011', '3200000011', 'Calle 26', '2001-03-20', 1);