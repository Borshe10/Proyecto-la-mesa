# Practica 6,7 y 8 de la materia de Bases de Datos

- Miguel Angel Alvarez Hernandez 
- Ari Sebastian Eugenio Arredondo

Grupo 3CV4 
Ingenieria en sistemas computacionales


## Quick Start

Clone the repository and run the entire pipeline (PostgreSQL 17 initialization, BCNF schema migration, dataset seeding, all 13 relational algebra queries in SQL, and automatic RelaX group regeneration) with a single command:

```bash
docker compose up --build --abort-on-container-exit
```

### Expected Output

When you run the command above on a clean machine, you will see:
1. **`db-1` (PostgreSQL 17):** Initializes the database `restaurante` and automatically executes the numbered SQL scripts inside `migraciones/` in alphabetical order.
2. **`runner-1` (Python 3.12):**
   * Generates the 10 normalized CSV datasets (`Generador.py`) and loads them into PostgreSQL via `COPY` (`Poblador.py`), printing a summary table with row counts, execution time in milliseconds, and a `COPY` vs. row-by-row `INSERT` benchmark.
   * Executes all **13 Relational Algebra queries** from Part 2 in order, printing for each query: the domain question, the relational algebra expression, the resulting rows, and the row count.
   * Regenerates `relax/grupo.txt` with a referentially intact sample (10–25 rows per table) ready to be pasted into the RelaX Group Editor.
   * Exits cleanly with code `0` (`runner-1 exited with code 0`).

To stop and remove containers while preserving the database volume (`pgdata_restaurante`):
```bash
docker compose down
```

---
