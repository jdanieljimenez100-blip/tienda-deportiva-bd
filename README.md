# Deportes en Juego - Sistema para tienda deportiva

Proyecto final de Base de Datos.

Es un programa sencillo para la tienda **Deportes en Juego**. Sirve para:

- registrar categorías, artículos y sus variantes (talla y color)
- registrar la mercancía que llega
- hacer ventas y registrar sus pagos
- ver existencias por talla y color, ingresos y los artículos más vendidos

**Lo que usé:**

- Base de datos: **MySQL 8.0**
- Programa: **Python 3** con **Tkinter** (ventanas sencillas)
- Conexión: librería **mysql-connector-python**

![Menú principal](evidencias/capturas/0_menu.png)

---

## Archivos del proyecto

```
README.md                  <- este archivo
pruebas.md                 <- matriz de pruebas con resultados
requirements.txt           <- librería de Python que se necesita
bd/
   0_usuarios.sql          <- crea admin_tienda y app_tienda (lo único que usa root)
   1_crear_base.sql        <- tablas, funciones, vistas, procedimientos y triggers
   2_datos_ejemplo.sql     <- datos de prueba (inventados)
   3_pruebas.sql           <- pruebas de la base de datos
programa/
   tienda.py               <- el programa
   config_ejemplo.ini      <- ejemplo de configuración (sin clave real)
evidencias/
   salida_pruebas.txt      <- resultado de correr 3_pruebas.sql
   capturas/               <- capturas del programa
```

---

## Cómo instalarlo

### 1. Lo que se necesita

- MySQL Server 8.0
- Python 3
- La librería para conectarse a MySQL:

```
pip install -r requirements.txt
```

### 2. Crear la base de datos

El proyecto usa 2 usuarios propios. **Root solo se usa una vez**, para crearlos (solo un administrador del servidor puede crear usuarios):

| Usuario | Para qué | Con qué archivos |
|---|---|---|
| `admin_tienda` | Prepara la base (crear tablas, procedimientos, datos) | 1 y 2 |
| `app_tienda` | Lo usa el programa todos los días | `config.ini` |

**Paso 2.1** - Abre `bd/0_usuarios.sql` y **cambia las 2 claves de ejemplo** (`Cambia_Clave_Admin_123` y `Cambia_Esta_Clave_123`) por unas tuyas.

**Paso 2.2** - Corre los archivos **en orden** (desde la carpeta del proyecto, en PowerShell):

```
Get-Content bd\0_usuarios.sql | mysql -u root -p
Get-Content bd\1_crear_base.sql | mysql -u admin_tienda -p
Get-Content bd\2_datos_ejemplo.sql | mysql -u admin_tienda -p
```

Cada uno pide la clave: el primero la de root y los otros dos la de `admin_tienda`.

También se puede con **MySQL Workbench**: abrir cada archivo (File > Open SQL Script) y darle al rayito ⚡, conectado con el usuario que dice la tabla.

> **¿Por qué `0_usuarios.sql` cambia `log_bin_trust_function_creators`?** MySQL 8 trae prendido el registro binario y así solo root puede crear funciones y triggers. Ese ajuste deja que `admin_tienda` los cree sin ser root.

### 3. Configurar la conexión

1. Copia `programa/config_ejemplo.ini` y ponle de nombre `config.ini`
2. En `clave` escribe la clave de `app_tienda` que pusiste en el paso 2

`config.ini` **no se sube a GitHub** (está en `.gitignore`), así la clave no queda publicada.

### 4. Correr el programa

```
cd programa
python tienda.py
```

---

## Cómo usar el programa

Al abrir sale el menú con estas opciones:

| Opción | Para qué sirve |
|---|---|
| 1. Categorías | Agregar, modificar y desactivar categorías |
| 2. Artículos | Agregar, buscar, modificar y desactivar artículos |
| 3. Variantes y existencias | Agregar tallas/colores a un artículo y ver cuántas piezas hay |
| 4. Recepción de mercancía | Registrar lo que llega (sube la existencia) |
| 5. Ventas | Crear una venta, agregar/quitar artículos y confirmarla |
| 6. Pagos | Registrar el pago de una venta confirmada |
| 7. Consultas e informes | Ventas del día, ingresos, más vendidos, existencias, por reabastecer |
| Salir | Cierra el programa |

Para modificar algo: se da clic en el renglón de la tabla, se cambian los datos y se presiona **Guardar cambios**.
Para desactivar: se quita la palomita de **Activo** y se guarda.

Si algo no se puede hacer (por ejemplo no alcanza la existencia), sale una ventanita con el motivo.

### Demostración (flujo completo)

