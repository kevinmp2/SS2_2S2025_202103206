# Proyecto ETL SG-FOOD

## Descripción del Proyecto

Este proyecto implementa un proceso ETL (Extract, Transform, Load) completo para la empresa SG-FOOD, una compañía dedicada a la compra, distribución y comercialización de productos alimenticios que maneja múltiples sucursales en diferentes lugares del país.

El objetivo principal es convertir datos en bruto de múltiples fuentes heterogéneas en información estructurada para análisis multidimensional, solucionando los problemas de:
- Diferentes formatos de datos entre sucursales
- Complejidad para generar reportes generales
- Sobrecarga en bases de datos transaccionales

## Descripción del Proceso ETL

### 1. Extracción (Extract)

**Origen de Datos:**
- **Origen de archivo plano 1**: Archivo CSV con datos de ventas y compras
- **Múltiples fuentes heterogéneas**: Datos provenientes de diferentes sucursales con formatos diversos

**Componentes utilizados:**
- Flat File Source para la lectura de archivos CSV
- Conexiones OLE DB para bases de datos relacionales

### 2. Transformación (Transform)

El proceso de transformación incluye las siguientes etapas:

**a) Limpieza y Conversión de Datos:**
- **Columna derivada**: Creación de nuevas columnas calculadas y transformación de datos existentes
- **Conversión de datos**: Cambio de tipos de datos para asegurar compatibilidad (INT, VARCHAR, DECIMAL, DATETIME)
- **Manejo de errores**: Implementación de salidas de error para registros con problemas de conversión

**b) Validación y División de Datos:**
- **División condicional**: Separación de registros válidos de los que contienen errores
- **Unión de datos**: Consolidación de múltiples flujos de datos usando Union All
- **Multidifusión**: Distribución de datos transformados hacia múltiples destinos


### 3. Carga (Load)

**Destinos de Carga:**
- **Cliente**: Dimensión con información de clientes y tipos
- **Vendedor**: Dimensión con datos de vendedores
- **Producto/Venta**: Dimensión de productos con categorías y marcas
- **HechoVenta**: Tabla de hechos con transacciones de venta
- **HechoCompra**: Tabla de hechos con transacciones de compra
- **Destinos OLE DB**: Carga a SQL Server en las tablas correspondientes

## Modelo Empresarial Implementado

### Elección del Modelo: Constelación (Constellation Model)

Se eligió el **modelo de constelación** por las siguientes razones:

- **Complejidad del negocio**: SG-FOOD maneja múltiples dimensiones y hechos que requieren un modelo flexible y escalable.
- **Necesidad de análisis multidimensional**: Permite realizar consultas complejas y análisis cruzados entre diferentes dimensiones.
- **Facilidad de mantenimiento**: El modelo de constelación facilita la adición de nuevas dimensiones o hechos sin afectar la estructura existente.
- **Optimización de consultas**: Mejora el rendimiento en consultas analíticas al reducir la cantidad de uniones necesarias.
- **Soporte para múltiples hechos**: Permite manejar tanto ventas como compras en un solo modelo, facilitando el análisis comparativo.



### Características del Modelo

**Tablas de Dimensión:**

1. **Dim_Cliente**
   - CodCliente (PK): VARCHAR(200)
   - NombreCliente: VARCHAR(200) 
   - TipoCliente: VARCHAR(200)

2. **Dim_Vendedor**
   - CodVendedor (PK): VARCHAR(200)
   - NombreVendedor: VARCHAR(200)

3. **Dim_Producto**
   - CodProducto (PK): VARCHAR(200)
   - NombreProducto: VARCHAR(200)
   - MarcaProducto: VARCHAR(200)
   - Categoria: VARCHAR(200)

4. **Dim_Sucursal**
   - CodSucursal (PK): VARCHAR(200)
   - NombreSucursal: VARCHAR(200)
   - Region: VARCHAR(200)
   - Departamento: VARCHAR(200)

5. **Dim_Proveedor**
   - CodProveedor (PK): VARCHAR(200)
   - NombreProveedor: VARCHAR(200)

**Tablas de Hechos:**

1. **Hecho_Venta**
   - IdVenta (PK): INT IDENTITY
   - Fecha: DATETIME
   - CodCliente (FK): VARCHAR(200)
   - CodVendedor (FK): VARCHAR(200)
   - CodProducto (FK): VARCHAR(200)
   - CodSucursal (FK): VARCHAR(200)
   - Unidades: INT
   - PrecioUnitario: DECIMAL(10,2)

2. **Hecho_Compra**
   - IdCompra (PK): INT IDENTITY
   - Fecha: DATETIME
   - CodProveedor (FK): VARCHAR(200)
   - CodProducto (FK): VARCHAR(200)
   - CodSucursal (FK): VARCHAR(200)
   - Unidades: INT
   - CostoUnitario: DECIMAL(10,2)

### Relaciones del Modelo

- **Relaciones 1:N** desde cada tabla de dimensión hacia las tablas de hechos
- **Claves foráneas** implementadas para mantener integridad referencial

## Resultados de Consultas y Pruebas

### 1. Total de Compras y Ventas por Año

Esta consulta verifica la distribución temporal de registros en ambas tablas de hechos:




```sql
-- Permite analizar tendencias temporales
-- Compara volúmenes de compra vs venta por periodo

-- Compras por Año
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

```
![Compras](img/Compras.png)


```sql
-- Ventas por Año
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

```

![Ventas](img/Ventas.png)

```sql
-- Comparación de Compras y Ventas por Año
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
```

![Comparación](img/ComparativaCompVent.png)

**Propósito**: Evaluar la evolución del negocio a través del tiempo y identificar patrones de crecimiento.

### 2. Productos con Pérdida

Identifica productos donde el precio de venta es menor al costo de compra:

```sql
-- Detecta productos no rentables
-- Calcula la pérdida económica por producto
-- Permite tomar decisiones sobre precios o descontinuar 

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
```

![Pérdidas](img/ProductoNoRentables.png)

**Propósito**: Optimizar la estrategia de precios y mejorar la rentabilidad del negocio.

### 3. Top 5 Productos Más Vendidos

Determina los productos con mayor volumen de ventas por unidades:

```sql
-- Identifica productos estrella
-- Analiza performance por categoría y marca
-- Facilita decisiones de inventario y marketing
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
```

![Top5ProductosVendidos](img/ProductoMasVendidos.png)

**Propósito**: Enfocar recursos en productos de alta rotación y planificar estrategias comerciales.

### 4. Ingresos por Región y Año

Evalúa el rendimiento financiero por ubicación geográfica y temporal:

```sql
-- Compara performance entre regiones
-- Identifica mercados más rentables
-- Analiza tendencias regionales por año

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
```

![Ingresos por Región](img/IngresoPorRegionAnio.png)

**Propósito**: Optimizar la distribución geográfica y asignar recursos por región.

### 5. Proveedores con Mayor Volumen de Compra

Reconoce proveedores estratégicos basado en volumen y costos:

```sql
-- Identifica proveedores clave
-- Analiza diversidad de productos por proveedor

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
```

![Proveedores](img/ProveedoresMVoluCompra.png)

**Propósito**: Fortalecer relaciones con proveedores estratégicos y optimizar la cadena de suministro.

