
CREATE OR REPLACE PROCEDURE sp_registrar_pedido_completo(
    IN p_id_cliente INT,
    IN p_id_mesero INT,
    IN p_id_platillo INT,
    IN p_cantidad INT,
    IN p_fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_precio_unitario NUMERIC(10, 2);
    v_nuevo_id_pedido INT;
    v_existe_cliente INT;
    v_existe_mesero INT;
BEGIN
    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE EXCEPTION 'Error de validación: la cantidad (%) debe ser mayor que cero.', p_cantidad;
    END IF;

    SELECT COUNT(*) INTO v_existe_cliente
    FROM cliente
    WHERE id_cliente = p_id_cliente;

    IF v_existe_cliente = 0 THEN
        RAISE EXCEPTION 'Error de validación: el cliente con id_cliente=% no existe.', p_id_cliente;
    END IF;

    SELECT COUNT(*) INTO v_existe_mesero
    FROM mesero
    WHERE id_empleado = p_id_mesero;

    IF v_existe_mesero = 0 THEN
        RAISE EXCEPTION 'Error de validación: el empleado id_mesero=% no está registrado como mesero.', p_id_mesero;
    END IF;

    SELECT precio INTO v_precio_unitario
    FROM platillo
    WHERE id_platillo = p_id_platillo;

    IF NOT FOUND OR v_precio_unitario IS NULL OR v_precio_unitario <= 0 THEN
        RAISE EXCEPTION 'Error de validación: el platillo id_platillo=% no existe o no tiene precio válido.', p_id_platillo;
    END IF;

    INSERT INTO pedido (fecha_hora, id_cliente, id_mesero)
    VALUES (COALESCE(p_fecha_hora, CURRENT_TIMESTAMP), p_id_cliente, p_id_mesero)
    RETURNING id_pedido INTO v_nuevo_id_pedido;

    INSERT INTO detalle_pedido (id_pedido, id_platillo, cantidad, precio_unitario)
    VALUES (v_nuevo_id_pedido, p_id_platillo, p_cantidad, v_precio_unitario);
END;
$$;


CREATE OR REPLACE PROCEDURE sp_asignar_chef_platillo(
    IN p_id_chef INT,
    IN p_id_platillo INT,
    IN p_fecha_asignacion DATE DEFAULT CURRENT_DATE
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_especialidad_actual VARCHAR(100);
    v_nombre_platillo VARCHAR(120);
BEGIN
    SELECT especialidad INTO v_especialidad_actual
    FROM chef
    WHERE id_empleado = p_id_chef;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Error de validación: el empleado id_chef=% no existe en la tabla chef.', p_id_chef;
    END IF;

    SELECT nombre INTO v_nombre_platillo
    FROM platillo
    WHERE id_platillo = p_id_platillo;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Error de validación: el platillo id_platillo=% no existe.', p_id_platillo;
    END IF;

    INSERT INTO asignacion_chef_platillo (id_empleado, id_platillo, fecha_asignacion)
    VALUES (p_id_chef, p_id_platillo, COALESCE(p_fecha_asignacion, CURRENT_DATE))
    ON CONFLICT (id_empleado, id_platillo) DO UPDATE
    SET fecha_asignacion = EXCLUDED.fecha_asignacion;

    IF v_especialidad_actual IS NULL OR BTRIM(v_especialidad_actual) = '' THEN
        UPDATE chef
        SET especialidad = v_nombre_platillo
        WHERE id_empleado = p_id_chef;
    END IF;
END;
$$;