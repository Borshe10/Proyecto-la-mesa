# Consultas SQL sobre el Dominio Restaurante 

------------------------------------------------------------------------

## 1. Proyección y filtrado

### Consulta 1.1

**¿Qué platillos de la carta tienen un precio entre \$90.00 y \$200.00,
ordenados del más caro al más barato?**

``` sql
SELECT id_platillo, nombre, precio
FROM platillo
WHERE precio BETWEEN 90.00 AND 200.00
ORDER BY precio DESC;
```

El resultado es correcto porque `BETWEEN 90.00 AND 200.00` incluye
únicamente los platillos dentro de ese rango cerrado de precios y
`ORDER BY precio DESC` los ordena de forma estrictamente descendente.

### Consulta 1.2

**¿Qué empleados fueron contratados a partir del 1 de enero de 2024 y
tienen un RFC que inicia con la letra M o G?**

``` sql
SELECT id_empleado, nombre, fecha_contratacion, rfc
FROM empleado
WHERE fecha_contratacion >= '2024-01-01'
  AND (rfc LIKE 'M%' OR rfc LIKE 'G%')
ORDER BY fecha_contratacion;
```

El resultado es correcto porque los paréntesis agrupan la condición `OR`
del prefijo del RFC antes de aplicarla junto con el filtro de fecha
`>= '2024-01-01'`.

------------------------------------------------------------------------

## 2. Reuniones entre tablas 

### Consulta 2.1

**¿Cuál es el desglose completo de cada pedido incluyendo cliente,
mesero, turno, platillo, cantidad y subtotal?**

``` sql
SELECT
    p.id_pedido,
    p.fecha_hora,
    c.nombre AS cliente,
    e.nombre AS mesero,
    m.turno,
    pl.nombre AS platillo,
    dp.cantidad,
    (dp.cantidad * dp.precio_unitario) AS subtotal
FROM pedido p
JOIN cliente c ON p.id_cliente = c.id_cliente
JOIN mesero m ON p.id_mesero = m.id_empleado
JOIN empleado e ON m.id_empleado = e.id_empleado
JOIN detalle_pedido dp ON p.id_pedido = dp.id_pedido
JOIN platillo pl ON dp.id_platillo = pl.id_platillo
ORDER BY p.id_pedido, pl.nombre;
```

El resultado es correcto porque cada `JOIN` enlaza llaves primarias con
llaves foráneas en BCNF sin duplicar líneas de pedido y calcula el
subtotal multiplicando la cantidad por el precio histórico unitario
registrado en `detalle_pedido`.

### Consulta 2.2

**¿Cuántos pedidos ha realizado cada cliente registrado, mostrando
también a quienes todavía no tienen pedidos?**

``` sql
SELECT
    c.id_cliente,
    c.nombre,
    COUNT(p.id_pedido) AS total_pedidos
FROM cliente c
LEFT JOIN pedido p ON c.id_cliente = p.id_cliente
GROUP BY c.id_cliente, c.nombre
ORDER BY total_pedidos DESC, c.nombre;
```

El resultado es correcto porque `LEFT JOIN` conserva todas las filas de
`cliente` aunque no tengan coincidencias en `pedido`, y
`COUNT(p.id_pedido)` ignora los valores `NULL` devolviendo `0` para
clientes sin pedidos.

------------------------------------------------------------------------

## 3. Agregación y agrupamiento

### Consulta 3.1

**¿Cuántos pedidos atendidos, ingreso total y ticket promedio por línea
genera cada turno de mesero con ventas mayores a cero?**

``` sql
SELECT
    m.turno,
    COUNT(DISTINCT p.id_pedido) AS pedidos_atendidos,
    SUM(dp.cantidad * dp.precio_unitario) AS ingreso_total,
    ROUND(AVG(dp.cantidad * dp.precio_unitario), 2) AS promedio_linea
FROM mesero m
JOIN pedido p ON m.id_empleado = p.id_mesero
JOIN detalle_pedido dp ON p.id_pedido = dp.id_pedido
GROUP BY m.turno
HAVING SUM(dp.cantidad * dp.precio_unitario) > 0
ORDER BY ingreso_total DESC;
```

El resultado es correcto porque `COUNT(DISTINCT p.id_pedido)` evita
contar varias veces un mismo pedido cuando tiene múltiples platillos,
mientras `SUM` y `AVG` operan sobre cada renglón de detalle agrupado por
turno.

### Consulta 3.2

**¿Cuáles son los platillos más vendidos del restaurante ordenados por
total de unidades vendidas?**

``` sql
SELECT
    pl.id_platillo,
    pl.nombre,
    SUM(dp.cantidad) AS unidades_vendidas,
    SUM(dp.cantidad * dp.precio_unitario) AS recaudado
FROM platillo pl
JOIN detalle_pedido dp ON pl.id_platillo = dp.id_platillo
GROUP BY pl.id_platillo, pl.nombre
ORDER BY unidades_vendidas DESC;
```

El resultado es correcto porque agrupa por la llave primaria
`id_platillo` y suma la columna `cantidad` de todas las órdenes en las
que aparece cada platillo.

------------------------------------------------------------------------

## 4. Subconsultas 

### Consulta 4.1

**¿Qué platillos tienen un precio superior al precio promedio de toda la
carta?**

``` sql
SELECT id_platillo, nombre, precio
FROM platillo
WHERE precio > (SELECT AVG(precio) FROM platillo)
ORDER BY precio DESC;
```

El resultado es correcto porque la subconsulta escalar calcula primero
el promedio global `AVG(precio)` de la tabla `platillo` y la consulta
externa filtra exclusivamente los registros estrictamente mayores a ese
umbral.

### Consulta 4.2

**¿Qué clientes registrados en el sistema aún no han realizado ningún
pedido?**

``` sql
SELECT c.id_cliente, c.nombre, c.correo
FROM cliente c
WHERE NOT EXISTS (
    SELECT 1
    FROM pedido p
    WHERE p.id_cliente = c.id_cliente
);
```

El resultado es correcto porque `NOT EXISTS` evalúa fila por fila si
existe al menos una tupla asociada en `pedido` y devuelve únicamente los
clientes sin coincidencias, sin verse afectado por valores `NULL`.

------------------------------------------------------------------------

## 5. Operaciones de conjuntos y funciones de ventana 

### Consulta 5.1

**¿Qué empleados están registrados simultáneamente con el rol de mesero
y con el rol de chef?**

``` sql
SELECT e.id_empleado, e.nombre
FROM empleado e
WHERE e.id_empleado IN (
    SELECT id_empleado FROM mesero
    INTERSECT
    SELECT id_empleado FROM chef
);
```

El resultado es correcto porque `INTERSECT` obtiene únicamente los
identificadores `id_empleado` presentes en ambas tablas de
especialización (`mesero` y `chef`) y recupera su nombre desde
`empleado`.

### Consulta 5.2

**¿Qué posición ocupa cada platillo según su precio y qué porcentaje
representa su precio respecto a la suma de toda la carta?**

``` sql
SELECT
    id_platillo,
    nombre,
    precio,
    RANK() OVER (ORDER BY precio DESC) AS posicion_precio,
    ROUND(precio * 100.0 / SUM(precio) OVER (), 2) AS porcentaje_carta
FROM platillo
ORDER BY posicion_precio;
```

El resultado es correcto porque `RANK() OVER (ORDER BY precio DESC)`
asigna la jerarquía por precio y `SUM(precio) OVER ()` calcula el total
global de la carta sobre la ventana completa sin colapsar las filas
individuales.