1. **Artículos / Variantes:** revisar el catálogo
2. **Recepción de mercancía:** elegir una variante, poner cantidad y registrar
3. **Variantes y existencias:** ver que la existencia subió
4. **Ventas:** `+ Nueva venta` → elegir artículo y cantidad → `Agregar` → `Confirmar venta`
5. **Pagos:** clic en la venta pendiente → elegir método → `Registrar pago`
6. **Consultas e informes:** ver los ingresos del día

![Ventas](evidencias/capturas/5_ventas_confirmada.png)

---

## Supuestos (decisiones que tomé)

- Todo artículo se vende por **variantes**. Si no tiene talla o color se guarda `Unica` y `Sin color` (por ejemplo el termo).
- La variante puede tener **su propio precio**. Si se deja vacío, usa el precio del artículo.
- La **existencia** se guarda en la variante. Solo cambia con recepciones (sube) y al confirmar ventas (baja).
- Una venta empieza en **CAPTURA**: ahí se pueden agregar, cambiar o quitar artículos. Al confirmarla pasa a **CONFIRMADA** y ya no se puede cambiar.
- La existencia se revisa al **confirmar**, no al agregar. Si falta de un solo artículo, no se confirma nada.
- Al confirmar se copian el nombre, la talla, el color y el precio al detalle de la venta, para que las ventas viejas no cambien si después se cambia el catálogo.
- Solo hay **un pago por venta**, debe ser **exacto** al total y solo se pueden pagar ventas confirmadas. La fecha del pago es el momento en que se registra.
- **Ingresos** = suma de los pagos (una venta confirmada sin pagar no cuenta como ingreso).
- **No se borra nada:** categorías, artículos y variantes se desactivan. Si la categoría o el artículo están desactivados, sus variantes ya no se pueden vender ni recibir, pero su historial se sigue viendo.
- **Por reabastecer** = variantes con 3 piezas o menos.
- Las ventas son de mostrador, no se piden datos del cliente.

---

## Diagrama entidad-relación

```mermaid
erDiagram
    CATEGORIAS ||--o{ ARTICULOS : "tiene"
    ARTICULOS ||--o{ VARIANTES : "tiene"
    VARIANTES ||--o{ RECEPCIONES : "recibe"
    VARIANTES ||--o{ DETALLE_VENTA : "se vende en"
    VENTAS ||--o{ DETALLE_VENTA : "contiene"
    VENTAS ||--o| PAGOS : "se paga con"

    CATEGORIAS {
        int id_categoria PK
        varchar nombre UK
        tinyint activo
    }
    ARTICULOS {
        int id_articulo PK
        varchar nombre
        varchar descripcion
        int id_categoria FK
        varchar marca
        decimal precio
        tinyint activo
    }
    VARIANTES {
        int id_variante PK
        int id_articulo FK
        varchar talla
        varchar color
        decimal precio "NULL = usa el del articulo"
        int existencia
        tinyint activo
    }
    RECEPCIONES {
        int id_recepcion PK
        datetime fecha
        int id_variante FK
        int cantidad
        varchar nota
    }
    VENTAS {
        int id_venta PK
        datetime fecha
        varchar estado "CAPTURA o CONFIRMADA"
        tinyint pagada
    }
    DETALLE_VENTA {
        int id_detalle PK
        int id_venta FK
        int id_variante FK
        varchar articulo
        varchar talla
        varchar color
        int cantidad
        decimal precio_unitario
    }
    PAGOS {
        int id_pago PK
        int id_venta FK "UNIQUE"
        datetime fecha
        decimal importe
        varchar metodo
    }
```

**Relaciones:**

- Una categoría tiene muchos artículos (1 a N).
- Un artículo tiene muchas variantes (1 a N). Una variante es una combinación única de talla y color de un artículo.
- Una variante puede tener muchas recepciones (1 a N).
- Una venta tiene varios renglones en `detalle_venta` y cada renglón es de una variante. Para confirmarla debe tener al menos uno.
- Una venta tiene **cero o un** pago (`id_venta` es UNIQUE en `pagos`).

**Cómo evito repetir información:**

- El nombre de la categoría solo está en `categorias`; los artículos guardan el `id_categoria`.
- La talla, el color y la existencia solo están en `variantes`.
- El total de la venta **no se guarda**: se calcula con la función `fn_total_venta`.
- La única copia a propósito es en `detalle_venta` (nombre, talla, color y precio), porque las ventas confirmadas deben conservar lo que se cobró aunque cambie el catálogo.

**Restricciones principales:** llaves primarias y foráneas en todas las tablas, `UNIQUE` en nombre de categoría, en (artículo, talla, color) y en el pago por venta, y `CHECK` para precios ≥ 0, cantidades > 0, existencia ≥ 0, estado y método de pago.

---

## Objetos de la base de datos

### Usuarios

Archivo: `bd/0_usuarios.sql` (es lo único que se corre con root, una sola vez).

**`admin_tienda@localhost`** - prepara la base

