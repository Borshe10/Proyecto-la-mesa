CREATE TABLE empleado (
    id_empleado SERIAL PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    fecha_contratacion DATE NOT NULL,
    rfc VARCHAR(13) NOT NULL UNIQUE
);

CREATE TABLE telefono_empleado (
    id_empleado INT NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_empleado, telefono),
    CONSTRAINT fk_tel_empleado
        FOREIGN KEY (id_empleado) REFERENCES empleado(id_empleado)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE mesero (
    id_empleado INT PRIMARY KEY,
    turno VARCHAR(30) NOT NULL,
    CONSTRAINT fk_mesero_empleado
        FOREIGN KEY (id_empleado) REFERENCES empleado(id_empleado)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE chef (
    id_empleado INT PRIMARY KEY,
    anios_experiencia INT NOT NULL CHECK (anios_experiencia >= 0),
    especialidad VARCHAR(100) NOT NULL,
    CONSTRAINT fk_chef_empleado
        FOREIGN KEY (id_empleado) REFERENCES empleado(id_empleado)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE cliente (
    id_cliente SERIAL PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    correo VARCHAR(120) UNIQUE,
    calle VARCHAR(100) NOT NULL,
    numero VARCHAR(20) NOT NULL,
    colonia VARCHAR(100) NOT NULL
);

CREATE TABLE telefono_cliente (
    id_cliente INT NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_cliente, telefono),
    CONSTRAINT fk_tel_cliente
        FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE platillo (
    id_platillo SERIAL PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    descripcion TEXT,
    precio NUMERIC(10, 2) NOT NULL CHECK (precio >= 0)
);

CREATE TABLE asignacion_chef_platillo (
    id_empleado INT NOT NULL,
    id_platillo INT NOT NULL,
    fecha_asignacion DATE NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (id_empleado, id_platillo),
    CONSTRAINT fk_asig_chef
        FOREIGN KEY (id_empleado) REFERENCES chef(id_empleado)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_asig_platillo
        FOREIGN KEY (id_platillo) REFERENCES platillo(id_platillo)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE pedido (
    id_pedido SERIAL PRIMARY KEY,
    fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_cliente INT NOT NULL,
    id_mesero INT NOT NULL,
    CONSTRAINT fk_pedido_cliente
        FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pedido_mesero
        FOREIGN KEY (id_mesero) REFERENCES mesero(id_empleado)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE detalle_pedido (
    id_pedido INT NOT NULL,
    id_platillo INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(10, 2) NOT NULL CHECK (precio_unitario >= 0),
    PRIMARY KEY (id_pedido, id_platillo),
    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detalle_platillo
        FOREIGN KEY (id_platillo) REFERENCES platillo(id_platillo)
        ON UPDATE CASCADE ON DELETE RESTRICT
);