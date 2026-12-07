# Proyecto #3 - Bases de Datos II

<p align="center">
  <img src="https://img.shields.io/badge/Curso-IC4302_Bases_de_Datos_II-orange" />
  <img src="https://img.shields.io/badge/-II_Semestre_2026-brown" />
</p>

---
## Información General

**Nombre y carné de los integrantes**: 
- Juan David Mora Acuña | 2024126028
- Deywenie Smith Gregory | 2024096722

**Estado del proyecto:** 
Muy bueno/Completado
## 1. Descripción del proyecto

El presente proyecto consiste en el diseño e implementación de una solución de Inteligencia de Negocios (BI), basada en la base de datos transaccional **BikeStores para SQL Server**.

El objetivo principal es transformar los datos operacionales de la empresa en información útil para el análisis y la toma de decisiones, mediante la implementación de procesos de extracción, transformación y carga (ETL), un almacén de datos (Data Warehouse), un cubo multidimensional y reportes interactivos.

La solución se desarrolló utilizando herramientas del ecosistema Microsoft, siguiendo una arquitectura que separa los datos transaccionales de los datos destinados al análisis.

## 2. Tecnologías utilizadas

| Tecnología | Propósito |
|---|---|
| Microsoft SQL Server | Administración de las bases de datos y almacenamiento del Data Warehouse. |
| SQL Server Integration Services (SSIS) | Implementación de los procesos ETL y su orquestación. |
| SQL Server Analysis Services (SSAS) | Construcción del cubo multidimensional. |
| Microsoft Power BI | Desarrollo de reportes y dashboards interactivos. |
| Visual Studio | Desarrollo de los paquetes SSIS y del proyecto de Analysis Services. |
| Git y GitHub | Control de versiones y almacenamiento del código fuente. |

## 3. Arquitectura de la solución

La solución implementada se compone de las siguientes etapas:

1. **Base de datos transaccional:** contiene los datos originales de BikeStores.
2. **Base de datos Stage:** almacena los datos extraídos de la fuente para utilizarlos en los procesos de transformación.
3. **Data Warehouse:** contiene los datos organizados mediante un modelo dimensional, optimizado para consultas analíticas.
4. **Cubo multidimensional:** permite realizar análisis mediante dimensiones, jerarquías y medidas.
5. **Reportes:** presentan la información mediante indicadores, gráficos y filtros interactivos.

### Flujo general

```text
          BikeStores
        Base de datos OLTP
                |
                v
        Proceso de extracción
                |
                v
          BikeStores_Stage
       Área de preparación
                |
                v
       Transformación y carga
                |
                v
          BikeStores_DW
          Data Warehouse
                |
          +-----+------+
          |            |
          v            v
         SSAS        Power BI
         Cubo       Reportes
```

Los reportes de Power BI desarrollados para la solución utilizan directamente el Data Warehouse como fuente de datos, mientras que el cubo multidimensional se construyó como un producto independiente de la arquitectura analítica.

## 4. Proceso ETL y base de datos Stage

### 4.1. Extracción de datos

Se creó la base de datos `BikeStores_Stage`, destinada a almacenar los datos extraídos de la base de datos original `BikeStores`.

Se conservaron todas las columnas de las tablas originales necesarias para mantener la información disponible durante las siguientes etapas del proceso.

Se trabajó principalmente con los esquemas:

- `production`
- `sales`

La extracción permite separar los datos originales de los procesos posteriores de transformación y carga.

### 4.2. Transformación y carga

Los procesos de transformación se implementaron mediante paquetes de SQL Server Integration Services (SSIS).

Durante esta etapa se realizaron operaciones como:

- Identificación de registros existentes.
- Búsqueda de claves sustitutas en las dimensiones.
- Inserción de nuevos registros.
- Actualización de registros existentes.
- Conservación del historial de cambios mediante SCD tipo 2.
- Asociación de los registros de las tablas de hechos con sus dimensiones correspondientes.

Para realizar estas operaciones se utilizaron componentes como:

- OLE DB Source.
- Lookup.
- OLE DB Destination.
- OLE DB Command.
- Tareas de ejecución de SQL y paquetes.

## 5. Diseño del Data Warehouse

Se creó la base de datos `BikeStores_DW`. Esta base de datos se encuentra compuesta por dimensiones que describen las entidades del negocio y tablas de hechos que almacenan los eventos que se desean analizar.

### 5.1. Tablas de dimensiones

Se implementaron las siguientes dimensiones:

