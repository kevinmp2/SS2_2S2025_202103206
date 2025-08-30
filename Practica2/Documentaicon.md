# Documentacion Visualización avanzada de KPI’S y análisis de proyecciones en Power BI


## Descripcion Cubo OLAP
Este cubo OLAP está diseñado para un análisis de ventas y compras a través de múltiples dimensiones, con las siguientes tablas de hechos y dimensiones clave:

### Tablas de Hechos:

#### Hecho_Compra:

Descripción: Contiene información sobre las compras realizadas por la empresa. Cada registro incluye el ID de la compra, el producto adquirido, el proveedor, la sucursal donde se realizó la compra, las unidades compradas, el costo unitario y el total de la compra.

Campos clave: IdCompra, CodProducto, CodProveedor, CodSucursal, Unidades, CostoUnitario, TotalCompras.

#### Hecho_Venta:

Descripción: Registra las transacciones de ventas de la empresa. Los registros incluyen detalles de las ventas realizadas, el cliente, el producto vendido, la sucursal, las unidades vendidas, el precio unitario y el total de la venta.

Campos clave: IdVenta, CodCliente, CodProducto, CodSucursal, CodVendedor, Unidades, PrecioUnitario, TotalVentas.

### Tablas de Dimensiones:

#### Producto:

Descripción: Contiene información sobre los productos, incluyendo su código, nombre, marca y categoría.

Campos clave: CodProducto, NombreProducto, MarcaProducto, Categoria.

#### Proveedor:

Descripción: Información sobre los proveedores de los productos, incluyendo el código del proveedor y su nombre.

Campos clave: CodProveedor, NombreProveedor.

#### Sucursal:

Descripción: Detalles de las sucursales de la empresa, con el código, nombre, región y departamento.

Campos clave: CodSucursal, NombreSucursal, Region, Departamento.

#### Cliente:

Descripción: Contiene los detalles de los clientes, como su código, nombre y tipo de cliente.

Campos clave: CodCliente, NombreCliente, TipoCliente.

#### Vendedor:

Descripción: Información sobre los vendedores que realizaron las ventas, incluyendo el código del vendedor y su nombre.

Campos clave: CodVendedor, NombreVendedor.

### Relaciones entre las tablas:

Las tablas de hechos (Hecho_Compra y Hecho_Venta) están vinculadas a las dimensiones de Producto, Proveedor, Sucursal, Cliente, y Vendedor.

Las relaciones entre las tablas permiten un análisis detallado, por ejemplo, el seguimiento de las ventas y compras por producto, sucursal, proveedor, cliente y vendedor, lo que facilita la creación de KPIs para la toma de decisiones estratégicas.

Este cubo OLAP permitirá analizar de manera eficiente el rendimiento de ventas y compras, proyecciones de inventarios, márgenes de ganancia, y otros indicadores clave para la gestión de la empresa.

## Definicion y Justificacion de los KPIs

### KPIs:

#### KPI Margen (Margen de Ganancia):

Este KPI mide la rentabilidad de la empresa calculando la diferencia entre los ingresos y los costos, expresada como un porcentaje de los ingresos.

Fórmula: Margen de ganancia = (Ingresos - Costos) / Ingresos * 100

Evaluar la salud financiera general de la empresa, comprendiendo cuántos de sus ingresos se convierten en ganancia.

#### KPI Cumplimiento de Ventas (Cumplimiento de la Meta de Ventas):

Este KPI realiza un seguimiento de cuán bien las ventas reales se alinean con las metas establecidas, ayudando a evaluar si se alcanzaron los objetivos de ventas.

Fórmula: Cumplimiento de Ventas = (Ventas Reales / Meta de Ventas) * 100

Medir la capacidad de la empresa para cumplir con sus metas de ventas y identificar áreas de mejora.

#### KPI Rotación de Inventario:

Este KPI mide la frecuencia con la que el inventario es vendido y reemplazado en un período determinado. Ayuda a determinar si la gestión del inventario es eficiente.

Fórmula: Rotación de Inventario = Costo de Ventas / Inventario Promedio

Monitorear la eficiencia del inventario y asegurarse de que no se acumule innecesariamente, lo que podría bloquear capital.

## Balanced Scorecard:

El Balanced Scorecard es una herramienta de gestión estratégica utilizada para medir el rendimiento de una empresa desde cuatro perspectivas clave:

Perspectiva Financiera: Se enfoca en el rendimiento financiero, como rentabilidad, retorno de inversión y crecimiento.

Perspectiva del Cliente: Mide la satisfacción, lealtad y retención de los clientes.

Perspectiva de Procesos Internos: Evalúa la eficiencia y efectividad de los procesos internos.

Perspectiva de Aprendizaje y Crecimiento: Se enfoca en la capacitación de los empleados, el desarrollo de habilidades y la cultura organizacional.

El objetivo del Balanced Scorecard es alinear las actividades del negocio con la visión y la estrategia de la organización mediante el monitoreo del rendimiento en estas cuatro perspectivas.

## Rolling Forecast:

Un Rolling Forecast es una herramienta utilizada en la presupuestación y planificación. Consiste en actualizar continuamente el pronóstico de la empresa basándose en el rendimiento real y en las condiciones cambiantes. Generalmente, incluye proyecciones para al menos los próximos 6 meses o 2 trimestres.

Su objetivo es ajustar los pronósticos en tiempo real y realizar predicciones más precisas, ayudando a las empresas a mantenerse ágiles en un entorno cambiante.


## Guia Conexion de Power BI a Cubo OLAP

### Conexión a SSAS desde Power BI

#### Paso 1: Abrir Power BI Desktop

Abre Power BI Desktop en tu máquina.

#### Paso 2: Seleccionar "Obtener Datos"

En la barra de herramientas superior, selecciona la opción "Obtener datos".

En el menú desplegable, selecciona "SQL Server Analysis Services".

#### Paso 3: Configuración de conexión

Se abrirá un cuadro de diálogo donde tendrás que ingresar la dirección del servidor SSAS (por ejemplo, ServidorSQL\NombreInstancia).

Asegúrate de elegir "Conexión en vivo" (Live Connection) o DirectQuery, según lo que hayas decidido.

Presiona "Conectar".

#### Paso 4: Autenticación

Si el servidor requiere autenticación, se te pedirá ingresar tus credenciales (usuario y contraseña).

Asegúrate de elegir el modo de autenticación correcto (Windows o SQL Server Authentication).

#### Paso 5: Seleccionar el cubo

Una vez conectado, Power BI te presentará una lista de cubos OLAP disponibles en el servidor SSAS.

Selecciona el cubo que deseas usar para tu análisis.

Haz clic en "Aceptar".

## Cubo en SSAS

![Cubo en SSAS](../Practica2/img/CuboSSAS.png)

## KPIs en SSAS

![KPIs en SSAS](../Practica2/img/KPISSSAS.png)

## Tablero Power BI

![Tablero Power BI](../Practica2/img/Compras.png)
![Tablero Power BI](../Practica2/img/Ventas.png)
![Tablero Power BI](../Practica2/img/KPICumplimiento.png)
![Tablero Power BI](../Practica2/img/KPIMargen.png)
![Tablero Power BI](../Practica2/img/KPIRotacion.png)