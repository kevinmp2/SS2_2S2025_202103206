USE [SG_Food];
GO

-- Tabla de Dimensión: Proveedor
CREATE TABLE Proveedor (
    CodProveedor VARCHAR(200) PRIMARY KEY,
    NombreProveedor VARCHAR(200)
);

ALTER TABLE Proveedor 
ADD CONSTRAINT FK_Proveedor_HechoCompra  
FOREIGN KEY (CodProveedor) REFERENCES Hecho_Compra(CodProveedor);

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

CREATE TABLE Producto_Venta (
    CodProducto VARCHAR(200) PRIMARY KEY,
    NombreProducto VARCHAR(200),
    MarcaProducto VARCHAR(200),
    Categoria VARCHAR(200)
);

SELECT * FROM Producto_Venta;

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