| Dimensión | Tipo de SCD | Descripción |
|---|---|---|
| Dim_Productos | Tipo 2 | Almacena información de los productos y conserva el historial de cambios. |
| Dim_Ordenes | Tipo 2 | Conserva las diferentes versiones de las órdenes para mantener la trazabilidad de sus cambios. |
| Dim_Clientes | Tipo 1 | Almacena la información actualizada de los clientes. |
| Dim_Empleados | Tipo 1 | Almacena la información actualizada de los empleados. |
| Dim_Sucursales | Tipo 1 | Almacena la información actualizada de las sucursales. |
| Dim_Fecha | Sin SCD | Contiene el calendario utilizado para relacionar los eventos con sus respectivas fechas. |

### 5.2. Claves sustitutas

Una decisión importante durante el diseño del Data Warehouse fue utilizar claves sustitutas para identificar los registros de las dimensiones.

Estas claves se implementaron mediante atributos como:

- `product_key`
- `order_key`
- `customer_key`
- `staff_key`
- `store_key`
- `date_key`

Las claves sustitutas se generaron utilizando `IDENTITY` en las dimensiones correspondientes, mientras que `date_key` se definió mediante un formato numérico basado en la fecha.

Se decidió utilizar este mecanismo porque los identificadores originales de BikeStores representan las claves de negocio y no necesariamente permiten identificar las diferentes versiones históricas de un registro.

Por ejemplo, un producto puede conservar su `product_id` original, pero tener diferentes valores de `product_key` cuando se producen cambios históricos en sus atributos.

Esto permite que las tablas de hechos puedan referenciar una versión específica de una dimensión, manteniendo la integridad referencial y la trazabilidad histórica.

### 5.3. Slowly Changing Dimensions (SCD)

Los Slowly Changing Dimensions son técnicas utilizadas en los Data Warehouses para administrar los cambios que experimentan los atributos de las dimensiones a lo largo del tiempo.

En este proyecto se utilizaron dos estrategias: SCD tipo 1 y SCD tipo 2.

#### SCD Tipo 1

El SCD tipo 1 consiste en sobrescribir el valor anterior de un atributo cuando se detecta una modificación.

No se conserva el historial de los valores anteriores, por lo que únicamente permanece disponible la información más reciente.

Se eligió esta estrategia para las dimensiones:

- `Dim_Clientes`
- `Dim_Empleados`
- `Dim_Sucursales`

La razón de esta elección es que, para los análisis planteados, interesa principalmente disponer de la información actualizada de los clientes, empleados y sucursales, sin necesidad de mantener diferentes versiones históricas de sus atributos.

Su implementación se realizó mediante procesos de búsqueda de registros existentes y actualización de los atributos cuando se detectaban diferencias.

#### SCD Tipo 2

El SCD tipo 2 permite conservar el historial completo de los cambios realizados sobre los registros de una dimensión.

A diferencia del tipo 1, no se sobrescribe directamente el registro anterior. En su lugar, se cierra su vigencia y se inserta una nueva versión del registro.

Se eligió esta estrategia para las dimensiones:

- `Dim_Productos`
- `Dim_Ordenes`

La decisión se fundamenta en la necesidad de conservar la información histórica para realizar análisis temporales.

En el caso de los productos, permite conocer cómo han cambiado sus atributos a través del tiempo y mantener asociadas las ventas con la versión correspondiente del producto.

En el caso de las órdenes, permite conservar la trazabilidad de sus diferentes estados o cambios, evitando perder la información que existía anteriormente.

Para implementar esta estrategia se utilizaron atributos de control temporal:

| Atributo | Descripción |
|---|---|
| start_date | Fecha a partir de la cual comienza la vigencia del registro. |
| end_date | Fecha en la que finaliza la vigencia del registro. |
| product_key / order_key | Clave sustituta que identifica una versión específica. |
| product_id / order_id | Clave de negocio proveniente de la base de datos original. |

Cuando se detecta un cambio en los atributos controlados:

1. Se identifica el registro vigente mediante su clave de negocio.
2. Se actualiza la fecha de finalización (`end_date`) de la versión anterior.
3. Se inserta una nueva versión con una nueva clave sustituta.
4. Se establece la nueva fecha de inicio (`start_date`).
5. La nueva versión queda disponible para las siguientes operaciones de carga.

De esta manera, se evita perder información histórica y se permite analizar los datos considerando el estado que tenían en un momento determinado.

## 6. Dimensión de fechas (Dim_Fecha)

Se desarrolló una dimensión de fechas independiente denominada `Dim_Fecha`, cuya finalidad es facilitar el análisis temporal de las ventas y del inventario.

Esta dimensión no requiere implementar SCD, debido a que sus atributos representan características propias del calendario y no información de negocio que cambie con el tiempo.

Se definieron los siguientes atributos:

