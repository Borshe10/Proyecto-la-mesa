# Portabilidad del Esquema: PostgreSQL a MariaDB

## Motores Evaluados
- **Gestor origen:** PostgreSQL 17
- **Gestor destino:** MariaDB

## Cambios de DDL y Clasificación 
| Elemento | PostgreSQL | MariaDB  | Tipo |
| :--- | :--- | :--- | :--- |
| Autoincremental | `SERIAL` | `INT AUTO_INCREMENT` | Extensión del gestor |
| Importes monetarios | `NUMERIC(10,2)` | `DECIMAL(10,2)` | SQL estándar |
| Fecha/hora actual | `CURRENT_TIMESTAMP` | `CURRENT_TIMESTAMP` | SQL estándar |
| Motor de almacenamiento | Heap / MVCC nativo | `ENGINE=InnoDB` | Extensión del gestor |

## Comparación de las 5 Consultas
- **Consulta 1 :** Filtro y orden por precio 
```sql 
SELECT id_platillo, nombre, precio
FROM platillo
WHERE precio >= 150.00
ORDER BY precio DESC;```
```

- **Consulta 2 :** Unión de múltiples tablas
```sql
*SELECT p.id_pedido, c.nombre AS cliente, e.nombre AS mesero, p.fecha_hora
FROM pedido p
JOIN cliente c ON p.id_cliente = c.id_cliente
JOIN mesero m ON p.id_mesero = m.id_empleado
JOIN empleado e ON m.id_empleado = e.id_empleado
ORDER BY p.id_pedido; 
```
- **Consulta 3:** Agregación, agrupación y filtrado de grupos


```sql
SELECT e.nombre AS mesero, SUM(dp.cantidad * dp.precio_unitario) AS total_vendido
FROM mesero m
JOIN empleado e ON m.id_empleado = e.id_empleado
JOIN pedido p ON m.id_empleado = p.id_mesero
JOIN detalle_pedido dp ON p.id_pedido = dp.id_pedido
GROUP BY e.id_empleado, e.nombre
HAVING SUM(dp.cantidad * dp.precio_unitario) >= 200.00;
```



- **Consulta 4 :** Subconsulta con IN
```sql
SELECT id_cliente, nombre
FROM cliente
WHERE id_cliente IN (SELECT DISTINCT id_cliente FROM pedido);
```


- **Consulta 5:** 

```sql
SELECT id_empleado, turno, ('Turno: ' || turno) AS resultado_con_doble_barra
FROM mesero;
```