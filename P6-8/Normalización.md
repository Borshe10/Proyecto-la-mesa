

* **`EMPLEADO`:** Cada fila es un trabajador contratado en el restaurante, identificado de manera única por su `ID_Empleado` y su `RFC`.
* **`MESERO`:** Cada fila es un empleado especializado en la atención de mesas en sala dentro de un `Turno` específico.
* **`CHEF`:** Cada fila es un empleado especializado en la preparación de alimentos, con sus `AñosExperiencia` y `Especialidad`.
* **`CLIENTE`:** Cada fila es un comensal registrado en el sistema con sus datos de contacto y domicilio (`Calle`, `Numero`, `Colonia`).
* **`TELEFONO_CLIENTE`:** Cada fila es un número telefónico individual vinculado a un cliente específico.
* **`PEDIDO`:** Cada fila es una orden de consumo levantada en una `FechaHora` determinada por un mesero para un cliente.
* **`DETALLE_PEDIDO`:** Cada fila es un renglón o línea de un pedido que especifica qué platillo se solicitó, en qué `Cantidad` y a qué `PrecioUnitario` histórico.
* **`PLATILLO`:** Cada fila es un producto gastronómico ofrecido en el menú del restaurante con su precio vigente.
* **`ASIGNACION_CHEF_PLATILLO`:** Cada fila es la asignación formal que vincula a un chef con un platillo que está autorizado a preparar desde una `FechaAsignacion`.

---

### 2. Evaluación contra las cuatro pautas informales de diseño

|Tabla|Pauta que falla|Diagnóstico y justificación|
|:--|:--|:--|
|**`CLIENTE`**|**Sin anomalías**|Conserva la columna `Telefono` a pesar de existir ya la tabla `TELEFONO_CLIENTE` para este atributo multivaluado. Si un cliente registra varios números, o se deja la columna vacía si no tiene teléfono, se generan redundancia y valores nulos innecesarios.|
|**`EMPLEADO`**|**Sin anomalías**|Incluye `Telefono` como columna atómica única cuando en el modelo EER se definió como multivaluado (doble elipse). Almacenar un solo número limita la regla del modelo y puede causar pérdida de información o duplicación de empleados para representar varios teléfonos.|
|**`PLATILLO`**|**Semántica clara**|Contiene la llave foránea `ID_Empleado` (Chef), mezclando la definición del platillo en el menú con la asignación de personal. Como la relación entre chef y platillo puede ser muchos a muchos, esta columna puede representar únicamente una asignación y no una propiedad inherente del platillo.|
|**`CHEF`**|**Semántica clara**|Presenta una columna residual llamada `Row 3` en el esquema Crow's Foot en lugar de `Especialidad` (como estaba definido en el diagrama Chen), perdiendo claridad semántica y dificultando comprender qué dato representa.|
|**`DETALLE_PEDIDO`**|**Sin anomalías**|Almacena el atributo derivado `Subtotal` ($Cantidad \times PrecioUnitario$). Si se actualiza `Cantidad` o `PrecioUnitario` sin recalcular `Subtotal`, se produce inconsistencia; además, el valor puede calcularse siempre a partir de los otros dos.|
|**`PEDIDO`**|**Sin anomalías**|Almacena el atributo derivado `Total` ($\sum Subtotal$). Cualquier inserción, borrado o edición en `DETALLE_PEDIDO` deja inconsistente el monto total guardado en `PEDIDO`, salvo que existan mecanismos automáticos de sincronización.|
|**`MESERO`, `TELEFONO_CLIENTE`, `ASIGNACION_CHEF_PLATILLO`**|**Ninguna**|Cumplen con las cuatro pautas: tienen un significado único y claro, no presentan redundancias ni anomalías, no requieren nulos artificiales y sus claves determinan sus atributos propios.|





## Ejercicio 1.2. Las dependencias funcionales

### 1. Conjunto $F$ de dependencias funcionales

* **En EMPLEADO:**
  * $DF_1: \text{IDEmpleado} \rightarrow \text{Nombre, Telefono, FechaContratacion, RFC}$  
    *Justificación:* Cada empleado recibe un identificador interno único que determina sus datos personales y de contratación.
  * $DF_2: \text{RFC} \rightarrow \text{IDEmpleado, Nombre, Telefono, FechaContratacion}$  
    *Justificación:* Por normativa fiscal, el Registro Federal de Contribuyentes (RFC) es único por persona física en México.

* **En MESERO:**
  * $DF_3: \text{IDEmpleado} \rightarrow \text{Turno}$  
    *Justificación:* Todo mesero tiene asignado un único turno de atención activo (matutino, vespertino o nocturno).

