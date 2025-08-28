CREATE DATABASE SG_Food
GO

USE [SG_Food]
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
    CAST(YEAR(Fecha) AS VARCHAR(10)) AS Anio,
    COUNT(*) AS TotalCompras,
    SUM(Unidades) AS UnidadesCompradas,
    SUM(Unidades * CostoUnitario) AS MontoTotalCompras
FROM Hecho_Compra
GROUP BY YEAR(Fecha)
UNION ALL
SELECT 
    'TOTAL' AS Anio,
    COUNT(*) AS TotalCompras,
    SUM(Unidades) AS UnidadesCompradas,
    SUM(Unidades * CostoUnitario) AS MontoTotalCompras
FROM Hecho_Compra
ORDER BY Anio;

-- Ventas por año
SELECT 
    CAST(YEAR(Fecha) AS VARCHAR(10)) AS Anio,
    COUNT(*) AS TotalVentas,
    SUM(Unidades) AS UnidadesVendidas,
    SUM(Unidades * PrecioUnitario) AS MontoTotalVentas
FROM Hecho_Venta
GROUP BY YEAR(Fecha)
UNION ALL
SELECT 
    'TOTAL' AS Anio,
    COUNT(*) AS TotalVentas,
    SUM(Unidades) AS UnidadesVendidas,
    SUM(Unidades * PrecioUnitario) AS MontoTotalVentas
FROM Hecho_Venta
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


-- 2. Productos con pérdida (precio de venta menor al costo de compra)
-- Identifica productos que generan pérdidas económicas

SELECT 
    p.CodProducto,
    p.NombreProducto,
    ISNULL(v.Total_Ventas, 0) AS Total_Ventas,
    ISNULL(c.Total_Costo, 0) AS Total_Costo,
    ISNULL(v.Total_Ventas, 0) - ISNULL(c.Total_Costo, 0) AS Perdida
FROM Producto p
LEFT JOIN (
    SELECT CodProducto, SUM(Unidades * PrecioUnitario) AS Total_Ventas
    FROM Hecho_Venta
    GROUP BY CodProducto
) v ON p.CodProducto = v.CodProducto
LEFT JOIN (
    SELECT CodProducto, SUM(Unidades * CostoUnitario) AS Total_Costo
    FROM Hecho_Compra
    GROUP BY CodProducto
) c ON p.CodProducto = c.CodProducto
WHERE ISNULL(v.Total_Ventas, 0) < ISNULL(c.Total_Costo, 0)
ORDER BY Perdida ASC;


-- 3. Top 5 productos más vendidos por unidades
-- Determina los productos con mayor volumen de ventas

SELECT TOP 5
    p.CodProducto,
    p.NombreProducto,
    p.MarcaProducto,
    p.Categoria,
    SUM(v.Unidades) AS TotalUnidadesVendidas,
    COUNT(*) AS NumeroTransacciones,
    SUM(v.Unidades * v.PrecioUnitario) AS IngresoTotal
FROM Producto p
INNER JOIN Hecho_Venta v ON p.CodProducto = v.CodProducto
GROUP BY p.CodProducto, p.NombreProducto, p.MarcaProducto, p.Categoria
ORDER BY TotalUnidadesVendidas DESC;


SELECT 
    p.CodProducto,
    p.NombreProducto,
    ISNULL(v.Total_Ventas, 0) AS Total_Ventas,
    ISNULL(c.Total_Costo, 0) AS Total_Costo,
    ISNULL(v.Total_Ventas, 0) - ISNULL(c.Total_Costo, 0) AS Perdida
FROM Producto p
LEFT JOIN (
    SELECT CodProducto, SUM(Unidades * PrecioUnitario) AS Total_Ventas
    FROM Hecho_Venta
    GROUP BY CodProducto
) v ON p.CodProducto = v.CodProducto
LEFT JOIN (
    SELECT CodProducto, SUM(Unidades * CostoUnitario) AS Total_Costo
    FROM Hecho_Compra
    GROUP BY CodProducto
) c ON p.CodProducto = c.CodProducto
WHERE ISNULL(v.Total_Ventas, 0) < ISNULL(c.Total_Costo, 0)
ORDER BY Perdida ASC;

-- 4. Ingresos por región y año
-- Evalúa el rendimiento financiero por región geográfica y temporal

SELECT 
    s.Region,
    YEAR(v.Fecha) AS Anio,
    COUNT(*) AS NumeroVentas,
    SUM(v.Unidades) AS UnidadesVendidas,
    SUM(v.Unidades * v.PrecioUnitario) AS IngresoTotal,
    AVG(v.Unidades * v.PrecioUnitario) AS IngresoPromedioPorVenta
FROM Sucursal s
INNER JOIN Hecho_Venta v ON s.CodSucursal = v.CodSucursal
GROUP BY s.Region, YEAR(v.Fecha)
ORDER BY s.Region, Anio;


-- Resumen por región (todos los años)
SELECT 
    s.Region,
    COUNT(*) AS NumeroVentas,
    SUM(v.Unidades) AS UnidadesVendidas,
    SUM(v.Unidades * v.PrecioUnitario) AS IngresoTotal,
    AVG(v.Unidades * v.PrecioUnitario) AS IngresoPromedioPorVenta
FROM Sucursal s
INNER JOIN Hecho_Venta v ON s.CodSucursal = v.CodSucursal
GROUP BY s.Region
ORDER BY IngresoTotal DESC;


-- 5. Proveedores con mayor volumen de compras
-- Reconoce a los proveedores estratégicos en función de unidades y costos totales

SELECT 
    pr.CodProveedor,
    pr.NombreProveedor,
    COUNT(*) AS NumeroCompras,
    SUM(c.Unidades) AS TotalUnidadesCompradas,
    SUM(c.Unidades * c.CostoUnitario) AS MontoTotalCompras,
    AVG(c.Unidades * c.CostoUnitario) AS MontoPromedioPorCompra,
    COUNT(DISTINCT c.CodProducto) AS ProductosDistintos
FROM Proveedor pr
INNER JOIN Hecho_Compra c ON pr.CodProveedor = c.CodProveedor
GROUP BY pr.CodProveedor, pr.NombreProveedor
ORDER BY TotalUnidadesCompradas DESC, MontoTotalCompras DESC;