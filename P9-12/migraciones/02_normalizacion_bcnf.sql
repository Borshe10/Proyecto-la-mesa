-- Migración a BCNF: elimina multivaluados (1FN) y dependencias transitivas por subclases (3FN/BCNF)

-- 1. Tablas multivaluadas de teléfonos
CREATE TABLE telefono_empleado (
    id_empleado INT NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_empleado, telefono),
    CONSTRAINT fk_tel_emp FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE telefono_cliente (
    id_cliente INT NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_cliente, telefono),
    CONSTRAINT fk_tel_cli FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 2. Subclases especializadas (MESERO y CHEF)
CREATE TABLE mesero (
    id_empleado INT PRIMARY KEY,
    turno VARCHAR(20) NOT NULL CHECK (turno IN ('Matutino', 'Vespertino', 'Mixto')),
    CONSTRAINT fk_mesero_emp FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE chef (
    id_empleado INT PRIMARY KEY,
    anios_experiencia INT NOT NULL CHECK (anios_experiencia >= 0),
    especialidad VARCHAR(60) NOT NULL,
    CONSTRAINT fk_chef_emp FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 3. Migrar datos existentes si hubiera antes de eliminar columnas redundantes
INSERT INTO mesero (id_empleado, turno)
SELECT id_empleado, COALESCE(turno, 'Matutino')
FROM empleado WHERE tipo_empleado = 'Mesero';

INSERT INTO chef (id_empleado, anios_experiencia, especialidad)
SELECT id_empleado, COALESCE(anios_experiencia, 0), COALESCE(especialidad, 'General')
FROM empleado WHERE tipo_empleado = 'Chef';

-- 4. Redirigir llaves foráneas hacia las subclases específicas
ALTER TABLE pedido DROP CONSTRAINT IF EXISTS pedido_id_mesero_fkey;
ALTER TABLE pedido
    ADD CONSTRAINT fk_pedido_mesero FOREIGN KEY (id_mesero)
    REFERENCES mesero(id_empleado) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE asignacion_chef_platillo DROP CONSTRAINT IF EXISTS asignacion_chef_platillo_id_empleado_fkey;
ALTER TABLE asignacion_chef_platillo
    ADD CONSTRAINT fk_asig_chef FOREIGN KEY (id_empleado)
    REFERENCES chef(id_empleado) ON DELETE CASCADE ON UPDATE CASCADE;

-- 5. Eliminar columnas desnormalizadas de EMPLEADO y CLIENTE
ALTER TABLE empleado
    DROP COLUMN IF EXISTS telefonos,
    DROP COLUMN IF EXISTS tipo_empleado,
    DROP COLUMN IF EXISTS turno,
    DROP COLUMN IF EXISTS anios_experiencia,
    DROP COLUMN IF EXISTS especialidad;

ALTER TABLE cliente
    DROP COLUMN IF EXISTS telefonos;