* **En CHEF:**
  * $DF_4: \text{IDEmpleado} \rightarrow \text{AñosExperiencia, Especialidad}$  
    *Justificación:* Cada chef registrado tiene asociada su trayectoria en años y su especialidad culinaria principal.

* **En CLIENTE:**
  * $DF_5: \text{IDCliente} \rightarrow \text{Nombre, Correo, Calle, Numero, Colonia, Telefono}$  
    *Justificación:* Cada cliente cuenta con un identificador único que determina sus datos de contacto y domicilio.

* **En TELEFONO_CLIENTE:**
  * $DF_6: \{\text{IDCliente, Telefono}\} \rightarrow \{\text{IDCliente, Telefono}\}$ *(Dependencia trivial)*  
    *Justificación:* Un cliente puede registrar múltiples números telefónicos y un mismo número fijo puede pertenecer a más de un cliente del mismo hogar; ambos atributos forman la clave.

* **En PEDIDO:**
  * $DF_7: \text{IDPedido} \rightarrow \text{FechaHora, IDCliente, IDMesero, Total}$  
    *Justificación:* Cada orden tiene un folio único, ocurre en una fecha y hora específica, pertenece a un único cliente y es atendida por un único mesero.

* **En PLATILLO:**
  * $DF_8: \text{IDPlatillo} \rightarrow \text{Nombre, Descripcion, Precio, IDEmpleado}$  
    *Justificación:* Cada platillo de la carta tiene un código único que determina su nombre, descripción y precio vigente.

* **En DETALLE_PEDIDO:**
  * $DF_9: \{\text{IDPedido, IDPlatillo}\} \rightarrow \text{Cantidad, PrecioUnitario, Subtotal}$  
    *Justificación:* Dentro de un mismo pedido, un platillo se consolida en un solo renglón que indica la cantidad solicitada y el precio unitario vigente al momento de levantar la orden.
  * $DF_{10}: \{\text{Cantidad, PrecioUnitario}\} \rightarrow \text{Subtotal}$  
    *Justificación:* Por regla aritmética de facturación del restaurante, el subtotal de cada renglón equivale exactamente al producto de la cantidad por el precio unitario.

* **En ASIGNACION_CHEF_PLATILLO:**
  * $DF_{11}: \{\text{IDEmpleado, IDPlatillo}\} \rightarrow \text{FechaAsignacion}$  
    *Justificación:* La fecha de asignación corresponde al momento en que a un chef específico se le asigna la preparación de un platillo determinado.

---

### 2. Cálculo de cierre de atributos para claves candidatas

#### Tabla EMPLEADO
Esquema: $R = \{\text{IDEmpleado, Nombre, Telefono, FechaContratacion, RFC}\}$

1. **Probando $X = \{\text{IDEmpleado}\}$:**
   * Inicialización: $\{\text{IDEmpleado}\}^+ = \{\text{IDEmpleado}\}$
   * Aplicando $DF_1$: $\{\text{IDEmpleado}\}^+ = \{\text{IDEmpleado, Nombre, Telefono, FechaContratacion, RFC}\} = R$
   * **Conclusión:** $\{\text{IDEmpleado}\}$ es **clave candidata**.

2. **Probando $X = \{\text{RFC}\}$:**
   * Inicialización: $\{\text{RFC}\}^+ = \{\text{RFC}\}$
   * Aplicando $DF_2$: $\{\text{RFC}\}^+ = \{\text{RFC, IDEmpleado, Nombre, Telefono, FechaContratacion}\} = R$
   * **Conclusión:** $\{\text{RFC}\}$ es **clave candidata**.

#### Tabla DETALLE_PEDIDO
Esquema: $R = \{\text{IDPedido, IDPlatillo, Cantidad, PrecioUnitario, Subtotal}\}$

1. **Probando subconjuntos propios:**
   * $\{\text{IDPedido}\}^+ = \{\text{IDPedido}\} \neq R$
   * $\{\text{IDPlatillo}\}^+ = \{\text{IDPlatillo}\} \neq R$
2. **Probando $X = \{\text{IDPedido, IDPlatillo}\}$:**
   * Inicialización: $\{\text{IDPedido, IDPlatillo}\}^+ = \{\text{IDPedido, IDPlatillo}\}$
   * Aplicando $DF_9$: $\{\text{IDPedido, IDPlatillo, Cantidad, PrecioUnitario, Subtotal}\} = R$
   * **Conclusión:** $\{\text{IDPedido, IDPlatillo}\}$ es la **única clave candidata**.

---

### 3. Reducción de $F$ a un conjunto mínimo ($F_{\min}$)

