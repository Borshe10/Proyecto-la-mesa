-- ============================================================================
-- PRUEBAS EJERCICIO 4.3: LLAMADA EXITOSA Y LLAMADA RECHAZADA
-- ============================================================================

-- 1. Conteos INICIALES
SELECT '1_INICIAL' AS etapa, 'pedido' AS tabla, COUNT(*) AS total FROM pedido
UNION ALL
SELECT '1_INICIAL', 'detalle_pedido', COUNT(*) FROM detalle_pedido;

-- 2. LLAMADA EXITOSA (usa valores válidos existentes)
CALL sp_registrar_pedido_completo(1, 1, 1, 2, TIMESTAMP '2026-12-12 18:00:00');

SELECT '2_TRAS_LLAMADA_EXITOSA' AS etapa, 'pedido' AS tabla, COUNT(*) AS total FROM pedido
UNION ALL
SELECT '2_TRAS_LLAMADA_EXITOSA', 'detalle_pedido', COUNT(*) FROM detalle_pedido;

-- 3. LLAMADA RECHAZADA (IDs válidos, pero cantidad = -3 inválida: debe fallar y revertir)
BEGIN;
    CALL sp_registrar_pedido_completo(1, 1, 1, -3, TIMESTAMP '2026-12-12 18:05:00');
COMMIT;
-- Si el comando anterior falló dentro del bloque BEGIN, cerramos/limpiamos la transacción abortada:
ROLLBACK;

SELECT '3_TRAS_LLAMADA_RECHAZADA' AS etapa, 'pedido' AS tabla, COUNT(*) AS total FROM pedido
UNION ALL
SELECT '3_TRAS_LLAMADA_RECHAZADA', 'detalle_pedido', COUNT(*) FROM detalle_pedido;