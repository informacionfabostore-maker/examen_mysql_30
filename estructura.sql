-- Crear base de datos
CREATE DATABASE IF NOT EXISTS MediSistema;

USE MediSistema;

-- Catalogo de tipos de empleados
CREATE TABLE tipo_empleado (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

-- Catalogo de especialidades medicas
CREATE TABLE especialidad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

-- Tabla de empleados
CREATE TABLE empleado (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    direccion VARCHAR(150),
    id_tipo_empleado INT NOT NULL,
    FOREIGN KEY (id_tipo_empleado) REFERENCES tipo_empleado(id)
);

-- Tabla de medicos; se crea despues de empleado para incluir la relacion de supervision
CREATE TABLE medico (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    direccion VARCHAR(150),
    id_especialidad INT NOT NULL,
    tipo ENUM('Titular', 'Interino', 'Sustituto') NOT NULL,
    id_empleado_supervisor INT NULL,
    FOREIGN KEY (id_especialidad) REFERENCES especialidad(id),
    FOREIGN KEY (id_empleado_supervisor) REFERENCES empleado(id)
);

-- Tabla de pacientes
CREATE TABLE paciente (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    direccion VARCHAR(150),
    fecha_nacimiento DATE,
    id_medico INT NOT NULL,
    FOREIGN KEY (id_medico) REFERENCES medico(id)
);

-- Tabla de horarios de consulta
CREATE TABLE horario_medico (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_medico INT NOT NULL,
    dia_semana VARCHAR(15) NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    FOREIGN KEY (id_medico) REFERENCES medico(id)
);

-- Tabla de sustituciones
CREATE TABLE sustitucion (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_medico_sustituido INT NOT NULL,
    id_medico_sustituto INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    FOREIGN KEY (id_medico_sustituido) REFERENCES medico(id),
    FOREIGN KEY (id_medico_sustituto) REFERENCES medico(id)
);

-- Tabla de vacaciones de medicos
CREATE TABLE vacaciones_medico (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_medico INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    estado ENUM('Planificada', 'Disfrutada') NOT NULL,
    FOREIGN KEY (id_medico) REFERENCES medico(id)
);

-- Tabla de vacaciones de empleados
CREATE TABLE vacaciones_empleado (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_empleado INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    estado ENUM('Planificada', 'Disfrutada') NOT NULL,
    FOREIGN KEY (id_empleado) REFERENCES empleado(id)
);

-- Verificar tablas creadas
SHOW TABLES;
