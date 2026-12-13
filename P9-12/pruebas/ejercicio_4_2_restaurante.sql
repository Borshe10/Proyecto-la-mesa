
SELECT id_pedido, total_estimado AS total_antes
FROM pedido
ORDER BY id_pedido
LIMIT 1;

DO $$
DECLARE
    v_pedido INT;
    v_platillo INT;
BEGIN
    SELECT id_pedido INTO v_pedido FROM pedido ORDER BY id_pedido LIMIT 1;
    SELECT id_platillo INTO v_platillo FROM platillo ORDER BY id_platillo LIMIT 1;

    IF v_pedido IS NOT NULL AND v_platillo IS NOT NULL THEN
        -- Asegurar que no exista ya ese par (id_pedido, id_platillo) antes de insertar
        DELETE FROM detalle_pedido WHERE id_pedido = v_pedido AND id_platillo = v_platillo;

        INSERT INTO detalle_pedido (id_pedido, id_platillo, cantidad, precio_unitario)
        VALUES (v_pedido, v_platillo, 2, 100.00);
    END IF;
END $$;

SELECT id_pedido, total_estimado AS total_despues_insert
FROM pedido
ORDER BY id_pedido
LIMIT 1;

SELECT COUNT(*) AS auditorias_antes FROM auditoria_precio_platillo;

UPDATE platillo
SET descripcion = descripcion
WHERE id_platillo = (SELECT id_platillo FROM platillo ORDER BY id_platillo LIMIT 1);

SELECT COUNT(*) AS auditorias_tras_cambio_sin_precio FROM auditoria_precio_platillo;

UPDATE platillo
SET precio = precio + 15.00
WHERE id_platillo = (SELECT id_platillo FROM platillo ORDER BY id_platillo LIMIT 1);

SELECT COUNT(*) AS auditorias_tras_cambio_precio FROM auditoria_precio_platillo;

BEGIN;
    INSERT INTO detalle_pedido (id_pedido, id_platillo, cantidad, precio_unitario)
    VALUES (
        (SELECT id_pedido FROM pedido ORDER BY id_pedido LIMIT 1),
        (SELECT id_platillo FROM platillo ORDER BY id_platillo DESC LIMIT 1),
        0,
        50.00
    );
ROLLBACK;