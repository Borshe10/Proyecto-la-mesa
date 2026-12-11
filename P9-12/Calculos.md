# Cálculo Relacional

## Ejercicio 1.1. Consultas en Cálculo Relacional de Tuplas 

### Platillos del menú con precio mayor a $150.00 
* **Pregunta:** ¿Cuál es el nombre y precio de los platillos del menú cuyo precio vigente es superior a $150.00?
* **Expresión en cálculo de tuplas:**
  ```text
  { p.nombre, p.precio | platillo(p) and p.precio > 150 }
  ```
* **Captura de RelaX:**
  ![TRC Consulta 1](Evidencias/trc-1-1.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT p.nombre, p.precio
  FROM platillo p
  WHERE p.precio > 150;
  ```
* La variable de tupla `p` está acotada al dominio finito de `platillo(p)` y se proyectan únicamente `p.nombre` y `p.precio` cuando se cumple `p.precio > 150`, coincidiendo exactamente con las filas devueltas por PostgreSQL.

---

### Nombres y correos de clientes que han realizado al menos un pedido 
* **Pregunta:** ¿Qué clientes (nombre y correo electrónico) han realizado al menos un pedido en el restaurante?
* **Expresión en cálculo de tuplas:**
  ```text
  { c.nombre, c.correo | cliente(c) and exists p (pedido(p) and p.id_cliente = c.id_cliente) }
  ```
* **Captura de RelaX:**
  ![TRC Consulta 2](Evidencias/trc-1-2.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT c.nombre, c.correo
  FROM cliente c
  WHERE EXISTS (
      SELECT 1
      FROM pedido p
      WHERE p.id_cliente = c.id_cliente
  );
  ```
* El cuantificador existencial $\exists p \in \text{pedido}$ se traduce directamente a una subconsulta correlacionada con `EXISTS` en SQL. Ambos motores devuelven exactamente los mismos clientes con historial de consumo.

---

### Empleados que desempeñan el rol de mesero en el turno `'Vespertino'`
* **Pregunta:** ¿Cuál es el nombre completo y RFC de los empleados que trabajan como meseros en el turno `'Vespertino'`?
* **Expresión en cálculo de tuplas:**
  ```text
  { e.nombre, e.rfc | empleado(e) and exists m (mesero(m) and m.id_empleado = e.id_empleado and m.turno = 'Vespertino') }
  ```
* **Captura de RelaX:**
  ![TRC Consulta 3](Evidencias/trc-1-3.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT e.nombre, e.rfc
  FROM empleado e
  WHERE EXISTS (
      SELECT 1
      FROM mesero m
      WHERE m.id_empleado = e.id_empleado
        AND m.turno = 'Vespertino'
  );
  ```
* Ambos motores filtran las tuplas de `empleado` que tienen una coincidencia en la subclase `mesero` con `turno = 'Vespertino'`, entregando el mismo conjunto de empleados.

---

### Platillos que nunca han sido ordenados en ningún pedido
* **Pregunta:** ¿Cuál es el identificador y nombre de los platillos registrados en el menú que no aparecen en ningún detalle de pedido?
* **Expresión en cálculo de tuplas:**
  ```text
  { pl.id_platillo, pl.nombre | platillo(pl) and not exists d (detalle_pedido(d) and d.id_platillo = pl.id_platillo) }
  ```
* **Captura de RelaX:**
  ![TRC Consulta 4](Evidencias/trc-1-4.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT pl.id_platillo, pl.nombre
  FROM platillo pl
  WHERE NOT EXISTS (
      SELECT 1
      FROM detalle_pedido d
      WHERE d.id_platillo = pl.id_platillo
  );
  ```
* Tanto RelaX como PostgreSQL descartan todo platillo para el cual exista al menos un renglón en `detalle_pedido`, coincidiendo en el listado de platillos sin ventas.

---

### Chefs asignados para preparar TODOS los platillos con precio mayor a $675.00 
* **Pregunta:** ¿Qué chefs (`id_empleado` y `nombre`) están capacitados y asignados para preparar **todos** los platillos de alta gama cuyo precio supera los $675.00?
* **Expresión en cálculo de tuplas:**
  ```text
  { e.id_empleado, e.nombre | empleado(e) and exists c (chef(c) and c.id_empleado = e.id_empleado) and not exists pl (platillo(pl) and pl.precio > 675 and not exists a (asignacion_chef_platillo(a) and a.id_empleado = e.id_empleado and a.id_platillo = pl.id_platillo)) }
  ```
* **Captura de RelaX:**
  ![TRC Consulta 5-1](Evidencias/trc-1-51.png)
  ![TRC Consulta 5-2](Evidencias/trc-1-52.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT e.id_empleado, e.nombre
  FROM empleado e
  WHERE EXISTS (
      SELECT 1
      FROM chef c
      WHERE c.id_empleado = e.id_empleado
  )
  AND NOT EXISTS (
      SELECT 1
      FROM platillo pl
      WHERE pl.precio > 675
        AND NOT EXISTS (
            SELECT 1
            FROM asignacion_chef_platillo a
            WHERE a.id_empleado = e.id_empleado
              AND a.id_platillo = pl.id_platillo
        )
  );
  ```
*  Siguiendo la equivalencia lógica $\forall pl \in P, Q(e, pl) \iff \neg \exists pl \in P : \neg Q(e, pl)$ ("no existe ningún platillo caro que este chef no prepare"), RelaX y PostgreSQL devuelven exactamente los mismos chefs.

---

## Ejercicio 1.2. Cálculo Relacional de Dominios (DRC)

Tomamos la **Consulta 1.2** (*"¿Qué clientes han realizado al menos un pedido en el restaurante?"*) y la expresamos en **Cálculo Relacional de Dominios**:

* **Expresión en Cálculo de Dominios:**
  $$\{\langle nom, cor \rangle \mid \exists id\_c, cal, num, col \;\big(\text{cliente}(id\_c, nom, cor, cal, num, col) \land \exists id\_p, fh, id\_m \;(\text{pedido}(id\_p, fh, id\_c, id\_m))\big)\}$$

* **Comparación entre Cálculo de Tuplas y Cálculo de Dominios (DRC):**
  * **Variables que aparecen en cada una:**
    * En **TRC** aparecen únicamente **2 variables de tupla** (`c` para `cliente` y `p` para `pedido`), y se accede a sus atributos mediante notación de punto (`c.nombre`, `p.id_cliente`).
    * En **DRC** aparecen **10 variables escalares de dominio** (`id_c`, `nom`, `cor`, `cal`, `num`, `col` para las 6 columnas de `cliente`; e `id_p`, `fh`, `id_c`, `id_m` para las 4 columnas de `pedido`), y la condición de reunión se expresa repitiendo el nombre de la variable `id_c` en ambos predicados.
  * **Cuál resulta más clara:** El **Cálculo de Tuplas (TRC)** resulta notablemente más claro, compacto y menos propenso a errores posicionales. En DRC, si se altera el orden de las columnas de una tabla o se añade un atributo nuevo, la aridad posicional del predicado $\text{cliente}(\dots)$ cambia y obliga a reescribir todas las variables existenciales irrelevantes (`cal`, `num`, `col`, `fh`, `id_m`), mientras que TRC solo menciona los atributos que realmente intervienen en la proyección o el filtro.

---

## Ejercicio 1.3. Una pregunta en tres lenguajes 

Tomamos la pregunta de división de las Prácticas 6–8:  
> *"¿Qué identificadores de chef (`id_empleado`) están asignados para preparar **todos** los platillos cuyo precio es mayor a $675.00?"*

### 1. En Álgebra Relacional
```text
Asignaciones = π id_empleado, id_platillo (asignacion_chef_platillo)
PlatillosCaros = π id_platillo (σ precio > 675 (platillo))
Resultado = Asignaciones ÷ PlatillosCaros
```

### 2. En Cálculo Relacional de Tuplas
```text
{ a1.id_empleado | asignacion_chef_platillo(a1) and 
  not exists pl (platillo(pl) and pl.precio > 675 and 
  not exists a2 (asignacion_chef_platillo(a2) and a2.id_empleado = a1.id_empleado and a2.id_platillo = pl.id_platillo)) }
```

### 3. En SQL 
```sql
SELECT DISTINCT a1.id_empleado
FROM asignacion_chef_platillo a1
WHERE NOT EXISTS (
    SELECT pl.id_platillo
    FROM platillo pl
    WHERE pl.precio > 675
      AND NOT EXISTS (
          SELECT 1
          FROM asignacion_chef_platillo a2
          WHERE a2.id_empleado = a1.id_empleado
            AND a2.id_platillo = pl.id_platillo
      )
);
```

### Análisis comparativo
*  En **Álgebra Relacional** especifica explícitamente la secuencia de pasos y operaciones que el motor debe ejecutar, primero proyectar `asignacion_chef_platillo`, luego filtrar `platillo` con $\sigma_{\text{precio}>675}$, proyectar `id_platillo` y finalmente aplicar el operador de división.
* Tanto el **Cálculo Relacional de Tuplas** como **SQL** son lenguajes **declarativos**, describen únicamente las propiedades lógicas que deben cumplir las tuplas del resultado, que no exista ningún platillo caro sin asignación para ese chef, delegando al optimizador de consultas del SGBD (PostgreSQL) la decisión interna sobre qué índices, recorridos o algoritmos de reunión utilizar para calcularlo.
* Al ejecutar las tres expresiones sobre los mismos datos normalizados de `restaurante`, las tres producen exactamente el mismo conjunto de `id_empleado` sin duplicados.
