USE BikeStores_DW;

/*
    Estos son los scrpits utilizados para poblar algunas dimensiones. Los inserts no se hacen directamente,
    estos son los que se usan en el OLE DB Source Editor en Visual StudioNo están el todas, porque hay algunas 
    que se hacen directamente en el Visual Studio
*/
-- Empleados: Concatenar el nombre y apellido
SELECT 
    staff_id,
    CONCAT(first_name, ' ', last_name) as full_name
FROM BikeStores_Stage.sales.staffs

-- Clientes: Concatenar el nombre y apellido
SELECT
    customer_id,
    CONCAT(first_name, ' ', last_name) as full_name
FROM BikeStores_Stage.sales.customers

-- Productos: Se hace join con categories y brands
SELECT
    product_id,
    product_name,
    p.brand_id,
    b.brand_name,
    p.category_id,
    c.category_name,
    p.model_year,
    p.list_price
FROM BikeStores_Stage.production.products p
INNER JOIN BikeStores_Stage.production.brands b on b.brand_id = p.brand_id
INNER JOIN BikeStores_Stage.production.categories c on c.category_id = p.category_id

select * from BikeStores_Stage.production.products

select * from Dim_Clientes

/* Para Fact_ventas*/
SELECT
    oi.item_id,
    o.order_id,
    o.customer_id,
    oi.product_id,
    o.store_id,
    o.staff_id,
    o.order_date,
    o.required_date,
    ISNULL(o.shipped_date, CAST('1900-01-01' AS DATE)) AS shipped_date,
    oi.quantity,
    oi.list_price AS unit_price,
    oi.list_price * oi.quantity AS gross_amount,
    oi.list_price * oi.quantity * oi.discount AS discount_amount,
    (oi.list_price * oi.quantity) * (1 - oi.discount) AS total_amount
FROM BikeStores_Stage.sales.orders o
INNER JOIN BikeStores_Stage.sales.order_items oi ON oi.order_id = o.order_id

/* Para Fact_Inventario */
SELECT
    product_id,
    store_id,
    quantity
FROM BikeStores_Stage.production.stocks

CREATE TABLE Fact_Inventario (
    inventory_key BIGINT IDENTITY(1,1) NOT NULL,
    product_key INT NOT NULL,
    store_key INT NOT NULL,
    date_key INT NOT NULL,
    quantity INT NOT NULL,
    CONSTRAINT PK_Inventario PRIMARY KEY (inventory_key),
    CONSTRAINT FK_Inventario_Productos FOREIGN KEY (product_key) REFERENCES Dim_Productos(product_key),
    CONSTRAINT FK_Inventario_Sucursales FOREIGN KEY (store_key) REFERENCES Dim_Sucursales(store_key),
    CONSTRAINT FK_Inventario_Fecha FOREIGN KEY (date_key) REFERENCES Dim_Fecha(date_key),
);
GO

/* Este script inserta de una vez los datos a la tabla de Dim_fechas */
SET LANGUAGE Spanish;
GO

INSERT INTO Dim_Fecha (
    date_key,
    full_date,
    year,
    month,
    month_name,
    day,
    day_name
) VALUES (
    0,
    '19000101',
    0,
    0,
    'Desconocido',
    0,
    'Desconocido'
);
GO

WITH calendario AS (
    SELECT CAST('2010-01-01' AS DATE) AS fecha
    UNION ALL
    SELECT DATEADD(DAY, 1, fecha)
    FROM calendario
    WHERE fecha < '2030-12-31'
)
INSERT INTO Dim_Fecha (
    date_key,
    full_date,
    year,
    month,
    month_name,
    day,
    day_name
)
SELECT
    CONVERT(INT, CONVERT(CHAR(8), fecha, 112)),
    fecha,
    YEAR(fecha),
    MONTH(fecha),
    DATENAME(MONTH, fecha),
    DAY(fecha),
    DATENAME(WEEKDAY, fecha)
FROM calendario
OPTION (MAXRECURSION 0);
GO

^--SELECT * FROM Fact_Ventas
--truncate table Fact_Ventas