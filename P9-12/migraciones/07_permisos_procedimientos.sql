-- ============================================================================
-- EJERCICIO 4.4: SECURITY DEFINER, REVOCACIÓN DE ESCRITURA DIRECTA Y EXECUTE
-- ============================================================================

-- 1. Asegurar que el procedimiento corra con privilegios del dueño (SECURITY DEFINER)
ALTER PROCEDURE sp_registrar_pedido_completo(INT, INT, INT, INT, TIMESTAMP)
    SECURITY DEFINER
    SET search_path = public;

-- Asegurar que el rol de aplicación exista (si ya existe en tu BD, no fallará con DO)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_app_restaurante') THEN
        CREATE ROLE rol_app_restaurante NOLOGIN;
    END IF;
END $$;

-- 2. Retirar escritura directa (INSERT, UPDATE, DELETE) sobre pedido y detalle_pedido
REVOKE INSERT, UPDATE, DELETE ON TABLE pedido, detalle_pedido FROM rol_app_restaurante;

-- Asegurar uso del esquema y lectura si aplica
GRANT USAGE ON SCHEMA public TO rol_app_restaurante;

-- 3. Otorgar EXECUTE sobre el procedimiento almacenado
GRANT EXECUTE ON PROCEDURE sp_registrar_pedido_completo(INT, INT, INT, INT, TIMESTAMP)
    TO rol_app_restaurante;