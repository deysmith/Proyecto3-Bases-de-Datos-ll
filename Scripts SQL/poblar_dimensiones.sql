USE BikeStores_DW;

/*
    Estos son los scrpits utilizados para poblar algunas dimensiones. Los inserts no se hacen directamente,
    estos son los que se usan en el OLE DB Source Editor en Visual StudioNo están el todas, porque hay algunas 
    que se hacen directamente en el Visual Studio
*/
-- Empleados: Concatenar el nombre y apellido
SELECT 
    staff_id,
    CONCAT(first_name, ' ', last_name) as full_name,
    active,
    store_id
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
WHERE NOT EXISTS (
    SELECT 1
    FROM BikeStores_DW.dbo.Fact_Ventas fv
    WHERE fv.order_id = o.order_id AND fv.item_id = oi.item_id
);

/* Para Fact_Inventario */
SELECT
    product_id,
    store_id,
    quantity
FROM BikeStores_Stage.production.stocks;

SELECT
    product_id,
    product_key
FROM dbo.Dim_Productos
WHERE end_date IS NULL

SELECT
    product_key,
    store_key
FROM dbo.Fact_Inventario

SELECT
    date_key,
    full_date
FROM BikeStores_DW.dbo.Dim_Fecha

/* Este script inserta de una vez los datos a la tabla de Dim_fechas */
SET LANGUAGE Spanish;
GO

IF NOT EXISTS (
    SELECT 1
    FROM Dim_Fecha
    WHERE date_key = 0
)
BEGIN
    INSERT INTO Dim_Fecha (
        date_key,
        full_date,
        year,
        month,
        month_name,
        day,
        day_name
    )
    VALUES (
        0,
        '19000101',
        0,
        0,
        'Desconocido',
        0,
        'Desconocido'
    );
END;
GO

WITH calendario AS (
    SELECT CAST('2016-01-01' AS DATE) AS fecha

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
    CONVERT(INT, CONVERT(CHAR(8), c.fecha, 112)),
    c.fecha,
    YEAR(c.fecha),
    MONTH(c.fecha),
    DATENAME(MONTH, c.fecha),
    DAY(c.fecha),
    DATENAME(WEEKDAY, c.fecha)
FROM calendario c
WHERE NOT EXISTS (
    SELECT 1
    FROM Dim_Fecha d
    WHERE d.date_key = CONVERT(INT, CONVERT(CHAR(8), c.fecha, 112))
)
OPTION (MAXRECURSION 0);
GO

--SELECT * FROM Fact_Ventas
--truncate table Fact_Ventas

SELECT
    COUNT(*) AS total_snapshots,
    COUNT(DISTINCT date_key) AS dias_registrados,
    COUNT(DISTINCT product_key) AS productos,
    COUNT(DISTINCT store_key) AS sucursales
FROM dbo.Fact_Inventario;

select * from Dim_Fecha

SELECT min(o.order_date), min(o.shipped_date), min(o.required_date)
from BikeStores_Stage.sales.orders o