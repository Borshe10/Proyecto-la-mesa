# Álgebra Relacional 


##  Selección ($\sigma$) y Proyección ($\pi$)

### Platillos con precio superior a $150.00
* **Pregunta:** ¿Cuál es el nombre y precio de los platillos del menú que cuestan más de $150.00?
* **Expresión en álgebra relacional (RelaX):**
  ```text
  PlatillosCaros = sigma precio > 150 (platillo)
  pi nombre, precio (PlatillosCaros)
  ```
* **Captura de RelaX:**
  ![Consulta 1.1 - Selección y Proyección](evidencias/consulta-1-1.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT nombre, precio
  FROM platillo
  WHERE precio > 150;
  ```
* Tanto el motor de RelaX sobre `grupo.txt` como PostgreSQL filtran primero las tuplas donde `precio > 150` y posteriormente proyectan `nombre` y `precio` eliminando duplicados de conjunto, devolviendo exactamente las mismas filas.

---

### Clientes residentes en la colonia Roma Norte
* **Pregunta:** ¿Qué clientes viven en la colonia `'Roma Norte'` y cuál es su correo electrónico?
* **Expresión en álgebra relacional:**
  ```text
  ClientesRoma = sigma colonia = 'Roma Norte' (cliente)
  pi nombre, correo (ClientesRoma)
  ```
* **Captura de RelaX:**
  ![Consulta 1.2 - Selección y Proyección](evidencias/consulta-1-2.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT nombre, correo
  FROM cliente
  WHERE colonia = 'Roma Norte';
  ```
* Ambas expresiones devuelven exactamente el mismo subconjunto de pares `(nombre, correo)` de los clientes ubicados en `'Roma Norte'`.

---

### Meseros asignados al turno vespertino
* **Pregunta:** ¿Qué identificadores de empleado corresponden a meseros asignados al turno `'Vespertino'`?
* **Expresión en álgebra relacional (RelaX):**
  ```text
  MeserosVespertinos = sigma turno = 'Vespertino' (mesero)
  pi id_empleado (MeserosVespertinos)
  ```
* **Captura de RelaX:**
  ![Consulta 1.3 - Selección y Proyección](evidencias/consulta-1-3.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT id_empleado
  FROM mesero
  WHERE turno = 'Vespertino';
  ```


---

## Unión ($\cup$), Diferencia ($-$) e Intersección ($\cap$)

### Unión ($\cup$): Personal operativo activo
* **Pregunta:** ¿Qué identificadores de empleado participan activamente en la operación, ya sea atendiendo mesas como meseros o teniendo platillos asignados como chefs?
* **Expresión en álgebra relacional (RelaX):**
  ```text
  MeserosActivos = pi id_empleado (mesero)
  ChefsConPlatillo = pi id_empleado (asignacion_chef_platillo)
  MeserosActivos union ChefsConPlatillo
  ```
* **Captura de RelaX:**
  ![Consulta 2.1 - Unión](evidencias/consulta-2-1.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT id_empleado FROM mesero
  UNION
  SELECT id_empleado FROM asignacion_chef_platillo
  ORDER BY id_empleado;
  ```
El operador `UNION` de SQL elimina duplicados por defecto igual que la unión de conjuntos $\cup$ en álgebra relacional, entregando exactamente los mismos identificadores.

---

### Diferencia ($-$): Platillos sin demanda registrada
* **Pregunta:** ¿Qué platillos del menú nunca han sido solicitados en ningún pedido?
* **Expresión en álgebra relacional :**
  ```text
  TodosPlatillos = pi id_platillo (platillo)
  PlatillosPedidos = pi id_platillo (detalle_pedido)
  TodosPlatillos - PlatillosPedidos
  ```
* **Captura de RelaX:**
  ![Consulta 2.2 - Diferencia](evidencias/consulta-2-2.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT id_platillo FROM platillo
  EXCEPT
  SELECT id_platillo FROM detalle_pedido
  ORDER BY id_platillo;
  ```
* `EXCEPT` en PostgreSQL implementa la diferencia de conjuntos ($A - B$), devolviendo las mismas tuplas que RelaX.

---

### Intersección ($\cap$): Clientes con pedidos y teléfono registrado
* **Pregunta:** ¿Qué clientes han realizado al menos un pedido y además tienen registrado al menos un número telefónico en el sistema?
* **Expresión en álgebra relacional (RelaX):**
  ```text
  ClientesConPedido = pi id_cliente (pedido)
  ClientesConTelefono = pi id_cliente (telefono_cliente)
  ClientesConPedido intersect ClientesConTelefono
  ```
* **Captura de RelaX:**
  ![Consulta 2.3 - Intersección](evidencias/consulta-2-3.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT id_cliente FROM pedido
  INTERSECT
  SELECT id_cliente FROM telefono_cliente
  ORDER BY id_cliente;
  ```
* Tanto `INTERSECT` en SQL como $\cap$ en RelaX devuelven exactamente los mismos `id_cliente` presentes simultáneamente en ambas proyecciones.

---

## Producto Cartesiano ($\times$)

### Consulta 3.1 — Combinación teórica mesero $\times$ platillo
* **Pregunta:** Generar todas las combinaciones posibles entre cada mesero registrado y cada platillo del menú.
* **Expresión en álgebra relacional (RelaX):**
  ```text
  Meseros = pi id_empleado, turno (mesero)
  Platillos = pi id_platillo, nombre (platillo)
  Meseros cross join Platillos
  ```
* **Captura de RelaX:**
  ![Consulta 3.1 - Producto Cartesiano](evidencias/consulta-3-1.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT m.id_empleado, m.turno, p.id_platillo, p.nombre
  FROM mesero m
  CROSS JOIN platillo p;
  ```
* Ambos motores producen exactamente $|M| \times |P|$ filas con todas las combinaciones posibles.

---

## Reunión Natural ($\bowtie$), Theta ($\bowtie_\theta$) y Externa ($\text{⟕}$)

### Reunión natural ($\bowtie$): Datos generales y especialidad de cada chef
* **Pregunta:** ¿Cuál es el nombre, RFC y especialidad de cada chef registrado?
Se **conservan** únicamente los empleados cuyo `id_empleado` aparece también en la tabla hija `chef`. Se **pierden** los empleados que son exclusivamente meseros (o que no tienen especialización en `chef`).
* **Expresión en álgebra relacional (RelaX):**
  ```text
  EmpleadosChefs = empleado natural join chef
  pi empleado.nombre, empleado.rfc, chef.especialidad (EmpleadosChefs)
  ```
* **Captura de RelaX :**
  ![Consulta 4.1 - Reunión Natural](evidencias/consulta-4-1.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT e.nombre, e.rfc, c.especialidad
  FROM empleado e
  NATURAL JOIN chef c;
  ```
* El atributo común único es `id_empleado`, por lo que `NATURAL JOIN` empareja exactamente las mismas tuplas en RelaX y PostgreSQL.

---

### Reunión theta ($\bowtie_\theta$): Ventas con precio histórico distinto al actual
* **Pregunta :** ¿En qué renglones de pedido se cobró un platillo a un `precio_unitario` histórico diferente al `precio` vigente en el menú?
Se **conservan** únicamente los pares `(detalle_pedido, platillo)` que coinciden en `id_platillo` y cumplen la desigualdad `precio_unitario != precio`. Se **pierden** todos los renglones vendidos al precio actual del menú y los platillos sin ventas.
* **Expresión en álgebra relacional (RelaX):**
  ```text
  VentasPrecioDistinto = detalle_pedido join (detalle_pedido.id_platillo = platillo.id_platillo and detalle_pedido.precio_unitario != platillo.precio) platillo
  pi detalle_pedido.id_pedido, platillo.nombre, detalle_pedido.precio_unitario, platillo.precio (VentasPrecioDistinto)
  ```
* **Captura de RelaX:**
  ![Consulta 4.2 - Reunión Theta](evidencias/consulta-4-2.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT d.id_pedido, p.nombre, d.precio_unitario, p.precio
  FROM detalle_pedido d
  JOIN platillo p
    ON d.id_platillo = p.id_platillo
   AND d.precio_unitario <> p.precio;
  ```
* Ambas consultas evalúan exactamente la misma condición compuesta y devuelven el mismo conjunto de renglones.

---

### Reunión externa izquierda ($\text{⟕}$): Todos los clientes y sus pedidos
* **Pregunta:** Listar todos los clientes registrados junto con los folios (`id_pedido`) de sus órdenes, incluyendo a los clientes que aún no han realizado ningún pedido.
No se pierde ninguna fila de la relación izquierda `cliente` (los clientes sin pedidos **conservan** su fila rellenando `id_pedido` con `null`). No hay filas huérfanas en `pedido` debido a la integridad referencial (`id_cliente`).
* **Expresión en álgebra relacional (RelaX):**
  ```text
  ClientesYPedidos = cliente left outer join pedido
  pi cliente.id_cliente, cliente.nombre, pedido.id_pedido (ClientesYPedidos)
  ```
* **Captura de RelaX:**
  ![Consulta 4.3 - Reunión Externa](evidencias/consulta-4-3.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT c.id_cliente, c.nombre, p.id_pedido
  FROM cliente c
  LEFT JOIN pedido p ON c.id_cliente = p.id_cliente
  ORDER BY c.id_cliente;
  ```
* Ambos motores conservan el 100 % de los clientes y asignan `NULL` en `id_pedido` para aquellos sin órdenes asociadas.

---

## Agregación y Agrupación ($\gamma$)

### Total de pedidos atendidos por cada mesero
* **Pregunta:** ¿Cuántos pedidos ha atendido cada mesero registrado en las órdenes?
* **Expresión en álgebra relacional (RelaX):**
  ```text
  gamma id_mesero; count(id_pedido)->total_pedidos (pedido)
  ```
* **Captura de RelaX:**
  ![Consulta 5.1 - Agrupación](evidencias/consulta-5-1.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT id_mesero, COUNT(id_pedido) AS total_pedidos
  FROM pedido
  GROUP BY id_mesero
  ORDER BY id_mesero;
  ```
* El agrupamiento por `id_mesero` y el conteo de `id_pedido` entregan exactamente los mismos totales por mesero en ambos sistemas.

---

### Unidades vendidas y precio máximo cobrado por platillo
* **Pregunta:** ¿Cuántas unidades totales se han vendido de cada platillo y cuál ha sido el precio unitario máximo al que se ha cobrado?
* **Expresión en álgebra relacional (RelaX):**
  ```text
  gamma id_platillo; sum(cantidad)->unidades_vendidas, max(precio_unitario)->precio_maximo (detalle_pedido)
  ```
* **Captura de RelaX :**
  ![Consulta 5.2 - Agrupación](evidencias/consulta-5-2.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT id_platillo,
         SUM(cantidad) AS unidades_vendidas,
         MAX(precio_unitario) AS precio_maximo
  FROM detalle_pedido
  GROUP BY id_platillo
  ORDER BY id_platillo;
  ```
* Ambas expresiones agrupan por `id_platillo` y calculan la suma de `cantidad` y el máximo de `precio_unitario` con resultados idénticos.

---

## División ($\div$)

### Chefs capacitados para preparar todos los platillos de alta gama ($> \$675$)
* **Pregunta:** ¿Qué chefs (`id_empleado`) están asignados para preparar **todos** los platillos cuyo precio es superior a $675.00?
* **Expresión en álgebra relacional (RelaX):**
  ```text
  Asignaciones = pi id_empleado, id_platillo (asignacion_chef_platillo)
  PlatillosPremium = pi id_platillo (sigma precio > 675 (platillo))
  Asignaciones / PlatillosPremium
  ```
* **Captura de RelaX:**
  ![Consulta 6.1 - División](evidencias/consulta-6-1.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT a1.id_empleado
  FROM asignacion_chef_platillo a1
  WHERE NOT EXISTS (
      SELECT p.id_platillo
      FROM platillo p
      WHERE p.precio > 675
        AND NOT EXISTS (
            SELECT 1
            FROM asignacion_chef_platillo a2
            WHERE a2.id_empleado = a1.id_empleado
              AND a2.id_platillo = p.id_platillo
        )
  );
  ```
* **La división relacional $R(A, B) \div S(B)$ equivale lógicamente a la doble negación existencial ($\forall b \in S, (a, b) \in R \iff \neg \exists b \in S : (a, b) \notin R$), produciendo exactamente el mismo conjunto de `id_empleado` en RelaX y PostgreSQL.