#### Paso 1: Lados derechos simples
Se descomponen todas las dependencias con múltiples atributos en el lado derecho:
* $\text{IDEmpleado} \rightarrow \text{Nombre}$, $\text{IDEmpleado} \rightarrow \text{Telefono}$, $\text{IDEmpleado} \rightarrow \text{FechaContratacion}$, $\text{IDEmpleado} \rightarrow \text{RFC}$
* $\text{RFC} \rightarrow \text{IDEmpleado}$, $\text{RFC} \rightarrow \text{Nombre}$, $\text{RFC} \rightarrow \text{Telefono}$, $\text{RFC} \rightarrow \text{FechaContratacion}$
* $\{\text{IDPedido, IDPlatillo}\} \rightarrow \text{Cantidad}$, $\{\text{IDPedido, IDPlatillo}\} \rightarrow \text{PrecioUnitario}$, $\{\text{IDPedido, IDPlatillo}\} \rightarrow \text{Subtotal}$
* $\{\text{Cantidad, PrecioUnitario}\} \rightarrow \text{Subtotal}$

#### Paso 2: Eliminación de atributos extraños en lados izquierdos
Evaluamos los determinantes compuestos:
* En $\{\text{IDPedido, IDPlatillo}\} \rightarrow \text{Cantidad}$:
  * $\{\text{IDPedido}\}^+ = \{\text{IDPedido}\}$ (no contiene a `Cantidad`).
  * $\{\text{IDPlatillo}\}^+ = \{\text{IDPlatillo}\}$ (no contiene a `Cantidad`).
  * Ningún atributo es extraño.
* En $\{\text{Cantidad, PrecioUnitario}\} \rightarrow \text{Subtotal}$:
  * $\{\text{Cantidad}\}^+ = \{\text{Cantidad}\}$ y $\{\text{PrecioUnitario}\}^+ = \{\text{PrecioUnitario}\}$.
  * Ningún atributo es extraño.
* En $\{\text{IDEmpleado, IDPlatillo}\} \rightarrow \text{FechaAsignacion}$:
  * $\{\text{IDEmpleado}\}^+$ y $\{\text{IDPlatillo}\}^+$ no determinan `FechaAsignacion` por separado.
  * Ningún atributo es extraño.

#### Paso 3: Eliminación de dependencias redundantes
1. **En `EMPLEADO`:** Probamos eliminar $\text{RFC} \rightarrow \text{Nombre}$ del conjunto:
   * Calculamos $\{\text{RFC}\}^+$ usando las dependencias restantes:
     $$\{\text{RFC}\}^+ = \{\text{RFC}\} \xrightarrow{\text{RFC} \rightarrow \text{IDEmpleado}} \{\text{RFC, IDEmpleado}\} \xrightarrow{\text{IDEmpleado} \rightarrow \text{Nombre}} \{\text{RFC, IDEmpleado, Nombre}\}$$
   * Como `Nombre` sigue derivándose de `RFC`, la dependencia $\text{RFC} \rightarrow \text{Nombre}$ es **redundante**. Por el mismo cierre, también se eliminan $\text{RFC} \rightarrow \text{Telefono}$ y $\text{RFC} \rightarrow \text{FechaContratacion}$.

2. **En `DETALLE_PEDIDO`:** Probamos eliminar $\{\text{IDPedido, IDPlatillo}\} \rightarrow \text{Subtotal}$:
   * Calculamos $\{\text{IDPedido, IDPlatillo}\}^+$ con las dependencias restantes:
     $$\{\text{IDPedido, IDPlatillo}\}^+ \xrightarrow{DF_9} \{\text{IDPedido, IDPlatillo, Cantidad, PrecioUnitario}\} \xrightarrow{DF_{10}} \{\dots, \text{Subtotal}\}$$
   * Como `Subtotal` se alcanza transitivamente mediante `Cantidad` y `PrecioUnitario`, la dependencia $\{\text{IDPedido, IDPlatillo}\} \rightarrow \text{Subtotal}$ es **redundante** y se elimina.



---

## Ejercicio 1.3. Las formas normales

### Diagnóstico del esquema inicial

