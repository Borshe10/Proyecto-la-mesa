-- ============================================================================
-- PRUEBAS EJERCICIO 4.4: DEMOSTRACIÓN DE PERMISOS CON ROL DE APLICACIÓN
-- ============================================================================

-- Asegurar que el usuario actual pueda asumir el rol para la prueba
GRANT rol_app_restaurante TO CURRENT_USER;

-- A. Intentar escritura directa en la tabla 'pedido' (debe ser rechazada)
BEGIN;
    SET LOCAL ROLE rol_app_restaurante;
    INSERT INTO pedido (fecha_hora, id_cliente, id_mesero)
    VALUES (TIMESTAMP '2026-12-12 19:00:00', 1, 1);
COMMIT;
ROLLBACK;

-- B. Llamar al procedimiento almacenado (debe tener éxito)
BEGIN;
    SET LOCAL ROLE rol_app_restaurante;
    CALL sp_registrar_pedido_completo(1, 1, 1, 1, TIMESTAMP '2026-12-12 19:05:00');
COMMIT;

-- Verificar que el pedido quedó registrado
SELECT COUNT(*) AS pedidos_tras_call FROM pedido;