#!/usr/bin/env python3
import os
import psycopg
from datetime import date, datetime
from decimal import Decimal

DB_HOST = os.getenv("PGHOST", "localhost")
DB_PORT = os.getenv("PGPORT", "5432")
DB_NAME = os.getenv("PGDATABASE", "restaurante")
DB_USER = os.getenv("PGUSER", "postgres")
DB_PASS = os.getenv("PGPASSWORD", "postgres_prueba_2026")
OUTPUT_FILE = os.getenv("RELAX_OUTPUT", "relax/grupo.txt")


def format_relax_val(val):
    if val is None:
        return "null"
    if isinstance(val, (int, float, Decimal)):
        return str(val)
    if isinstance(val, datetime):
        return f"'{val.strftime('%Y-%m-%d %H:%M:%S')}'"
    if isinstance(val, date):
        return f"'{val.strftime('%Y-%m-%d')}'"
    escaped = str(val).replace("'", "\\'")
    return f"'{escaped}'"


def fetch_table(cur, query, params=None):
    cur.execute(query, params or ())
    cols = [desc[0] for desc in cur.description]
    rows = cur.fetchall()
    return cols, rows


def main():
    conn = psycopg.connect(
        host=DB_HOST, port=DB_PORT, dbname=DB_NAME, user=DB_USER, password=DB_PASS
    )
    cur = conn.cursor()

    tables = {}

    # 1. Muestrear explícitamente 10 meseros y 10 chefs para garantizar representación en ambas subclases
    tables["mesero"] = fetch_table(
        cur, "SELECT id_empleado, turno FROM mesero ORDER BY id_empleado LIMIT 10;"
    )
    mesero_ids = [r[0] for r in tables["mesero"][1]] or [-1]

    tables["chef"] = fetch_table(
        cur, "SELECT id_empleado, anios_experiencia, especialidad FROM chef ORDER BY id_empleado LIMIT 10;"
    )
    chef_ids = [r[0] for r in tables["chef"][1]] or [-1]

    # La superclase EMPLEADO contiene exactamente los 20 empleados seleccionados (10 meseros + 10 chefs)
    emp_ids = sorted(set(mesero_ids + chef_ids))
    tables["empleado"] = fetch_table(
        cur,
        "SELECT id_empleado, nombre, fecha_contratacion, rfc FROM empleado WHERE id_empleado = ANY(%s) ORDER BY id_empleado;",
        (emp_ids,),
    )

    tables["cliente"] = fetch_table(
        cur, "SELECT id_cliente, nombre, correo, calle, numero, colonia FROM cliente ORDER BY id_cliente LIMIT 20;"
    )
    cli_ids = [r[0] for r in tables["cliente"][1]] or [-1]

    tables["platillo"] = fetch_table(
        cur, "SELECT id_platillo, nombre, descripcion, precio FROM platillo ORDER BY id_platillo LIMIT 20;"
    )
    plat_ids = [r[0] for r in tables["platillo"][1]] or [-1]

    # 2. Tablas multivaluadas filtradas por los padres muestreados
    tables["telefono_empleado"] = fetch_table(
        cur, "SELECT id_empleado, telefono FROM telefono_empleado WHERE id_empleado = ANY(%s) LIMIT 25;", (emp_ids,)
    )
    tables["telefono_cliente"] = fetch_table(
        cur, "SELECT id_cliente, telefono FROM telefono_cliente WHERE id_cliente = ANY(%s) LIMIT 25;", (cli_ids,)
    )

    # 3. Relaciones y transacciones referencialmente íntegras
    tables["asignacion_chef_platillo"] = fetch_table(
        cur,
        """SELECT id_empleado, id_platillo, fecha_asignacion
           FROM asignacion_chef_platillo
           WHERE id_empleado = ANY(%s) AND id_platillo = ANY(%s)
           LIMIT 25;""",
        (chef_ids, plat_ids),
    )

    tables["pedido"] = fetch_table(
        cur,
        """SELECT id_pedido, fecha_hora, id_cliente, id_mesero
           FROM pedido
           WHERE id_cliente = ANY(%s) AND id_mesero = ANY(%s)
           ORDER BY id_pedido LIMIT 20;""",
        (cli_ids, mesero_ids),
    )
    ped_ids = [r[0] for r in tables["pedido"][1]] or [-1]

    tables["detalle_pedido"] = fetch_table(
        cur,
        """SELECT id_pedido, id_platillo, cantidad, precio_unitario
           FROM detalle_pedido
           WHERE id_pedido = ANY(%s) AND id_platillo = ANY(%s)
           LIMIT 30;""",
        (ped_ids, plat_ids),
    )

    os.makedirs(os.path.dirname(OUTPUT_FILE), exist_ok=True)
    with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
        f.write("group: Restaurante_Normalizado\n")
        f.write("description: Muestra referencialmente integra exportada desde PostgreSQL\n\n")
        for tbl_name, (cols, rows) in tables.items():
            header = ", ".join(cols)
            f.write(f"{tbl_name} = {{\n  {header}\n")
            for row in rows:
                vals = ", ".join(format_relax_val(v) for v in row)
                f.write(f"  {vals}\n")
            f.write("}\n\n")

    cur.close()
    conn.close()
    print(f"Grupo de RelaX generado correctamente en {OUTPUT_FILE}")


if __name__ == "__main__":
    main()