| Atributo | Descripción |
|---|---|
| date_key | Clave numérica con formato YYYYMMDD. |
| full_date | Fecha completa. |
| year | Año correspondiente. |
| month | Número del mes. |
| month_name | Nombre del mes en español. |
| day | Número del día del mes. |
| day_name | Nombre del día de la semana en español. |

### 6.1. Generación del calendario

La dimensión se pobló mediante un script SQL que genera un calendario diario utilizando una expresión de tabla común recursiva (CTE).

Se estableció un rango de fechas desde el 1 de enero de 2016 hasta el 31 de diciembre de 2030.

El atributo `date_key` se construye utilizando el formato numérico `YYYYMMDD`, facilitando su utilización como clave de búsqueda en los procesos ETL.

Además, los nombres de los meses y días se almacenan en español para mantener la consistencia del idioma en los reportes.

### 6.2. Registro desconocido

Se agregó un registro especial con `date_key = 0`, correspondiente a una fecha desconocida.

Este registro permite manejar situaciones en las que una fecha de origen sea nula o no pueda asociarse con una fecha válida de la dimensión.

Se definió de la siguiente manera:

| Atributo | Valor |
|---|---|
| date_key | 0 |
| full_date | 1900-01-01 |
| year | 0 |
| month | 0 |
| month_name | Desconocido |
| day | 0 |
| day_name | Desconocido |

La inserción se realiza de forma condicional, verificando primero que el registro no exista. Esto evita generar duplicados cada vez que se ejecuta el proceso ETL.

### 6.3. Relación con Fact_Ventas

La dimensión de fechas se relaciona con la tabla `Fact_Ventas` mediante tres claves diferentes:

- Fecha de emisión de la orden (`order_date_key`).
- Fecha requerida (`required_date_key`).
- Fecha de envío (`shipped_date_key`).

Esto permite analizar las ventas desde diferentes perspectivas temporales utilizando una misma dimensión.

En el caso de fechas de envío nulas, se utiliza el registro desconocido (`date_key = 0`).

## 7. Tablas de hechos

Se implementaron dos tablas de hechos: `Fact_Ventas` y `Fact_Inventario`.

### 7.1. Fact_Ventas

Esta tabla almacena la información relacionada con las ventas realizadas en BikeStores.

Su granularidad corresponde a cada línea de detalle de una orden, es decir, cada registro representa un producto incluido en una orden determinada.

Se definieron los siguientes atributos principales:

- `sale_key`
- `order_key`
- `customer_key`
- `product_key`
- `store_key`
- `staff_key`
- `order_date_key`
- `required_date_key`
- `shipped_date_key`
- `quantity`
- `unit_price`
- `gross_amount`
- `discount_amount`
- `total_amount`

Los importes se calculan a partir de la cantidad, el precio unitario y los descuentos correspondientes.

La tabla permite realizar análisis de ventas por producto, cliente, sucursal, empleado y fecha.

### 7.2. Fact_Inventario

Esta tabla almacena información sobre las cantidades disponibles de los productos en cada sucursal.

Su granularidad se definió por producto, sucursal y fecha de registro del inventario.

Sus principales atributos son:

- `inventory_key`
- `product_key`
- `store_key`
- `date_key`
- `quantity`

Se decidió mantener el atributo `date_key` para permitir el almacenamiento de diferentes snapshots del inventario a través del tiempo.

De esta manera, no solamente se puede conocer el inventario actual, sino también analizar cómo ha evolucionado la cantidad disponible de los productos en las diferentes sucursales.

Para evitar duplicados durante las cargas, se implementaron búsquedas que permiten identificar registros existentes y controlar la inserción de nuevos registros para cada fecha de snapshot.

## 8. Orquestador de procesos ETL

Para centralizar la ejecución de los procesos de carga se implementó un paquete orquestador en SQL Server Integration Services.

Su objetivo es ejecutar los diferentes paquetes ETL en una secuencia controlada, garantizando que las dimensiones estén disponibles antes de cargar las tablas de hechos.

Se utilizaron tareas **Execute Package Task** para invocar los paquetes individuales desde el paquete principal.

### 8.1. Secuencia de ejecución

El orden de ejecución establecido es el siguiente:

**Primera etapa: Dimensión de fechas**

1. Carga de `Dim_Fecha`.

**Segunda etapa: Dimensiones**

2. Carga de `Dim_Productos`.
3. Carga de `Dim_Clientes`.
4. Carga de `Dim_Empleados`.
5. Carga de `Dim_Sucursales`.
6. Carga de `Dim_Ordenes`.

**Tercera etapa: Tablas de hechos**

7. Carga de `Fact_Ventas`.
8. Carga de `Fact_Inventario`.

### 8.2. Implementación del orquestador

Cada proceso ETL se desarrolló en un paquete independiente.

Posteriormente, estos paquetes se integraron mediante tareas de ejecución de paquetes dentro del orquestador.

