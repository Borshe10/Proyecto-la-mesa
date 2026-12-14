#!/usr/bin/env bash
set -euo pipefail

export MSYS_NO_PATHCONV=1

DB_SERVICE="${DB_SERVICE:-db}"
DB_USER="${DB_USER:-postgres}"
DB_NAME="${DB_NAME:-restaurante}"

psql_exec() {
  docker compose exec -T "$DB_SERVICE" psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$1"
}

echo "=== [1/4] Recreating database '$DB_NAME' from scratch ==="
docker compose exec -T "$DB_SERVICE" psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d postgres <<SQL
DROP DATABASE IF EXISTS ${DB_NAME};
CREATE DATABASE ${DB_NAME};
SQL

for mig in migraciones/*.sql; do
  [ -e "$mig" ] || continue
  echo "Applying migration: $mig"
  psql_exec "$DB_NAME" < "$mig" >/dev/null
done

echo "=== [2/4] Running Part 3 queries in order ==="
declare -A PREGUNTAS=(
  ["01-proyeccion.sql"]="Proyeccion y ordenamiento de platillos y pedidos"
  ["02-joins.sql"]="Reuniones internas y externas sobre pedidos, clientes y personal"
  ["03-agregacion.sql"]="Agregaciones y filtros de grupo con GROUP BY y HAVING"
  ["04-subconsultas.sql"]="Subconsultas escalares, en WHERE/FROM y correlacionadas"
  ["05-conjuntos-y-ventanas.sql"]="Operaciones de conjuntos y funciones de ventana"
)

for q in consultas/0*.sql; do
  [ -e "$q" ] || continue
  base_name="$(basename "$q")"
  echo ""
  echo "--- Query: $base_name | Question: ${PREGUNTAS[$base_name]:-Consulta del dominio} ---"
  psql_exec "$DB_NAME" < "$q"
done

 if [ -f "consultas_21_40_universidad_avanzada.sql" ]; then
  echo ""
  echo "--- Questionnaire 21-40 (universidad_avanzada) ---"
  psql_exec "universidad_avanzada" < "consultas_21_40_universidad_avanzada.sql"
fi

echo "=== [3/4] Running Part 4 tests (strict failure check) ==="
for test_file in pruebas/ejercicio_4_*.sql; do
  [ -e "$test_file" ] || continue
  echo "Running test: $test_file"
  # Para pruebas intencionalmente negativas (como cantidad <= 0 o permiso denegado),
  # encapsula el caso esperado en un bloque DO con EXCEPTION en el archivo .sql
  # para que ON_ERROR_STOP=1 detecte cualquier fallo real o comportamiento inesperado.
  psql_exec "$DB_NAME" < "$test_file"
done

echo "=== [4/4] All checks completed successfully ==="