* **`MESERO`, `CHEF` *(con columna Especialidad)*, `TELEFONO_CLIENTE`, `ASIGNACION_CHEF_PLATILLO`:** Se encuentran en **BCNF**, ya que todos sus atributos son atómicos y los únicos determinantes son sus claves candidatas.
* **`CLIENTE` y `EMPLEADO`:** Presentan redundancia por atributo multivaluado (`Telefono` repetido en `CLIENTE` y sin desagregar en `EMPLEADO`), afectando la atomicidad de diseño (**1FN**).
* **`PLATILLO`:** Aunque sus dependencias cumplen **BCNF**, incluye incorrectamente la llave foránea `ID_Empleado`, duplicando la relación ya resuelta en `ASIGNACION_CHEF_PLATILLO`.
* **`PEDIDO`:** Cumple BCNF estructuralmente, pero almacena el campo calculado `Total` (dependiente de la suma de `DETALLE_PEDIDO`).
* **`DETALLE_PEDIDO`:** Se encuentra en **2FN**, pero **viola 3FN** debido a la dependencia transitiva:
  $$\{\text{IDPedido, IDPlatillo}\} \rightarrow \{\text{Cantidad, PrecioUnitario}\} \rightarrow \text{Subtotal}$$
  donde el determinante $\{\text{Cantidad, PrecioUnitario}\}$ no es superclave y `Subtotal` no es un atributo primo.

---

### Proceso de normalización a 3FN y comprobación de BCNF

1. **Eliminación de transitividad y campos derivados en `DETALLE_PEDIDO` y `PEDIDO`:**
   * Se elimina la dependencia $\{\text{Cantidad, PrecioUnitario}\} \rightarrow \text{Subtotal}$ removiendo el atributo derivado `Subtotal` de `DETALLE_PEDIDO` (y `Total` de `PEDIDO`), calculándolos dinámicamente en consultas o vistas.
   * **Esquema resultante:** `DETALLE_PEDIDO(ID_Pedido, ID_Platillo, Cantidad, PrecioUnitario)`.
   * **Comprobación BCNF:** Su único determinante no trivial es $\{\text{IDPedido, IDPlatillo}\}$, que es superclave. **Cumple BCNF.**

2. **Normalización de teléfonos multivaluados en `CLIENTE` y `EMPLEADO`:**
   * Se elimina la columna redundante `Telefono` de `CLIENTE` (quedando cubierta por `TELEFONO_CLIENTE(ID_Cliente, Telefono)`).
   * Se descompone `EMPLEADO` extrayendo `Telefono` hacia la nueva tabla `TELEFONO_EMPLEADO(ID_Empleado, Telefono)`.
   * **Comprobación BCNF:** En `EMPLEADO(ID_Empleado, Nombre, FechaContratacion, RFC)`, los únicos determinantes son `ID_Empleado` y `RFC`; ambos son claves candidatas (superclaves). **Cumple BCNF.**

3. **Saneamiento de llaves foráneas y nombres en `PLATILLO` y `CHEF`:**
   * Se elimina la columna `ID_Empleado` de `PLATILLO` para respetar la cardinalidad N:M representada en `ASIGNACION_CHEF_PLATILLO`.
   * Se corrige el nombre de la columna `Row 3` a `Especialidad` en la tabla `CHEF`.
   * **Comprobación BCNF:** Tanto `PLATILLO(ID_Platillo, Nombre, Descripcion, Precio)` como `CHEF(ID_Empleado, AñosExperiencia, Especialidad)` tienen como único determinante su llave primaria. **Cumplen BCNF.**

---

### Comprobación de reunión sin pérdida 

#### Prueba de reunión sin pérdida (Atributos comunes)
Al descomponer `EMPLEADO_ORIGINAL(ID_Empleado, Nombre, FechaContratacion, RFC, Telefono)` en:
* $R_1 = \text{EMPLEADO}(\text{IDEmpleado, Nombre, FechaContratacion, RFC})$
* $R_2 = \text{TELEFONOEMPLEADO}(\text{IDEmpleado, Telefono})$

Calculamos la intersección de atributos:
$$R_1 \cap R_2 = \{\text{IDEmpleado}\}$$

Dado que $\text{IDEmpleado}$ es clave primaria de $R_1$, la dependencia funcional $(R_1 \cap R_2) \rightarrow R_1$ se cumple en $F^+$. Por el teorema de descomposición binaria, $R_1 \bowtie R_2$ garantiza una **reunión sin pérdida**, reconstruyendo exactamente las tuplas originales sin generar tuplas espurias.

#### Preservación de dependencias
Al proyectar $F_{\min}$ sobre cada una de las tablas resultantes del esquema normalizado (`EMPLEADO`, `TELEFONO_EMPLEADO`, `MESERO`, `CHEF`, `CLIENTE`, `TELEFONO_CLIENTE`, `PEDIDO`, `PLATILLO`, `DETALLE_PEDIDO`, `ASIGNACION_CHEF_PLATILLO`), cada dependencia funcional tiene todos sus atributos (determinante y determinado) contenidos dentro de una misma tabla. Por lo tanto:
$$(F_1 \cup F_2 \cup \dots \cup F_{10})^+ = F^+$$
Se preservan el 100% de las dependencias funcionales sin necesidad de verificar restricciones entre múltiples tablas.



