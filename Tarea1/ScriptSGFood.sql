USE [SG_Food];
GO

-- LIMPIEZA DE TABLAS DE HECHOS
DELETE FROM Hecho_Venta;
DELETE FROM Hecho_Compra;

-- LIMPIEZA DE TABLAS DIMENSIÓN
DELETE FROM Cliente;
DELETE FROM Vendedor;
DELETE FROM Sucursal;
DELETE FROM Producto;
DELETE FROM Proveedor;

-- Reiniciar contadores de identidad (IDENTITY) si aplica
DBCC CHECKIDENT ('Hecho_Venta', RESEED, 0);
DBCC CHECKIDENT ('Hecho_Compra', RESEED, 0);

-- Habilitar restricciones nuevamente si se habían deshabilitado
-- ALTER TABLE NombreTabla CHECK CONSTRAINT ALL;

PRINT 'Base de datos limpiada correctamente';


-- Tabla de Dimensión: Proveedor
CREATE TABLE Proveedor (
    CodProveedor VARCHAR(200) PRIMARY KEY,
    NombreProveedor VARCHAR(200)
);


SELECT * FROM Proveedor;

-- Tabla de Dimensión: Cliente
CREATE TABLE Cliente (
    CodCliente VARCHAR(200) PRIMARY KEY,
    NombreCliente VARCHAR(200),
    TipoCliente VARCHAR(200)
);


SELECT * FROM Cliente;

-- Tabla de Dimensión: Vendedor
CREATE TABLE Vendedor (
    CodVendedor VARCHAR(200) PRIMARY KEY,
    NombreVendedor VARCHAR(200)
);

SELECT * FROM Vendedor;

-- Tabla de Dimensión: Producto
CREATE TABLE Producto (
    CodProducto VARCHAR(200) PRIMARY KEY,
    NombreProducto VARCHAR(200),
    MarcaProducto VARCHAR(200),
    Categoria VARCHAR(200)
);

SELECT * FROM Producto;

-- Tabla de Dimensión: Sucursal
CREATE TABLE Sucursal (
    CodSucursal VARCHAR(200) PRIMARY KEY,
    NombreSucursal VARCHAR(200),
    Region VARCHAR(200),
    Departamento VARCHAR(200)
);

SELECT * FROM Sucursal;


-- Tabla de Hechos: Compra
CREATE TABLE Hecho_Compra (
    IdCompra INT IDENTITY(1,1) PRIMARY KEY,
    Fecha DATETIME,
    CodProveedor VARCHAR(200),
    CodProducto VARCHAR(200),
    CodSucursal VARCHAR(200),
    Unidades INT,
    CostoUnitario DECIMAL(10,2),
);

SELECT * FROM Hecho_Compra;

-- Tabla de Hechos: Venta
CREATE TABLE Hecho_Venta (
    IdVenta INT IDENTITY(1,1) PRIMARY KEY,
    Fecha DATETIME,
    CodCliente VARCHAR(200),
    CodVendedor VARCHAR(200),
    CodProducto VARCHAR(200),
    CodSucursal VARCHAR(200),
    Unidades INT,
    PrecioUnitario DECIMAL(10,2),
);

SELECT * FROM Hecho_Venta;


-- ALTER TABLE para agregar Foreign Keys a la tabla Hecho_Compra
ALTER TABLE Hecho_Compra
ADD CONSTRAINT FK_Compra_Proveedor FOREIGN KEY (CodProveedor) 
    REFERENCES Proveedor(CodProveedor);

ALTER TABLE Hecho_Compra
ADD CONSTRAINT FK_Compra_Producto FOREIGN KEY (CodProducto) 
    REFERENCES Producto(CodProducto);

ALTER TABLE Hecho_Compra
ADD CONSTRAINT FK_Compra_Sucursal FOREIGN KEY (CodSucursal) 
    REFERENCES Sucursal(CodSucursal);

-- ALTER TABLE para agregar Foreign Keys a la tabla Hecho_Venta
ALTER TABLE Hecho_Venta
ADD CONSTRAINT FK_Venta_Cliente FOREIGN KEY (CodCliente) 
    REFERENCES Cliente(CodCliente);

ALTER TABLE Hecho_Venta
ADD CONSTRAINT FK_Venta_Vendedor FOREIGN KEY (CodVendedor) 
    REFERENCES Vendedor(CodVendedor);

ALTER TABLE Hecho_Venta
ADD CONSTRAINT FK_Venta_Producto FOREIGN KEY (CodProducto) 
    REFERENCES Producto(CodProducto);

ALTER TABLE Hecho_Venta
ADD CONSTRAINT FK_Venta_Sucursal FOREIGN KEY (CodSucursal) 
    REFERENCES Sucursal(CodSucursal);


-- 1. Total de compras y ventas por año
-- Verifica la distribución temporal de los registros en ambas tablas de hechos

-- Compras por año
SELECT 
    YEAR(Fecha) AS Anio,
    COUNT(*) AS TotalCompras,
    SUM(Unidades) AS UnidadesCompradas,
    SUM(Unidades * CostoUnitario) AS MontoTotalCompras
FROM Hecho_Compra
GROUP BY YEAR(Fecha)
ORDER BY Anio;

-- Ventas por año
SELECT 
    YEAR(Fecha) AS Anio,
    COUNT(*) AS TotalVentas,
    SUM(Unidades) AS UnidadesVendidas,
    SUM(Unidades * PrecioUnitario) AS MontoTotalVentas
FROM Hecho_Venta
GROUP BY YEAR(Fecha)
ORDER BY Anio;

-- Comparativo compras vs ventas por año
SELECT 
    c.Anio,
    c.TotalCompras,
    c.MontoTotalCompras,
    v.TotalVentas,
    v.MontoTotalVentas,
    (v.MontoTotalVentas - c.MontoTotalCompras) AS Diferencia
FROM 
    (SELECT YEAR(Fecha) AS Anio, 
            COUNT(*) AS TotalCompras, 
            SUM(Unidades * CostoUnitario) AS MontoTotalCompras
     FROM Hecho_Compra 
     GROUP BY YEAR(Fecha)) c
FULL OUTER JOIN 
    (SELECT YEAR(Fecha) AS Anio, 
            COUNT(*) AS TotalVentas, 
            SUM(Unidades * PrecioUnitario) AS MontoTotalVentas
     FROM Hecho_Venta 
     GROUP BY YEAR(Fecha)) v
ON c.Anio = v.Anio
ORDER BY ISNULL(c.Anio, v.Anio);