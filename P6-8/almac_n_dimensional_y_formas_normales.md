# El almacén asignado

## Forma normal de las dimensiones

En el esquema en estrella del proyecto asignado, las tablas de dimensión en particular la dimensión geográfica/municipal que integra los datos del Censo de Población y Censos Económicos del INEGI con los eventos del Servicio Sismológico Nacional se encuentran  en Segunda Forma Normal, violando la Tercera Forma Normal.
Dentro de la dimensión geográfica/municipal, la llave primaria es el identificador único del municipio (`id_municipio`), el cual determina su clave estatal (`clave_entidad`), y esta a su vez determina el nombre de la entidad federativa (`nombre_entidad`) y su región geográfica (`region`):

$$\text{idMunicipio} \rightarrow \text{claveEntidad} \rightarrow \{\text{nombreEntidad, region}\}$$

Aquí, `clave_entidad` es un atributo no primo, no forma parte de ninguna clave candidata de la dimensión municipal, que determina transitivamente a `nombre_entidad` y `region`. Si el sistema estuviera normalizado a 3FN, existiría una tabla separada `DIM_ENTIDAD(clave_entidad, nombre_entidad, region)`.

---

Al mantener `nombre_entidad` y `region` dentro de la misma tabla de dimensión municipal, las consultas espaciales y estadísticas que alimentan los mapas de **Leaflet** y las gráficas en **PHP** requieren menos operaciones `JOIN` entre la tabla de hechos sísmicos y sus dimensiones.
Cuando el usuario filtra o agrupa miles de registros sísmicos por estado o región para calcular población afectada o impacto económico, el motor PostgreSQL lee directamente las columnas de la dimensión sin atravesar múltiples niveles jerárquicos.
Dado que el catálogo histórico de sismos (SSN) y los indicadores censales (INEGI) se cargan por lotes periódicos (procesos ETL de solo lectura) y no sufren modificaciones transaccionales concurrentes fila por fila, el costo de almacenar texto redundante (como repetir el nombre de un estado en todos sus municipios) es despreciable frente a la ganancia en velocidad de lectura.

La desnormalización conviene únicamente cuando un sistema o módulo enfrenta una carga predominantemente analítica con consultas complejas de lectura intensiva sobre grandes volúmenes históricos, baja frecuencia de escritura y requisitos estrictos de tiempo de respuesta en reportes. 

Si decidiéramos desnormalizar nuestro proyecto propio del restaurante, por ejemplo, almacenando `Nombre_Cliente`, `Nombre_Platillo` o `Subtotal` directamente dentro de `DETALLE_PEDIDO` o `PEDIDO` para acelerar los cortes de caja diarios, tendríamos que vigilar estrictamente la **consistencia de escritura y las anomalías de actualización**. Como nuestro sistema es transaccional con inserciones y modificaciones constantes, sería indispensable implementar **disparadores o transacciones atómicas** en la base de datos para garantizar que cualquier cambio en el precio, nombre de un platillo o corrección en la cantidad de un pedido actualice automáticamente los campos redundantes o derivados, evitando discrepancias financieras en el historial de ventas.