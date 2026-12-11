#!/usr/bin/env bash
set -e

export MSYS_NO_PATHCONV=1

echo "=== 1. Eliminando y recreando la base de datos desde cero ==="
docker compose exec -T db psql -U postgres -d postgres -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = 'restaurante' AND pid <> pg_backend_pid();"
docker compose exec -T db psql -U postgres -d postgres -c "DROP DATABASE IF EXISTS restaurante;"
docker compose exec -T db psql -U postgres -d postgres -c "CREATE DATABASE restaurante WITH ENCODING='UTF8' LC_COLLATE='C' LC_CTYPE='C' TEMPLATE=template0;"

echo "=== 2. Ejecutando migraciones en orden ==="
docker compose exec -T db psql -U postgres -d restaurante -f /docker-entrypoint-initdb.d/01_esquema_inicial.sql
docker compose exec -T db psql -U postgres -d restaurante -f /docker-entrypoint-initdb.d/02_normalizacion_bcnf.sql
docker compose exec -T db psql -U postgres -d restaurante -f /docker-entrypoint-initdb.d/03_vistas_y_seguridad.sql

echo "=== 3. Poblando las 10 tablas con Poblador.py ==="
docker compose run --rm --no-deps runner python Generador.py
docker compose run --rm --no-deps runner python Poblador.py

echo "=== 4. Conteo final de renglones por tabla ==="
docker compose exec -T db psql -U postgres -d restaurante -c "
SELECT 'empleado' AS tabla, COUNT(*) AS renglones FROM empleado
UNION ALL SELECT 'telefono_empleado', COUNT(*) FROM telefono_empleado
UNION ALL SELECT 'mesero', COUNT(*) FROM mesero
UNION ALL SELECT 'chef', COUNT(*) FROM chef
UNION ALL SELECT 'cliente', COUNT(*) FROM cliente
UNION ALL SELECT 'telefono_cliente', COUNT(*) FROM telefono_cliente
UNION ALL SELECT 'platillo', COUNT(*) FROM platillo
UNION ALL SELECT 'asignacion_chef_platillo', COUNT(*) FROM asignacion_chef_platillo
UNION ALL SELECT 'pedido', COUNT(*) FROM pedido
UNION ALL SELECT 'detalle_pedido', COUNT(*) FROM detalle_pedido
ORDER BY tabla;
"