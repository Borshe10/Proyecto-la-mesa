-- Creación de tablas históricas si no existen
CREATE TABLE IF NOT EXISTS pedido_historico (
    id_pedido INT PRIMARY KEY,
    fecha_hora TIMESTAMP NOT NULL,
    id_cliente INT NOT NULL,
    id_mesero INT NOT NULL,
    fecha_archivado TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS detalle_pedido_historico (
    id_pedido INT NOT NULL,
    id_platillo INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario NUMERIC(10, 2) NOT NULL,
    PRIMARY KEY (id_pedido, id_platillo),
    CONSTRAINT fk_det_hist_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedido_historico(id_pedido)
        ON DELETE CASCADE
);

-- Conteos ANTES de la transacción
SELECT
    (SELECT COUNT(*) FROM pedido) AS pedidos_activos_antes,
    (SELECT COUNT(*) FROM pedido_historico) AS pedidos_hist_antes,
    (SELECT COUNT(*) FROM detalle_pedido) AS detalles_activos_antes,
    (SELECT COUNT(*) FROM detalle_pedido_historico) AS detalles_hist_antes;

BEGIN;

-- 1. INSERT desde consulta: copiar pedidos antiguos al histórico
INSERT INTO pedido_historico (id_pedido, fecha_hora, id_cliente, id_mesero)
SELECT id_pedido, fecha_hora, id_cliente, id_mesero
FROM pedido
WHERE fecha_hora < TIMESTAMP '2026-05-01 00:00:00';

-- 2. INSERT desde consulta: copiar sus renglones de detalle asociados
INSERT INTO detalle_pedido_historico (id_pedido, id_platillo, cantidad, precio_unitario)
SELECT d.id_pedido, d.id_platillo, d.cantidad, d.precio_unitario
FROM detalle_pedido d
WHERE d.id_pedido IN (
    SELECT id_pedido FROM pedido WHERE fecha_hora < TIMESTAMP '2026-05-01 00:00:00'
);

-- 3. UPDATE con subconsulta: marcar en el correo o nota de auditoría a clientes con pedidos archivados
-- (Ejemplo seguro: actualizar precio_unitario de ajuste/auditoría o crear columna estado_cliente)
ALTER TABLE cliente ADD COLUMN IF NOT EXISTS estatus_historial VARCHAR(30) DEFAULT 'Activo';

UPDATE cliente
SET estatus_historial = 'Con Histórico Archivado'
WHERE id_cliente IN (
    SELECT DISTINCT id_cliente
    FROM pedido_historico
);

-- 4. DELETE con subconsulta: eliminar de la tabla operativa los detalles y pedidos ya archivados
DELETE FROM detalle_pedido
WHERE id_pedido IN (
    SELECT id_pedido FROM pedido_historico
);

DELETE FROM pedido
WHERE id_pedido IN (
    SELECT id_pedido FROM pedido_historico
);

COMMIT;

-- Conteos DESPUÉS de la transacción (la suma activos + históricos debe ser idéntica al total inicial)
SELECT
    (SELECT COUNT(*) FROM pedido) AS pedidos_activos_despues,
    (SELECT COUNT(*) FROM pedido_historico) AS pedidos_hist_despues,
    (SELECT COUNT(*) FROM pedido) + (SELECT COUNT(*) FROM pedido_historico) AS total_pedidos_conservados,
    (SELECT COUNT(*) FROM detalle_pedido) + (SELECT COUNT(*) FROM detalle_pedido_historico) AS total_detalles_conservados;