/*
	Aquí esta la creación de la base de staging, es la primera parte del orquestador
*/

CREATE DATABASE BikeStores_Stage;
GO

USE BikeStores_Stage;
GO

CREATE SCHEMA production;
GO

CREATE SCHEMA sales;
GO

CREATE TABLE production.categories (
	category_id INT,
	category_name VARCHAR (255) NOT NULL
);

CREATE TABLE production.brands (
	brand_id INT,
	brand_name VARCHAR (255) NOT NULL
);

CREATE TABLE production.products (
	product_id INT,
	product_name VARCHAR (255) NOT NULL,
	brand_id INT NOT NULL,
	category_id INT NOT NULL,
	model_year SMALLINT NOT NULL,
	list_price DECIMAL (10, 2) NOT NULL,
);

CREATE TABLE sales.customers (
	customer_id INT,
	first_name VARCHAR (255) NOT NULL,
	last_name VARCHAR (255) NOT NULL,
	city VARCHAR (50),
	state VARCHAR (25)
);

CREATE TABLE sales.stores (
	store_id INT,
	store_name VARCHAR (255) NOT NULL,
	city VARCHAR (255) NULL,
    state VARCHAR (10) NULL,
);

CREATE TABLE sales.staffs (
	staff_id INT,
	first_name VARCHAR (50) NOT NULL,
	last_name VARCHAR (50) NOT NULL,
	active tinyint NOT NULL,
	store_id INT NOT NULL,
);

CREATE TABLE sales.orders (
	order_id INT,
	customer_id INT,
	order_status tinyint NOT NULL,
	order_date DATE NOT NULL,
	required_date DATE NOT NULL,
	shipped_date DATE,
	store_id INT NOT NULL,
	staff_id INT NOT NULL,
);

CREATE TABLE sales.order_items (
	order_id INT,
	item_id INT,
	product_id INT NOT NULL,
	quantity INT NOT NULL,
	list_price DECIMAL (10, 2) NOT NULL,
	discount DECIMAL (4, 2) NOT NULL DEFAULT 0
);

CREATE TABLE production.stocks (
	store_id INT,
	product_id INT,
	quantity INT,
);

-------------- Consulta para validar que el extract se hice de forma correcta ----------------------
-- Se hace despues de ejecutar el orquestador en visual studio, entonces no se asuste si al inicio el 
-- de Stage queda en cero
SELECT
	'ordenes' as 'Tabla',
	(SELECT COUNT(*) FROM BikeStores.sales.orders) as 'Origen',
	(SELECT COUNT(*) FROM BikeStores_Stage.sales.orders) as 'Stage'
UNION ALL
SELECT
	'marcas' as 'Tabla',
	(SELECT COUNT(*) FROM BikeStores.production.brands) as 'Origen',
	(SELECT COUNT(*) FROM BikeStores_Stage.production.brands)as 'Stage'
UNION ALL
SELECT
	'categorias' as 'Tabla',
	(SELECT COUNT(*) FROM BikeStores.production.categories) as 'Origen',
	(SELECT COUNT(*) FROM BikeStores_Stage.production.categories)as 'Stage'
UNION ALL
SELECT
	'productos' as 'Tabla',
	(SELECT COUNT(*) FROM BikeStores.production.products) as 'Origen',
	(SELECT COUNT(*) FROM BikeStores_Stage.production.products)as 'Stage'
UNION ALL
SELECT
	'tiendas' as 'Tabla',
	(SELECT COUNT(*) FROM BikeStores.sales.stores) as 'Origen',
	(SELECT COUNT(*) FROM BikeStores_Stage.sales.stores) as 'Stage'
UNION ALL
SELECT
	'stocks' as 'Tabla',
	(SELECT COUNT(*) FROM BikeStores.production.stocks) as 'Origen',
	(SELECT COUNT(*) FROM BikeStores_Stage.production.stocks)as 'Stage'
UNION ALL
SELECT
	'clientes' as 'Tabla',
	(SELECT COUNT(*) FROM BikeStores.sales.customers) as 'Origen',
	(SELECT COUNT(*) FROM BikeStores_Stage.sales.customers) as 'Stage'
UNION ALL
SELECT
	'items' as 'Tabla',
	(SELECT COUNT(*) FROM BikeStores.sales.order_items) as 'Origen',
	(SELECT COUNT(*) FROM BikeStores_Stage.sales.order_items) as 'Stage'
UNION ALL
SELECT
	'staff' as 'Tabla',
	(SELECT COUNT(*) FROM BikeStores.sales.staffs) as 'Origen',
	(SELECT COUNT(*) FROM BikeStores_Stage.sales.staffs) as 'Stage'