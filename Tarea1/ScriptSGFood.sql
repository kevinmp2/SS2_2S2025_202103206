USE [SG-FOOD];
GO

-- Tabla de Dimensión: Proveedor
CREATE TABLE Proveedor (
    CodProveedor NVARCHAR(10) PRIMARY KEY,
    NombreProveedor NVARCHAR(100)
);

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
    CodProducto NVARCHAR(10) PRIMARY KEY,
    NombreProducto NVARCHAR(100),
    MarcaProducto NVARCHAR(50),
    Categoria NVARCHAR(50)
);

-- Tabla de Dimensión: Sucursal
CREATE TABLE Sucursal (
    CodSucursal NVARCHAR(10) PRIMARY KEY,
    NombreSucursal NVARCHAR(100),
    Region NVARCHAR(50),
    Departamento NVARCHAR(50)
);

-- Tabla de Hechos: Compra
CREATE TABLE Compra (
    IdCompra INT IDENTITY(1,1) PRIMARY KEY,
    Fecha DATE,
    CodProveedor NVARCHAR(10),
    CodProducto NVARCHAR(10),
    CodSucursal NVARCHAR(10),
    Unidades INT,
    CostoUnitario DECIMAL(18,2),
    FOREIGN KEY (CodProveedor) REFERENCES Proveedor(CodProveedor),
    FOREIGN KEY (CodProducto) REFERENCES Producto(CodProducto),
    FOREIGN KEY (CodSucursal) REFERENCES Sucursal(CodSucursal)
);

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
