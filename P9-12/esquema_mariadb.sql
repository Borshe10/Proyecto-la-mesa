CREATE DATABASE IF NOT EXISTS restaurante
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE restaurante;

CREATE TABLE empleado (
    id_empleado INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    fecha_contratacion DATE NOT NULL,
    rfc VARCHAR(13) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE telefono_empleado (
    id_empleado INT NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_empleado, telefono),
    CONSTRAINT fk_tel_emp FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE mesero (
    id_empleado INT PRIMARY KEY,
    turno VARCHAR(20) NOT NULL,
    CONSTRAINT chk_mesero_turno CHECK (turno IN ('Matutino', 'Vespertino', 'Nocturno')),
    CONSTRAINT fk_mesero_emp FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE chef (
    id_empleado INT PRIMARY KEY,
    anios_experiencia INT NOT NULL,
    especialidad VARCHAR(60) NOT NULL,
    CONSTRAINT chk_chef_exp CHECK (anios_experiencia >= 0),
    CONSTRAINT fk_chef_emp FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(120) NOT NULL UNIQUE,
    calle VARCHAR(100) NOT NULL,
    numero VARCHAR(20) NOT NULL,
    colonia VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE telefono_cliente (
    id_cliente INT NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_cliente, telefono),
    CONSTRAINT fk_tel_cli FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE platillo (
    id_platillo INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(10, 2) NOT NULL,
    CONSTRAINT chk_platillo_precio CHECK (precio > 0)
) ENGINE=InnoDB;

CREATE TABLE asignacion_chef_platillo (
    id_empleado INT NOT NULL,
    id_platillo INT NOT NULL,
    fecha_asignacion DATE NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (id_empleado, id_platillo),
    CONSTRAINT fk_asig_chef FOREIGN KEY (id_empleado)
        REFERENCES chef(id_empleado) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_asig_plat FOREIGN KEY (id_platillo)
        REFERENCES platillo(id_platillo) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_cliente INT NOT NULL,
    id_mesero INT NOT NULL,
    CONSTRAINT fk_pedido_cli FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedido_mes FOREIGN KEY (id_mesero)
        REFERENCES mesero(id_empleado) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE detalle_pedido (
    id_pedido INT NOT NULL,
    id_platillo INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (id_pedido, id_platillo),
    CONSTRAINT chk_det_cant CHECK (cantidad > 0),
    CONSTRAINT chk_det_precio CHECK (precio_unitario > 0),
    CONSTRAINT fk_det_ped FOREIGN KEY (id_pedido)
        REFERENCES pedido(id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_det_plat FOREIGN KEY (id_platillo)
        REFERENCES platillo(id_platillo) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;