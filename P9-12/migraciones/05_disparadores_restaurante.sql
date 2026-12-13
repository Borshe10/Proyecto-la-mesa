
CREATE OR REPLACE FUNCTION fn_validar_detalle_pedido_before()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.cantidad IS NULL OR NEW.cantidad <= 0 THEN
        RAISE EXCEPTION 'Regla de negocio rechazada: la cantidad del platillo (%) debe ser mayor a 0.', NEW.cantidad;
    END IF;

    IF NEW.precio_unitario IS NULL OR NEW.precio_unitario <= 0 THEN
        RAISE EXCEPTION 'Regla de negocio rechazada: el precio unitario (%) debe ser mayor a 0.', NEW.precio_unitario;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validar_detalle_pedido_before
BEFORE INSERT OR UPDATE ON detalle_pedido
FOR EACH ROW
EXECUTE FUNCTION fn_validar_detalle_pedido_before();



CREATE TABLE IF NOT EXISTS auditoria_precio_platillo (
    id_auditoria SERIAL PRIMARY KEY,
    id_platillo INT NOT NULL,
    precio_anterior NUMERIC(10, 2) NOT NULL,
    precio_nuevo NUMERIC(10, 2) NOT NULL,
    usuario_bd VARCHAR(100) NOT NULL DEFAULT CURRENT_USER,
    fecha_cambio TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION fn_auditar_cambio_precio_platillo()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.precio IS DISTINCT FROM OLD.precio THEN
        INSERT INTO auditoria_precio_platillo (
            id_platillo,
            precio_anterior,
            precio_nuevo,
            usuario_bd,
            fecha_cambio
        )
        VALUES (
            OLD.id_platillo,
            OLD.precio,
            NEW.precio,
            CURRENT_USER,
            CURRENT_TIMESTAMP
        );
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_auditar_cambio_precio_platillo
AFTER UPDATE OF precio ON platillo
FOR EACH ROW
EXECUTE FUNCTION fn_auditar_cambio_precio_platillo();



ALTER TABLE pedido
ADD COLUMN IF NOT EXISTS total_estimado NUMERIC(12, 2) NOT NULL DEFAULT 0.00;

CREATE OR REPLACE FUNCTION fn_mantener_total_pedido()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_pedido INT;
BEGIN
    v_id_pedido := COALESCE(NEW.id_pedido, OLD.id_pedido);

    UPDATE pedido p
    SET total_estimado = COALESCE((
        SELECT SUM(dp.cantidad * dp.precio_unitario)
        FROM detalle_pedido dp
        WHERE dp.id_pedido = v_id_pedido
    ), 0.00)
    WHERE p.id_pedido = v_id_pedido;

    RETURN COALESCE(NEW, OLD);
END;
$$;

CREATE TRIGGER trg_mantener_total_pedido
AFTER INSERT OR UPDATE OR DELETE ON detalle_pedido
FOR EACH ROW
EXECUTE FUNCTION fn_mantener_total_pedido();