USE [SG_Food];
GO

-- Tabla de Dimensión: Proveedor
CREATE TABLE Proveedor (
    CodProveedor VARCHAR(200) PRIMARY KEY,
    NombreProveedor VARCHAR(200)
);

SELECT * FROM Proveedor;

-- Tabla de Dimensión: Cliente
CREATE TABLE Cliente (
    CodCliente NVARCHAR(10) PRIMARY KEY,
    NombreCliente NVARCHAR(100),
    TipoCliente NVARCHAR(20)
);

-- Tabla de Dimensión: Vendedor
CREATE TABLE Vendedor (
    CodVendedor NVARCHAR(10) PRIMARY KEY,
    NombreVendedor NVARCHAR(100)
);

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
CREATE TABLE Venta (
    IdVenta INT IDENTITY(1,1) PRIMARY KEY,
    Fecha DATE,
    CodCliente NVARCHAR(10),
    CodVendedor NVARCHAR(10),
    CodProducto NVARCHAR(10),
    CodSucursal NVARCHAR(10),
    Unidades INT,
    PrecioUnitario DECIMAL(18,2),
    FOREIGN KEY (CodCliente) REFERENCES Cliente(CodCliente),
    FOREIGN KEY (CodVendedor) REFERENCES Vendedor(CodVendedor),
    FOREIGN KEY (CodProducto) REFERENCES Producto(CodProducto),
    FOREIGN KEY (CodSucursal) REFERENCES Sucursal(CodSucursal)
);
