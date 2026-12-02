/*
    Aqui están las dimensiones y la tabla de hechos
*/

CREATE DATABASE BikeStores_DW;
GO

USE BikeStores_DW;
GO

-- SCD2
CREATE TABLE Dim_Productos (
    product_key INT IDENTITY(1,1) NOT NULL,
    product_id INT NOT NULL,
    product_name VARCHAR (255) NOT NULL,
    brand_id INT NOT NULL,
    brand_name VARCHAR (255) NOT NULL,
    category_id INT NOT NULL,
    category_name VARCHAR (255) NOT NULL,
    model_year SMALLINT NOT NULL,
    list_price DECIMAL (10, 2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NULL,
    CONSTRAINT PK_Productos PRIMARY KEY (product_key)
);

-- SCD2
CREATE TABLE Dim_Ordenes (
    order_key INT IDENTITY(1,1) NOT NULL,
    order_id INT NOT NULL,
    order_status TINYINT NOT NULL,
    start_date DATETIME NOT NULL,
    end_date DATETIME NULL,
    CONSTRAINT PK_Ordenes PRIMARY KEY (order_key)
);

-- SCD1
CREATE TABLE Dim_Sucursales (
    store_key INT IDENTITY(1,1) NOT NULL,
    store_id INT NOT NULL,
    store_name VARCHAR(255) NOT NULL,
    city VARCHAR(255) NULL,
    state VARCHAR(10) NULL,
    CONSTRAINT PK_Sucursales PRIMARY KEY (store_key),
    CONSTRAINT UQ_Sucursales_ID UNIQUE (store_id)
);

-- SCD1
CREATE TABLE Dim_Clientes (
    customer_key INT IDENTITY(1,1) NOT NULL,
    customer_id INT NOT NULL,
    full_name VARCHAR (511) NOT NULL,
    CONSTRAINT PK_Clientes PRIMARY KEY (customer_key)
);

-- SCD1
CREATE TABLE Dim_Empleados (
    staff_key INT IDENTITY(1,1) NOT NULL,
    staff_id  INT NOT NULL,
    full_name VARCHAR (510) NOT NULL,
	active tinyint NOT NULL,
	store_id INT NOT NULL,
    CONSTRAINT PK_Empleados PRIMARY KEY (staff_key)
);

-- SCD1 (calendario diario, key = yyyymmdd)
CREATE TABLE Dim_Fecha (
    date_key INT NOT NULL,
    full_date DATE NOT NULL,
    year SMALLINT NOT NULL,
    month TINYINT NOT NULL,
    month_name VARCHAR(20) NOT NULL,
    day TINYINT NOT NULL,
    day_name VARCHAR(20) NOT NULL,
    CONSTRAINT PK_Fecha PRIMARY KEY (date_key),
    CONSTRAINT UQ_Fecha UNIQUE (full_date)
);
GO

CREATE TABLE Fact_Ventas (
    sale_key BIGINT IDENTITY(1,1) NOT NULL,
    order_key INT NOT NULL,
    customer_key INT NOT NULL,
    product_key INT NOT NULL,
    store_key INT NOT NULL,
    staff_key INT NOT NULL,
    order_date_key INT NOT NULL,
    required_date_key INT NOT NULL,
    shipped_date_key INT NOT NULL,
    order_id INT NOT NULL,
    item_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    gross_amount DECIMAL(18,2) NOT NULL,
    discount_amount DECIMAL(18,2) NOT NULL,
    total_amount DECIMAL(18,2) NOT NULL,
    CONSTRAINT PK_Ventas PRIMARY KEY (sale_key),
    CONSTRAINT UQ_Ventas_OrderItem UNIQUE (order_id, item_id),
    CONSTRAINT FK_Ventas_Ordenes FOREIGN KEY (order_key) REFERENCES Dim_Ordenes(order_key),
    CONSTRAINT FK_Ventas_Clientes FOREIGN KEY (customer_key) REFERENCES Dim_Clientes(customer_key),
    CONSTRAINT FK_Ventas_Productos FOREIGN KEY (product_key) REFERENCES Dim_Productos(product_key),
    CONSTRAINT FK_Ventas_Sucursales FOREIGN KEY (store_key) REFERENCES Dim_Sucursales(store_key),
    CONSTRAINT FK_Ventas_Empleados FOREIGN KEY (staff_key) REFERENCES Dim_Empleados(staff_key),
    CONSTRAINT FK_Ventas_FechaOrden FOREIGN KEY (order_date_key) REFERENCES Dim_Fecha(date_key),
    CONSTRAINT FK_Ventas_FechaReq FOREIGN KEY (required_date_key) REFERENCES Dim_Fecha(date_key),
    CONSTRAINT FK_Ventas_FechaEnvio FOREIGN KEY (shipped_date_key) REFERENCES Dim_Fecha(date_key)
);
GO

CREATE TABLE dbo.Fact_Inventario (
    inventory_key BIGINT IDENTITY(1,1) NOT NULL,
    product_key INT NOT NULL,
    store_key INT NOT NULL,
    date_key INT NOT NULL,
    quantity INT NOT NULL,
    CONSTRAINT PK_Inventario PRIMARY KEY (inventory_key),
    CONSTRAINT UQ_Inventario UNIQUE (product_key, store_key, date_key),
    CONSTRAINT FK_Inventario_Productos FOREIGN KEY (product_key) REFERENCES dbo.Dim_Productos(product_key),
    CONSTRAINT FK_Inventario_Sucursales FOREIGN KEY (store_key) REFERENCES dbo.Dim_Sucursales(store_key),
    CONSTRAINT FK_Inventario_Fecha FOREIGN KEY (date_key) REFERENCES dbo.Dim_Fecha(date_key),
);
GO