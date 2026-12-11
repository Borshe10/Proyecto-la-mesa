BEGIN;

-- 1. Crear tabla para teléfonos multivaluados de EMPLEADO (cumple 1FN/BCNF)
CREATE TABLE IF NOT EXISTS telefono_empleado (
    id_empleado INT NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_empleado, telefono),
    CONSTRAINT fk_tel_empleado
        FOREIGN KEY (id_empleado) REFERENCES empleado(id_empleado)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- 2. Migrar datos existentes de teléfonos de EMPLEADO antes de borrar la columna
INSERT INTO telefono_empleado (id_empleado, telefono)
SELECT id_empleado, telefono
FROM empleado
WHERE telefono IS NOT NULL AND TRIM(telefono) <> ''
ON CONFLICT DO NOTHING;

-- 3. Migrar teléfonos residuales en CLIENTE hacia TELEFONO_CLIENTE (si existieran)
INSERT INTO telefono_cliente (id_cliente, telefono)
SELECT id_cliente, telefono
FROM cliente
WHERE telefono IS NOT NULL AND TRIM(telefono) <> ''
ON CONFLICT DO NOTHING;

-- 4. Corregir columna en CHEF (Row 3 -> especialidad)
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'chef' AND column_name = 'row 3'
    ) THEN
        ALTER TABLE chef RENAME COLUMN "row 3" TO especialidad;
    ELSIF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'chef' AND column_name = 'especialidad'
    ) THEN
        ALTER TABLE chef ADD COLUMN especialidad VARCHAR(100);
    END IF;
END $$;

-- 5. Eliminar columnas multivaluadas duplicadas y atributos derivados/transitivos
ALTER TABLE empleado DROP COLUMN IF EXISTS telefono;
ALTER TABLE cliente DROP COLUMN IF EXISTS telefono;
ALTER TABLE platillo DROP COLUMN IF EXISTS id_empleado;
ALTER TABLE detalle_pedido DROP COLUMN IF EXISTS subtotal;
ALTER TABLE pedido DROP COLUMN IF EXISTS total;

-- 6. (Opcional recomendado) Vista para consultar subtotales y totales sin romper 3FN/BCNF
CREATE OR REPLACE VIEW vw_detalle_pedido_calculado AS
SELECT
    id_pedido,
    id_platillo,
    cantidad,
    precio_unitario,
    (cantidad * precio_unitario) AS subtotal
FROM detalle_pedido;

CREATE OR REPLACE VIEW vw_pedido_totales AS
SELECT
    p.id_pedido,
    p.fecha_hora,
    p.id_cliente,
    p.id_mesero,
    COALESCE(SUM(d.cantidad * d.precio_unitario), 0) AS total
FROM pedido p
LEFT JOIN detalle_pedido d ON p.id_pedido = d.id_pedido
GROUP BY p.id_pedido, p.fecha_hora, p.id_cliente, p.id_mesero;

COMMIT;