# Experimento de Rendimiento e Índices con 100,000 Filas

## 1. Configuración del Experimento
- **Tabla de prueba:** `pedido_benchmark` con **100,000 registros** sintéticos generados con `generate_series` 
- **Herramienta de medición:** `EXPLAIN (ANALYZE, BUFFERS)` tras actualizar estadísticas con `ANALYZE`.
- **Índices evaluados:**
  - `idx_bench_id_cliente` (B-Tree sobre `id_cliente`)
  - `idx_bench_fecha_hora` (B-Tree sobre `fecha_hora`)

---

## Comparación de Resultados (`EXPLAIN ANALYZE`)

### Consulta A: Búsqueda puntual por cliente (`WHERE id_cliente = 1234`, devuelve 20 filas)

| Métrica | Antes del Índice | Después del Índice | Mejora / Variación |
| :--- | :--- | :--- | :--- |
| **Plan de ejecución** | `Seq Scan on pedido_benchmark` | `Bitmap Heap Scan` + `Bitmap Index Scan` (`idx_bench_id_cliente`) | Cambia de barrido completo a búsqueda indexada |
| **Costo estimado (`cost`)** | `0.00..1986.00` | `4.45..74.81` | **-96.2%** en costo estimado |
| **Filas descartadas por filtro** | `99,980` (`Rows Removed by Filter`) | `0` | Elimina el filtrado secuencial inútil |
| **Bloques leídos (`Buffers`)** | `736` (`shared hit=736`) | `22` (`shared hit=20, read=2`) | **-97.0%** en lecturas de páginas de 8 KB |
| **Tiempo de ejecución** | `4.811 ms` | `0.201 ms` | **23.9x más rápido** (-95.8% de tiempo) |

---

### Consulta B: Agregación por rango de fechas (`BETWEEN '2025-02-10' AND '2025-02-12 23:59:59'`, procesa 4,320 filas)

| Métrica | Antes del Índice | Después del Índice | Mejora / Variación |
| :--- | :--- | :--- | :--- |
| **Plan de ejecución** | `Seq Scan on pedido_benchmark` | `Index Scan using idx_bench_fecha_hora` | Acceso ordenado directo al rango temporal |
| **Costo estimado (`cost`)** | `0.00..2236.00` (scan) / `2257.66` (total) | `0.29..175.33` (scan) / `197.10` (total) | **-91.3%** en costo estimado |
| **Filas descartadas por filtro** | `95,680` (`Rows Removed by Filter`) | `0` | Solo lee las 4,320 filas del intervalo |
| **Bloques leídos (`Buffers`)** | `736` (`shared hit=736`) | `47` (`shared hit=33, read=14`) | **-93.6%** en lecturas de páginas |
| **Tiempo de ejecución** | `4.586 ms` | `1.024 ms` | **4.5x más rápido** (-77.7% de tiempo) |

---

## Impacto en Almacenamiento

| Concepto | Tamaño | Proporción |
| :--- | :--- | :--- |
| **Datos de la tabla (`pedido_benchmark`)** | `5,888 kB` (~5.75 MB) | 53.1% |
| **Índices (`PK` + 2 índices B-Tree)** | `5,192 kB` (~5.07 MB) | 46.9% |
| **Tamaño total en disco** | `11 MB` | 100% |

---

## Conclusiones 
En la **Consulta A**, el índice redujo el tiempo de `4.811 ms` a `0.201 ms`  y bajó los bloques leídos de `736` a `22`. En la **Consulta B**, también mejoró `4.586 ms` a `1.024 ms`, aunque al recuperar más páginas el ahorro relativo es menor que en búsquedas puntuales.
Para `id_cliente = 1234`, PostgreSQL eligió `Bitmap Index Scan` + `Bitmap Heap Scan` para ordenar los accesos a las 20 páginas exactas del heap; para el rango continuo de `fecha_hora`, eligió `Index Scan` aprovechando la correlación física de inserción cronológica.
Los índices casi duplicaron el espacio ocupado, demostrando por qué deben crearse únicamente sobre columnas consultadas frecuentemente en cláusulas `WHERE`, `JOIN` u `ORDER BY`.