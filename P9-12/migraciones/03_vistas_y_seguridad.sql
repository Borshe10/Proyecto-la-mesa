-- ============================================================================
-- EJERCICIO 2.2: VISTAS (REPORTE, SEGURIDAD Y ACTUALIZABLE)
-- ============================================================================

-- 1. VISTA DE REPORTE (Une 6 tablas para ocultar complejidad de JOINs y agregaciones)
CREATE OR REPLACE VIEW v_reporte_pedidos AS
SELECT
    p.id_pedido,
    p.fecha_hora,
    c.nombre AS cliente,
    e.nombre AS mesero,
    m.turno AS turno_mesero,
    COUNT(dp.id_platillo) AS tipos_platillos,
    SUM(dp.cantidad) AS total_piezas,
    SUM(dp.cantidad * dp.precio_unitario) AS total_pagar
FROM pedido p
JOIN cliente c ON p.id_cliente = c.id_cliente
JOIN mesero m ON p.id_mesero = m.id_empleado
JOIN empleado e ON m.id_empleado = e.id_empleado
JOIN detalle_pedido dp ON p.id_pedido = dp.id_pedido
JOIN platillo pl ON dp.id_platillo = pl.id_platillo
GROUP BY p.id_pedido, p.fecha_hora, c.nombre, e.nombre, m.turno;

-- 2. VISTA DE SEGURIDAD (Omite la columna sensible 'rfc' de EMPLEADO)
CREATE OR REPLACE VIEW v_empleados_publico AS
SELECT
    id_empleado,
    nombre,
    fecha_contratacion
FROM empleado;

-- Configuración del rol de consulta (Práctica 4)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_consulta') THEN
        CREATE ROLE rol_consulta NOLOGIN;
    END IF;
END
$$;

GRANT CONNECT ON DATABASE restaurante TO rol_consulta;
GRANT USAGE ON SCHEMA public TO rol_consulta;
REVOKE ALL ON empleado FROM rol_consulta;
GRANT SELECT ON v_empleados_publico TO rol_consulta;

-- 3. VISTA ACTUALIZABLE (1 tabla base, sin agregaciones ni JOINs -> admite UPDATE)
CREATE OR REPLACE VIEW v_platillos_carta AS
SELECT
    id_platillo,
    nombre,
    descripcion,
    precio
FROM platillo
WHERE precio > 0;