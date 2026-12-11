# Trabajo Individual

**Integrante:** Álvarez Hernández Miguel Ángel  

### Descomposición seleccionada: `EMPLEADO` $\rightarrow$ `EMPLEADO` + `TELEFONO_EMPLEADO`

En nuestro diseño inicial de la base de datos del restaurante, la tabla `EMPLEADO` contenía los atributos `(id_empleado, nombre, fecha_contratacion, rfc, telefono)`. Aunque en el modelo Entidad-Relación Extendido (Chen) habíamos identificado que el teléfono era un atributo multivaluado (porque un trabajador puede registrar tanto su celular personal como un número de casa o de emergencia), al pasarlo al modelo relacional dejamos una sola columna `telefono` dentro de `EMPLEADO`.

Esto generaba problemas prácticos y de diseño: si un empleado tenía dos teléfonos, no podíamos guardar ambos sin repetir toda la fila del empleado (duplicando su nombre, RFC y fecha de contratación, lo cual violaría la unicidad del RFC) o sin concatenar ambos números en un solo texto separado por comas, rompiendo la **Primera Forma Normal (1FN)** que exige valores atómicos en cada celda.

Para resolverlo, descompusimos la relación original en dos tablas:
1. **`EMPLEADO(id_empleado, nombre, fecha_contratacion, rfc)`**: conserva únicamente los datos únicos de identidad y contratación del trabajador.
2. **`TELEFONO_EMPLEADO(id_empleado, telefono)`**: almacena cada número telefónico en su propio renglón, usando la combinación `(id_empleado, telefono)` como llave primaria compuesta y `id_empleado` como llave foránea hacia `EMPLEADO`.

Esta descomposición es **sin pérdida** porque el atributo común entre ambas tablas (`id_empleado`) es la llave primaria de `EMPLEADO`; al hacer una reunión natural (`NATURAL JOIN`) entre ambas, recuperamos exactamente la información original sin inventar filas falsas. Además, se **preservan todas las dependencias funcionales** originales ($\text{id\_empleado} \rightarrow \text{nombre, fecha\_contratacion, rfc}$ y $\text{rfc} \rightarrow \text{id\_empleado}$) y ambas tablas quedan en **Forma Normal de Boyce-Codd (BCNF)**.

---

## Tres consultas propias en Álgebra Relacional y SQL

*(Consultas distintas a las del documento del equipo, incluyendo reunión externa y división).*

### Clientes que han sido atendidos por un mesero del turno `'Matutino'`
* **Pregunta:** ¿Qué nombres y correos electrónicos corresponden a clientes que tienen al menos un pedido atendido por un mesero del turno `'Matutino'`?
* **Expresión en álgebra relacional :**
  ```text
  MeserosMatutinos = sigma turno = 'Matutino' (mesero)
  PedidosMatutinos = pedido join pedido.id_mesero = MeserosMatutinos.id_empleado MeserosMatutinos
  ClientesAtendidos = cliente natural join PedidosMatutinos
  pi cliente.nombre, cliente.correo (ClientesAtendidos)
  ```
* **Captura de RelaX:**
  ![Consulta](evidencias/indiv-miguel-1.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT c.nombre, c.correo
  FROM cliente c
  JOIN pedido p ON c.id_cliente = p.id_cliente
  JOIN mesero m ON p.id_mesero = m.id_empleado
  WHERE m.turno = 'Matutino';
  ```

---

### Todos los empleados y sus teléfonos registrados
* **Pregunta:** Listar el identificador y nombre de todos los empleados del restaurante junto con sus números telefónicos, conservando a aquellos empleados que aún no tienen ningún teléfono capturado.
Al usar reunión externa izquierda (`left outer join`), se **conservan** el 100 % de las filas de `empleado` (si un empleado no tiene registro en `telefono_empleado`, aparece una vez con `telefono = null`). No se pierde ningún trabajador.
* **Expresión en álgebra relacional:**
  ```text
  EmpleadosTelefonos = empleado left outer join telefono_empleado
  pi empleado.id_empleado, empleado.nombre, telefono_empleado.telefono (EmpleadosTelefonos)
  ```
* **Captura de RelaX:**
  ![Consulta](evidencias/indiv-miguel-2.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT e.id_empleado, e.nombre, te.telefono
  FROM empleado e
  LEFT JOIN telefono_empleado te ON e.id_empleado = te.id_empleado
  ORDER BY e.id_empleado;
  ```

---

### Consulta 3 (División $\div$): Clientes que han pedido todos los platillos con precio menor a $80.00
* **Pregunta del dominio:** ¿Qué clientes (`id_cliente`) han comprado en sus pedidos **todos** los platillos económicos del menú cuyo precio es menor a $80.00?
* **Expresión en álgebra relacional:**
  ```text
  ClientePlatillo = pi pedido.id_cliente, detalle_pedido.id_platillo (pedido natural join detalle_pedido)
  PlatillosEconomicos = pi id_platillo (sigma precio < 80 (platillo))
  ClientePlatillo / PlatillosEconomicos
  ```
* **Captura de RelaX:**
  ![Consulta](evidencias/indiv-miguel-3.png)
* **Consulta SQL equivalente:**
  ```sql
  SELECT DISTINCT p1.id_cliente
  FROM pedido p1
  WHERE NOT EXISTS (
      SELECT pl.id_platillo
      FROM platillo pl
      WHERE pl.precio < 80
        AND NOT EXISTS (
            SELECT 1
            FROM pedido p2
            JOIN detalle_pedido dp ON p2.id_pedido = dp.id_pedido
            WHERE p2.id_cliente = p1.id_cliente
              AND dp.id_platillo = pl.id_platillo
        )
  );
  ```
