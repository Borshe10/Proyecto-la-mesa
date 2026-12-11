#!/usr/bin/env python3
import os
import subprocess
import sys
from Poblador import obtener_conexion

CONSULTAS = [
    (
        "1.1 Selección y Proyección: Platillos con precio mayor a $150.00",
        "pi nombre, precio (sigma precio > 150 (platillo))",
        "SELECT DISTINCT nombre, precio FROM platillo WHERE precio > 150 LIMIT 10;",
    ),
    (
        "1.2 Selección y Proyección: Clientes de la colonia 'Roma Norte'",
        "pi nombre, correo (sigma colonia = 'Roma Norte' (cliente))",
        "SELECT DISTINCT nombre, correo FROM cliente WHERE colonia = 'Roma Norte' LIMIT 10;",
    ),
    (
        "1.3 Selección y Proyección: Meseros del turno 'Vespertino'",
        "pi id_empleado (sigma turno = 'Vespertino' (mesero))",
        "SELECT DISTINCT id_empleado FROM mesero WHERE turno = 'Vespertino';",
    ),
    (
        "2.1 Unión: Empleados activos (meseros o chefs con platillo asignado)",
        "(pi id_empleado (mesero)) union (pi id_empleado (asignacion_chef_platillo))",
        "SELECT id_empleado FROM mesero UNION SELECT id_empleado FROM asignacion_chef_platillo ORDER BY id_empleado;",
    ),
    (
        "2.2 Diferencia: Platillos que nunca han sido pedidos",
        "(pi id_platillo (platillo)) - (pi id_platillo (detalle_pedido))",
        "SELECT id_platillo FROM platillo EXCEPT SELECT id_platillo FROM detalle_pedido ORDER BY id_platillo;",
    ),
    (
        "2.3 Intersección: Clientes con pedido y con teléfono registrado",
        "(pi id_cliente (pedido)) intersect (pi id_cliente (telefono_cliente))",
        "SELECT id_cliente FROM pedido INTERSECT SELECT id_cliente FROM telefono_cliente ORDER BY id_cliente LIMIT 10;",
    ),
    (
        "3.1 Producto Cartesiano: Combinación teórica mesero x platillo",
        "(pi id_empleado, turno (mesero)) cross join (pi id_platillo, nombre (platillo))",
        "SELECT m.id_empleado, m.turno, p.id_platillo, p.nombre FROM mesero m CROSS JOIN platillo p LIMIT 10;",
    ),
    (
        "4.1 Reunión Natural: Nombre, RFC y especialidad de cada chef",
        "pi empleado.nombre, empleado.rfc, chef.especialidad (empleado natural join chef)",
        "SELECT DISTINCT e.nombre, e.rfc, c.especialidad FROM empleado e NATURAL JOIN chef c;",
    ),
    (
        "4.2 Reunión Theta: Ventas con precio unitario distinto al precio actual",
        "detalle_pedido join (id_platillo=id_platillo and precio_unitario!=precio) platillo",
        """SELECT DISTINCT d.id_pedido, p.nombre, d.precio_unitario, p.precio
           FROM detalle_pedido d JOIN platillo p
             ON d.id_platillo = p.id_platillo AND d.precio_unitario <> p.precio LIMIT 10;""",
    ),
    (
        "4.3 Reunión Externa Izquierda: Todos los clientes y sus pedidos (incluyendo sin pedidos)",
        "pi cliente.id_cliente, cliente.nombre, pedido.id_pedido (cliente left outer join pedido)",
        "SELECT DISTINCT c.id_cliente, c.nombre, p.id_pedido FROM cliente c LEFT JOIN pedido p ON c.id_cliente = p.id_cliente ORDER BY c.id_cliente LIMIT 15;",
    ),
    (
        "5.1 Agrupación y Agregación: Total de pedidos atendidos por mesero",
        "gamma id_mesero; count(id_pedido)->total_pedidos (pedido)",
        "SELECT id_mesero, COUNT(id_pedido) AS total_pedidos FROM pedido GROUP BY id_mesero ORDER BY id_mesero;",
    ),
    (
        "5.2 Agrupación y Agregación: Unidades vendidas y precio máximo por platillo",
        "gamma id_platillo; sum(cantidad)->unidades, max(precio_unitario)->precio_max (detalle_pedido)",
        "SELECT id_platillo, SUM(cantidad) AS unidades, MAX(precio_unitario) AS precio_max FROM detalle_pedido GROUP BY id_platillo ORDER BY id_platillo LIMIT 10;",
    ),
    (
        "6.1 División: Chefs asignados a TODOS los platillos con precio > 675",
        "(pi id_empleado, id_platillo (asignacion_chef_platillo)) / (pi id_platillo (sigma precio > 675 (platillo)))",
        """SELECT DISTINCT a1.id_empleado FROM asignacion_chef_platillo a1
           WHERE NOT EXISTS (
               SELECT p.id_platillo FROM platillo p WHERE p.precio > 675
               AND NOT EXISTS (
                   SELECT 1 FROM asignacion_chef_platillo a2
                   WHERE a2.id_empleado = a1.id_empleado AND a2.id_platillo = p.id_platillo
               )
           );""",
    ),
]


def main():
    print("=== PASO 1: Generando CSVs y poblando base de datos normalizada ===")
    subprocess.run([sys.executable, "Generador.py"], check=True)
    subprocess.run([sys.executable, "Poblador.py"], check=True)

"""    print("\n=== PASO 2: Ejecutando consultas de Álgebra Relacional en PostgreSQL ===")
    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            for pregunta, algebra, sql in CONSULTAS:
                print("\n" + "=" * 75)
                print(f"PREGUNTA : {pregunta}")
                print(f"ÁLGEBRA  : {algebra}")
                print("-" * 75)
                cur.execute(sql)
                cols = [d[0] for d in cur.description]
                rows = cur.fetchall()
                print(" | ".join(cols))
                for r in rows:
                    print(" | ".join(str(x) for x in r))
                print(f"({len(rows)} filas mostradas)")

    print("\n=== PASO 3: Regenerando grupo de RelaX ===")
    subprocess.run([sys.executable, "relax/exportar-grupo.py"], check=True)
    print("\n[OK] Proceso completo finalizado sin errores.")  """

if __name__ == "__main__":
    main()