- Permisos: `ALL PRIVILEGES` **solo** en `tienda_deportiva`.
- **Puede:** crear y borrar la base `tienda_deportiva`, sus tablas, vistas, procedimientos, funciones y triggers, y cargar datos.
- **No puede:** entrar a otras bases, crear usuarios ni administrar el servidor.
- Los procedimientos y triggers se ejecutan a su nombre (`DEFINER`), por eso no hay que borrarlo.

**`app_tienda@localhost`** - lo usa el programa

- Permisos: `SELECT` y `EXECUTE` **solo** en `tienda_deportiva`.
- **Puede:** leer tablas y vistas, y usar los procedimientos y funciones.
- **No puede:** hacer INSERT, UPDATE o DELETE directo, crear o borrar tablas, entrar a otras bases ni crear usuarios.
- Todo lo que guarda o cambia lo hace por medio de los procedimientos.
- El programa no deja conectarse con `root` ni con `admin_tienda`: si se ponen en `config.ini`, muestra un error.

### Vistas

| Vista | Qué muestra | Dónde la usa el programa |
|---|---|---|
| `vw_articulos` | Artículos con el nombre de su categoría | Artículos |
| `vw_existencias` | Existencias por talla y color, precio y si está disponible | Variantes, Recepción, Ventas, Informes |
| `vw_reabastecer` | Variantes con 3 piezas o menos | Informes |
| `vw_recepciones` | Historial de recepciones | Recepción de mercancía |
| `vw_ventas` | Ventas con estado, cobro, total y pago | Ventas, Pagos, Informes |
| `vw_detalle_ventas` | Detalle legible de cada venta | Ventas |
| `vw_ingresos_por_dia` | Pagos e ingresos por día | Informes |
| `vw_articulos_vendidos` | Piezas vendidas en ventas confirmadas | Informes (más vendidos) |

### Funciones

| Función | Qué regresa |
|---|---|
| `fn_total_venta(id_venta)` | Total de una venta (cantidad × precio de cada renglón). Si no tiene renglones regresa 0 |
| `fn_ingresos_periodo(fecha_inicio, fecha_fin)` | Suma de los pagos entre dos fechas. Para un solo día se pone la misma fecha dos veces. Si no hay pagos regresa 0 |

### Procedimientos almacenados

| Procedimiento | Qué hace |
|---|---|
| `sp_agregar_categoria` / `sp_editar_categoria` | Alta y modificación (o desactivación) de categorías |
| `sp_agregar_articulo` / `sp_editar_articulo` | Alta y modificación de artículos. Rechaza nombre vacío y precio negativo |
| `sp_agregar_variante` / `sp_editar_variante` | Alta y modificación de variantes. No deja repetir talla y color |
| `sp_registrar_recepcion` | Registra mercancía recibida |
| `sp_nueva_venta` | Crea una venta vacía y regresa su número |
| `sp_agregar_a_venta` / `sp_quitar_de_venta` | Agrega, cambia la cantidad o quita artículos de una venta en captura |
| `sp_confirmar_venta` | Revisa existencias de **todos** los artículos, guarda precios y descuenta. Usa transacción: si algo falla hace ROLLBACK y no descuenta nada |
| `sp_registrar_pago` | Registra el pago dentro de una transacción |

Cuando hay un error, los procedimientos mandan un mensaje con `SIGNAL` y el programa lo muestra.

### Triggers

| Trigger | Se activa | Qué hace | Cómo se probó |
|---|---|---|---|
| `trg_recepcion_validar` | ANTES de insertar en `recepciones` | Rechaza cantidad 0 o negativa y variantes desactivadas | P08 |
| `trg_recepcion_sumar` | DESPUÉS de insertar en `recepciones` | Suma la cantidad a la existencia de la variante | P07, P09 |
| `trg_pago_validar` | ANTES de insertar en `pagos` | Rechaza venta inexistente, no confirmada, ya pagada o importe distinto al total | P17, P21 |
| `trg_pago_marcar` | DESPUÉS de insertar en `pagos` | Marca la venta como pagada (`pagada = 1`) | P16 |

---

## Pruebas

- Matriz de pruebas con resultados: [pruebas.md](pruebas.md)
- Salida completa de las pruebas de la base: [evidencias/salida_pruebas.txt](evidencias/salida_pruebas.txt)
- Capturas del programa: [evidencias/capturas](evidencias/capturas)

Para repetir las pruebas de la base (con el usuario `app_tienda`, en una base recién creada):

```
Get-Content bd\3_pruebas.sql | mysql -u app_tienda -p --force -t -vv tienda_deportiva
```

Después se vuelven a correr `1_crear_base.sql` y `2_datos_ejemplo.sql` con `admin_tienda` para dejar la base limpia (el archivo 0 no se repite).