Se configuraron las referencias a los paquetes del proyecto para permitir su ejecución desde el paquete principal.

La secuencia se estableció mediante restricciones de precedencia, de manera que una tarea se ejecute después de que finalice correctamente la anterior.

Esta organización permite centralizar la ejecución de los procesos, reducir la necesidad de ejecutar manualmente cada paquete y mantener un orden adecuado de carga.

Además, cargar primero las dimensiones garantiza que las claves sustitutas necesarias estén disponibles al momento de insertar los registros en las tablas de hechos.

## 9. Cubo multidimensional - SSAS

Se desarrolló un proyecto de SQL Server Analysis Services denominado `BikeStores Analysis Services`.

Dentro del proyecto se creó el cubo multidimensional:

**Bike Stores Cube**

El cubo utiliza como fuente de datos el Data Warehouse `BikeStores_DW`.

Se incorporaron las dimensiones y las tablas de hechos para permitir el análisis multidimensional de la información.

Se configuraron grupos de medidas para:

- Ventas.
- Inventario.

Entre las medidas disponibles se encuentran:

**Ventas:**
- Cantidad de productos vendidos.
- Precio unitario.
- Importe bruto.
- Descuentos.
- Importe total.
- Cantidad de registros de ventas.

**Inventario:**
- Cantidad de productos disponibles.
- Cantidad de registros de inventario.

También se incorporaron las relaciones con la dimensión de fechas, permitiendo analizar las ventas desde las perspectivas de fecha de emisión, fecha requerida y fecha de envío.

Finalmente, se configuró y realizó el despliegue del cubo en la instancia de SQL Server Analysis Services.

## 10. Reportes y dashboards - Power BI
Se desarrollaron reportes interactivos utilizando Microsoft Power BI Desktop, conectando directamente con el Data Warehouse `BikeStores_DW`.

Se decidió utilizar el Data Warehouse como fuente de datos para los reportes, permitiendo consultar directamente las dimensiones y tablas de hechos implementadas.

Se desarrollaron dos páginas principales:

### 10.1. Reporte de ventas

Este reporte permite analizar el comportamiento de las ventas mediante diferentes indicadores y visualizaciones.

Se incorporaron:

- Total vendido.
- Cantidad de productos vendidos.
- Ventas por producto.
- Ventas por cliente.
- Ventas por sucursal.
- Ventas por empleado.
- Ventas por categoría.

También se implementaron filtros para:

- Cliente.
- Marca.
- Rango de fechas de inicio y finalización.

### 10.2. Reporte de inventario

Este reporte permite analizar la disponibilidad de productos en las diferentes sucursales.

Se incorporaron:

- Inventario total.
- Inventario por categoría.
- Inventario por marca.
- Inventario por sucursal.

Se implementaron filtros para:

- Sucursal.
- Categoría.

Adicionalmente, se incorporaron botones de navegación para facilitar el desplazamiento entre las páginas de los reportes.

## 11. Validación de los datos

Durante el desarrollo se realizaron consultas SQL para comprobar que los datos cargados en el Data Warehouse correspondieran con los registros existentes en la base de datos original y en el área de preparación.

Se realizaron validaciones relacionadas con:

- Cantidad de registros extraídos y cargados.
- Totales de cantidades vendidas.
- Importes de las ventas.
- Correspondencia entre claves de negocio y claves sustitutas.
- Relación entre dimensiones y tablas de hechos.
- Correcta asociación de las fechas.
- Conservación de los registros históricos en las dimensiones SCD tipo 2.
- Consistencia de los snapshots de inventario.

También se verificó que los procesos de carga no generaran registros duplicados y que las relaciones entre las dimensiones y las tablas de hechos fueran correctas.


## 12. Conclusión

El proyecto permitió implementar una solución de Inteligencia de Negocios basada en las herramientas de Microsoft, partiendo de una base de datos transaccional y transformando sus datos en información preparada para el análisis.

La utilización de un área Stage permitió separar la extracción de los procesos de transformación. Por su parte, el Data Warehouse permitió organizar la información mediante un modelo dimensional, incorporando estrategias SCD tipo 1 y tipo 2 para administrar correctamente los cambios en las dimensiones.

La implementación de claves sustitutas permitió identificar las diferentes versiones históricas de los registros y mantener las relaciones con las tablas de hechos.

Asimismo, la dimensión de fechas facilitó el análisis temporal, mientras que el orquestador permitió centralizar y controlar la ejecución de los procesos ETL.

Finalmente, el cubo multidimensional y los reportes desarrollados en Power BI proporcionan diferentes perspectivas para analizar las ventas y el inventario de BikeStores, convirtiendo los datos operacionales en información útil para la toma de decisiones.
