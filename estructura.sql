-- Esquema de MediSistema para MySQL 8.x
CREATE DATABASE IF NOT EXISTS MediSistema
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE MediSistema;

CREATE TABLE empleado (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    direccion VARCHAR(150),
    cargo ENUM('ATS', 'Auxiliar de enfermería', 'Celador', 'Administrativo') NOT NULL
) ENGINE = InnoDB;

CREATE TABLE medico (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    direccion VARCHAR(150),
    especialidad VARCHAR(100) NOT NULL,
    tipo ENUM('Titular', 'Interino', 'Sustituto') NOT NULL,
    id_empleado_supervisor INT UNSIGNED NULL,
    CONSTRAINT fk_medico_supervisor
        FOREIGN KEY (id_empleado_supervisor) REFERENCES empleado(id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE paciente (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    direccion VARCHAR(150),
    fecha_nacimiento DATE,
    id_medico INT UNSIGNED NOT NULL,
    CONSTRAINT fk_paciente_medico
        FOREIGN KEY (id_medico) REFERENCES medico(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE horario_medico (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_medico INT UNSIGNED NOT NULL,
    dia_semana ENUM('Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo') NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    CONSTRAINT chk_horario_duracion CHECK (hora_fin > hora_inicio),
    CONSTRAINT fk_horario_medico
        FOREIGN KEY (id_medico) REFERENCES medico(id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE sustitucion (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_medico_sustituido INT UNSIGNED NOT NULL,
    id_medico_sustituto INT UNSIGNED NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    CONSTRAINT chk_sustitucion_distinta CHECK (id_medico_sustituido <> id_medico_sustituto),
    CONSTRAINT chk_sustitucion_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT fk_sustitucion_sustituido
        FOREIGN KEY (id_medico_sustituido) REFERENCES medico(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_sustitucion_sustituto
        FOREIGN KEY (id_medico_sustituto) REFERENCES medico(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE vacaciones_medico (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_medico INT UNSIGNED NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    estado ENUM('Planificada', 'Disfrutada') NOT NULL,
    CONSTRAINT chk_vacaciones_medico_fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT fk_vacaciones_medico
        FOREIGN KEY (id_medico) REFERENCES medico(id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE vacaciones_empleado (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_empleado INT UNSIGNED NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    estado ENUM('Planificada', 'Disfrutada') NOT NULL,
    CONSTRAINT chk_vacaciones_empleado_fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT fk_vacaciones_empleado
        FOREIGN KEY (id_empleado) REFERENCES empleado(id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB;

-- Deben aparecer siete tablas.
SHOW TABLES;
