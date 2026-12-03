# Requerimientos del proyecto: Sistema para una tienda deportiva

## 1. Solicitud del cliente

> Soy la persona dueña de **Deportes en Juego**, una tienda de barrio donde vendemos ropa, calzado, balones y accesorios para distintas actividades deportivas. Actualmente anotamos las ventas y las existencias en hojas de cálculo. A veces no sabemos qué tallas quedan, se nos dificulta revisar qué productos se venden más y al cierre no siempre podemos comprobar cuánto dinero ingresó.
>
> Necesito un programa sencillo para registrar los productos que ofrecemos, controlar las mercancías que recibimos y anotar las ventas y sus pagos. También quiero consultar rápidamente la existencia por talla y color. No necesito una aplicación con diseño sofisticado: me sirve una ventana o un programa que funcione desde una consola, siempre que sea fácil de entender y no permita guardar información incompleta o incoherente.

El sistema debe ayudar al negocio a organizar el catálogo, las entradas de mercancía, las existencias, las ventas y los pagos. El proyecto es académico: el alumno debe decidir cómo organizar la información y construir la solución a partir de estas necesidades.

## 2. Cómo trabaja el negocio

1. La tienda mantiene un catálogo de artículos, por ejemplo, camisetas, tenis, balones, guantes, mochilas y accesorios para entrenamiento.
2. Un artículo puede tener variantes, como talla y color. Cada combinación que se venda por separado debe poder identificarse y tener su propio precio y existencia.
3. Cuando llega mercancía, el encargado registra los artículos y variantes recibidos y sus cantidades. Las existencias aumentan con cada recepción registrada.
4. Cuando una persona compra, el empleado abre una venta y agrega uno o varios artículos con sus cantidades. Antes de confirmarla, puede revisar el detalle y el total.
5. Solo se puede confirmar una venta si hay existencias suficientes de cada variante solicitada. Al confirmarse, las cantidades vendidas se descuentan del inventario.
6. El precio vigente del artículo o variante se aplica al momento de confirmar la venta. Si más adelante cambia el precio, las ventas anteriores deben conservar el importe acordado.
7. El negocio registra un pago por venta con fecha, importe y método utilizado (efectivo, tarjeta o transferencia). Para este proyecto, cada venta se paga en una sola operación.
8. La persona dueña consulta las existencias, las ventas del día, los artículos más vendidos y los ingresos de un día o periodo.

## 3. Necesidades funcionales

### 3.1 Catálogo de artículos y variantes

- Dar de alta, consultar, modificar y desactivar categorías y artículos.
- Cada artículo debe tener nombre, descripción breve, categoría, marca cuando corresponda, precio vigente y disponibilidad.
- Registrar los datos que permitan distinguir una variante, por ejemplo, talla y color. La variante debe ser identificable aunque el producto no tenga talla o color.
- Cada variante vendible debe manejar su propia existencia y, cuando corresponda, su precio.
- No aceptar precios negativos ni agregar artículos o variantes desactivados a ventas nuevas.
- Al confirmar una venta, conservar el nombre, la variante y el precio acordados en esa operación. Un cambio posterior al catálogo no debe alterar ventas anteriores.
- Consultar y buscar artículos por nombre, categoría, marca, talla o color, y mostrar las existencias disponibles por variante.
- El alumno puede elegir los deportes o categorías de ejemplo y debe incluir datos suficientes para demostrar productos con variantes y sin ellas.

### 3.2 Recepción de mercancía y existencias

- Registrar una recepción de mercancía con fecha, artículo o variante y cantidad recibida. Puede incluir una nota breve de referencia.
- La cantidad recibida debe ser mayor que cero y el artículo o variante debe estar disponible en el catálogo.
- Al registrar una recepción válida, las existencias de esa variante deben aumentar por la cantidad recibida.
- Consultar el historial de recepciones y las existencias actuales por artículo, talla y color.
- No se requiere administrar proveedores, compras a crédito, costos de importación ni devoluciones a proveedor; esos temas quedan fuera del alcance.

### 3.3 Ventas

- Crear una venta y agregar uno o varios artículos o variantes con cantidades positivas.
- Consultar el detalle de una venta: fecha, productos, variantes, cantidades, precios aplicados, total, estado e información de pago, si existe.
- Permitir revisar y corregir una venta mientras se encuentra en captura. Una vez confirmada, sus productos, cantidades y precios deben quedar bloqueados.
- Confirmar una venta únicamente si hay existencias suficientes para todas las variantes solicitadas.
- Al confirmar la venta, descontar las cantidades de las existencias correspondientes. Si no alcanza el inventario para una variante, no se debe confirmar parcialmente la venta.
- Buscar ventas por fecha, estado o número de venta.
- La venta puede ser de mostrador; no es necesario solicitar datos personales de quien compra.

### 3.4 Pagos e informes

- Registrar un único pago por venta con fecha, importe y método (efectivo, tarjeta o transferencia).
- No permitir pagar una venta inexistente, registrar un segundo pago para la misma venta ni guardar un pago por un importe distinto del total que debe cobrarse.
- Una venta pagada debe quedar identificada como pagada. Una venta sin pago debe seguir apareciendo como pendiente de cobro.
- Consultar el total de ingresos por día y por intervalo de fechas, así como el importe total de una venta.
- Consultar los artículos más vendidos en un periodo y las existencias actuales por talla y color.
- Los informes deben poder revisarse desde el programa; no basta con mostrar consultas ejecutadas manualmente en una consola de base de datos.

## 4. Reglas que el sistema debe respetar

- Cada variante que se venda por separado debe tener una identificación clara para controlar su precio y existencia.
- Cada recepción de mercancía debe corresponder a un artículo o variante válida y tener una cantidad positiva.
- Cada venta confirmada debe incluir al menos un artículo y cantidades positivas.
- No se debe confirmar una venta si las existencias son insuficientes. El inventario no puede quedar negativo.
- Los precios e importes no pueden ser negativos; el total cobrado debe corresponder a los artículos, variantes, cantidades y precios guardados al confirmar la venta.
- Una venta confirmada debe conservar el precio aplicado aunque después cambie el precio del catálogo.
- Los datos relacionados deben conservar su consistencia. Por ejemplo, no debe quedar un detalle de venta sin venta, una recepción sin producto o un pago sin venta.
- Los registros históricos de recepciones, ventas y pagos deben conservarse aunque un artículo o categoría deje de ofrecerse.
- El sistema debe informar al usuario cuando una operación no se pueda completar y explicar la causa con un mensaje comprensible.
- El alumno puede agregar decisiones razonables para completar detalles no especificados, pero debe anotarlas en una sección de supuestos y mantenerlas coherentes en el modelo, programa y pruebas.

## 5. Encargo académico y entregables

El alumno implementará una solución completa a partir de la descripción del cliente. **Este documento no proporciona un esquema de base de datos ni un diagrama ya resuelto:** definir las entidades, atributos, relaciones, claves y restricciones forma parte del trabajo.

1. **Base de datos completa:** diseñar e implementar la base de datos necesaria para cubrir las necesidades y reglas de este documento. Debe incluir datos de ejemplo suficientes para demostrar el funcionamiento. No se acepta entregar únicamente un diagrama o tablas sin relaciones y restricciones.
2. **Diagrama entidad-relación:** elaborar un diagrama legible que corresponda con la base implementada. Debe identificar entidades, atributos relevantes, claves, relaciones y cardinalidades. Explicar brevemente las decisiones de diseño y cómo se evita guardar innecesariamente la misma información varias veces.
3. **Programa CRUD:** crear, consultar, actualizar y retirar o desactivar registros según corresponda. El programa debe conectarse a la base de datos y permitir operar, como mínimo, con categorías, artículos, variantes, recepciones de mercancía y ventas; también debe permitir registrar pagos.
4. **Menú inicial:** al iniciar, presentar opciones claras para las operaciones principales. Por ejemplo: categorías y artículos, variantes y existencias, recepción de mercancía, ventas, pagos, consultas e informes, y salir. El menú puede ser gráfico o de línea de comandos (CLI); **no es obligatorio crear una interfaz visual**.
5. **Consultas e informes:** incluir las consultas necesarias para el trabajo diario y los informes indicados en la sección 3, accesibles desde el programa.
6. **Pruebas y documentación:** entregar esta matriz de pruebas completada con resultados, instrucciones para instalar o ejecutar el proyecto, pasos para preparar la base y una explicación breve de cómo usar el programa.
7. **Demostración:** mostrar el flujo completo: revisar el catálogo, registrar mercancía recibida de una variante, consultar existencias, crear y confirmar una venta, registrar el pago y consultar los ingresos.

Se puede elegir el lenguaje de programación. Para la base de datos se recomienda utilizar **MySQL o MariaDB**, de modo que se puedan demostrar los objetos de base de datos vistos en clase. Si se elige otro motor, se debe confirmar previamente con el docente que permite implementar y evaluar todos los requisitos obligatorios siguientes.

## 6. Requisitos técnicos obligatorios de la base de datos

Aunque el cliente describió sus necesidades sin términos técnicos, el proyecto académico debe incluir también todos los siguientes elementos. **No son opcionales y deben estar implementados y demostrados.** El alumno decidirá sus nombres y diseño; los ejemplos de propósito no constituyen una solución de esquema.

### 6.1 Usuario de aplicación y permisos

- Crear un usuario de base de datos exclusivo para que el programa se conecte al proyecto.
- La cuenta de conexión debe tener privilegios limitados al uso requerido por esta aplicación y a la base de datos del proyecto; no debe tener permisos administrativos sobre el servidor ni acceso a otras bases.
- El programa no puede conectarse como `root` ni con otra cuenta administradora.
- Entregar evidencia de que la aplicación funciona con el usuario limitado y explicar qué acciones puede realizar esa cuenta.
- No publicar contraseñas reales en el código ni en el repositorio. La configuración de conexión debe poder proporcionarse de forma local y segura.

### 6.2 Vistas para consultas

- Crear y utilizar vistas de base de datos para las consultas de lectura e informes principales que consume el programa.
- Como mínimo, usar vistas para consultar el detalle legible de ventas (incluyendo artículos, variantes, cantidades, precios, estado e importes), las existencias por talla y color, y la información de ingresos y artículos vendidos.
- El programa debe consultar esas vistas para mostrar dichos datos; no basta con crearlas y dejarlas sin uso.

### 6.3 Procedimientos almacenados para inserciones y actualizaciones

- Crear procedimientos almacenados para insertar y actualizar datos del negocio.
- Utilizar los procedimientos desde el programa para las operaciones de alta y modificación de, al menos, artículos, variantes y recepciones de mercancía, así como para crear y confirmar ventas.
- El procedimiento que confirma una venta debe comprobar las existencias de cada variante y descontarlas de forma consistente, de modo que no se confirme parcialmente si falta algún artículo.
- Cada procedimiento debe recibir los datos necesarios, aplicar o proteger las reglas correspondientes y comunicar errores de forma que el programa no informe éxito cuando la operación falló.
- El alumno debe demostrar al menos una inserción y una actualización realizadas por medio de estos procedimientos.

### 6.4 Funciones almacenadas para obtener datos específicos

- Crear y utilizar funciones almacenadas para obtener valores concretos que necesita el negocio.
- Como mínimo, incluir una función que obtenga el total de una venta y otra que obtenga el total de ingresos para una fecha o periodo definido.
- Utilizar esas funciones desde las consultas o el programa, y probar sus resultados con datos conocidos.

### 6.5 Triggers para automatizar reglas

- Crear y utilizar triggers para automatizar al menos una regla o tarea repetitiva del negocio y mantener consistentes los datos.
- Incluir un trigger que, al registrarse una recepción válida de mercancía, aumente las existencias de la variante correspondiente por la cantidad recibida.
- Incluir también un trigger que, al registrarse correctamente el único pago de una venta, actualice el estado o indicador de cobro de esa venta.
- El comportamiento debe ser seguro ante recepciones inválidas, pagos duplicados o pagos inválidos y no debe dejar información de inventario o cobro inconsistente.
- Documentar qué evento activa cada trigger, qué modifica y cómo se probó. Un trigger creado pero no demostrado no satisface el requisito.

### 6.6 Calidad y seguridad del acceso

- Validar los datos ingresados y usar consultas parametrizadas o el mecanismo equivalente del lenguaje elegido; no concatenar valores de usuario para construir instrucciones SQL.
- Manejar las operaciones que modifican varios datos relacionados de forma consistente, de modo que un error no deje una venta o un pago parcialmente registrado.
- Separar la creación y preparación de la base de datos de la cuenta que utiliza la aplicación en su operación cotidiana.

## 7. Matriz de pruebas obligatoria

El alumno debe ejecutar cada prueba, indicar el resultado obtenido y marcar **Aprobada** o **No aprobada**. Adjuntar evidencia apropiada (captura, salida de consola o consulta de verificación), sin incluir contraseñas. Si una regla se implementa de manera distinta, explicar el equivalente y demostrarlo.

| ID | Escenario y pasos | Resultado esperado | Resultado obtenido / evidencia | Estado |
|---|---|---|---|---|
| P01 | Iniciar el programa con la configuración de base de datos entregada. | El programa conecta usando el usuario de aplicación y muestra el menú inicial. |  |  |
| P02 | Revisar los permisos del usuario de aplicación e intentar conectarse con él a otra base no autorizada o ejecutar una acción administrativa. | El acceso al proyecto funciona; el acceso ajeno o la acción administrativa es denegado. No se usa `root` desde el programa. |  |  |
| P03 | Registrar una categoría y consultarla. | La categoría se guarda una sola vez y puede localizarse con sus datos. |  |  |
| P04 | Registrar un artículo deportivo y una variante de talla/color con precio válido; después modificar su precio. | El artículo y la variante se guardan y el catálogo muestra el precio actualizado sin duplicar registros. |  |  |
| P05 | Intentar guardar un artículo sin un dato obligatorio o con precio negativo. | La operación se rechaza con un mensaje comprensible y no se guarda información inválida. |  |  |
| P06 | Registrar dos variantes de un mismo artículo con tallas o colores diferentes. | Cada variante se identifica por separado y puede consultarse con su precio y existencia propios. |  |  |
| P07 | Registrar una recepción válida para una variante disponible. | La recepción queda registrada y el trigger aumenta las existencias exactamente por la cantidad recibida. |  |  |
| P08 | Intentar registrar una recepción con cantidad cero/negativa o para una variante desactivada. | La operación se rechaza y las existencias no cambian. |  |  |
| P09 | Consultar las existencias después de registrar recepciones para varias tallas o colores. | La vista de existencias muestra la cantidad correcta para cada variante. |  |  |
| P10 | Crear una venta con dos variantes disponibles y cantidades positivas. | La venta guarda sus artículos, variantes, cantidades y precios; todavía no descuenta existencias hasta confirmarse. |  |  |
| P11 | Confirmar una venta cuyas cantidades están cubiertas por el inventario. | La venta se confirma y las existencias de cada variante disminuyen correctamente. |  |  |
| P12 | Intentar confirmar una venta con cantidad mayor que la existencia de una variante. | La venta no se confirma, ninguna variante queda descontada parcialmente y el programa informa cuál no tiene suficiente existencia. |  |  |
| P13 | Cambiar el precio de una variante después de confirmar una venta anterior. | El catálogo muestra el nuevo precio y la venta anterior conserva el precio y total originalmente acordados. |  |  |
| P14 | Intentar agregar a una venta una variante desactivada, una cantidad cero/negativa o confirmar una venta sin artículos. | La operación inválida se rechaza con un mensaje claro y no cambia el inventario. |  |  |
| P15 | Consultar desde el programa el detalle de una venta y las existencias por talla y color. | Los datos se obtienen mediante las vistas correspondientes y presentan artículos, variantes, cantidades, precios, estado y total correctamente. |  |  |
| P16 | Registrar el pago exacto de una venta confirmada. | El pago se guarda una sola vez y el trigger marca la venta como pagada. |  |  |
| P17 | Intentar pagar una venta inexistente, pagar un importe distinto o registrar un segundo pago para la misma venta. | Cada caso inválido es rechazado; no aparecen pagos duplicados ni una venta falsamente pagada. |  |  |
| P18 | Comparar el total de una venta y los ingresos de un día con cálculos manuales a partir de los datos de prueba. | Las funciones almacenadas devuelven exactamente los totales esperados, incluso si no hay pagos en el periodo. |  |  |
| P19 | Consultar desde el menú los ingresos por periodo, los artículos más vendidos y las variantes por reabastecer. | Los resultados corresponden a los datos registrados y se obtienen mediante las vistas definidas para esos informes. |  |  |
| P20 | Desactivar un artículo o categoría que tenga recepciones o ventas históricas. | El artículo deja de ofrecerse en operaciones nuevas, pero su historial de mercancía y ventas permanece consultable. |  |  |
| P21 | Forzar o simular un error durante la confirmación de una venta con varias variantes o durante el registro de un pago. | No quedan descuentos parciales, pagos huérfanos ni datos inconsistentes; el programa informa que la operación falló. |  |  |
| P22 | Introducir texto con comillas o caracteres inesperados en un campo de búsqueda o captura. | El dato se maneja de forma segura: no altera la consulta ni permite ejecutar instrucciones SQL no solicitadas. |  |  |
| P23 | Salir del programa y volver a iniciarlo; consultar los artículos, recepciones y ventas creados. | Los datos persisten y pueden consultarse nuevamente. |  |  |

**Criterio para aprobar las pruebas:** todas las pruebas deben estar ejecutadas y documentadas; P01–P02 y P06–P19 son obligatorias y deben aprobarse. Cualquier prueba no aprobada debe acompañarse de una explicación y una propuesta de corrección. La calificación también considera la calidad de las evidencias y la demostración.

## 8. Rúbrica de evaluación

| Criterio | Puntaje | Excelente | Satisfactorio | Insuficiente |
|---|---:|---|---|---|
| Análisis de requerimientos y reglas del negocio | 10 | Resuelve las necesidades y reglas de forma completa; documenta supuestos coherentes para artículos y variantes. (9–10) | Cubre lo principal con omisiones menores o supuestos poco explicados. (6–8) | Faltan necesidades esenciales o las decisiones se contradicen. (0–5) |
| Modelo entidad-relación | 12 | Diagrama legible, relaciones y cardinalidades correctas, claves y decisiones justificadas. (11–12) | Diagrama entendible con errores menores que no impiden la implementación. (7–10) | Diagrama incompleto, difícil de leer o no corresponde con la base. (0–6) |
| Base de datos e integridad | 15 | Base completa, relaciones y restricciones adecuadas; conserva historial y controla existencias por variante. (14–15) | Base funcional con algunas restricciones o decisiones de integridad incompletas. (9–13) | Estructura incompleta o datos inconsistentes; no cubre el flujo del negocio. (0–8) |
| CRUD, menú y funcionalidad del programa | 15 | Menú claro; CRUD y flujo de catálogo, variantes, recepciones, ventas, pagos e informes funcionan de principio a fin. (14–15) | Funciones principales disponibles, con fallas menores o navegación poco clara. (9–13) | El programa no permite completar el flujo principal o no se conecta a la base. (0–8) |
| Usuario de aplicación y seguridad de acceso | 8 | El programa usa una cuenta exclusiva y de privilegios mínimos; demuestra permisos permitidos y denegados; no expone secretos. (8) | Cuenta separada de `root`, pero permisos o evidencia requieren ajustes. (5–7) | Usa `root`/administrador, comparte accesos indebidos o no demuestra el requisito. (0–4) |
| Vistas utilizadas por el programa | 8 | Vistas adecuadas para ventas, existencias por variante e informes; el programa las consume y se demuestra su uso. (8) | Vistas implementadas y usadas parcialmente o con cobertura limitada. (5–7) | No existen, no se usan desde el programa o no producen información correcta. (0–4) |
| Procedimientos almacenados | 8 | Procedimientos de inserción y actualización integrados al programa; la confirmación controla existencias y errores. (8) | Procedimientos funcionales pero incompletos o usados en pocas operaciones. (5–7) | No existen, no cubren inserción y actualización o el programa no los usa. (0–4) |
| Funciones almacenadas | 7 | Funciones de total por venta e ingresos por periodo correctas, invocadas y probadas. (7) | Funciones presentes con cobertura o uso parcial. (4–6) | No existen, arrojan resultados incorrectos o no se utilizan. (0–3) |
| Triggers y consistencia transaccional | 7 | Triggers requeridos probados; recepciones, pagos e inventario por variante quedan consistentes ante errores. (7) | Triggers implementados con demostración limitada o manejo parcial de errores. (4–6) | No existen, no se activan correctamente o dejan datos inconsistentes. (0–3) |
| Matriz de pruebas y demostración | 7 | Ejecuta y evidencia todas las pruebas, especialmente las obligatorias; demuestra el flujo completo. (7) | Matriz mayormente completa con evidencias parciales o una demostración incompleta. (4–6) | Matriz vacía, sin evidencias o no demuestra el funcionamiento. (0–3) |
| Documentación y ejecución | 3 | Instrucciones claras permiten preparar y ejecutar el proyecto; incluye supuestos y decisiones. (3) | Instrucciones utilizables con alguna aclaración pendiente. (2) | No hay instrucciones suficientes para ejecutar o evaluar. (0–1) |
| **Total** | **100** |  |  |  |

### Interpretación sugerida

- **90–100:** proyecto completo, consistente y bien demostrado.
- **80–89:** cumple los objetivos principales; requiere correcciones menores.
- **70–79:** cumple parcialmente; hay omisiones relevantes que deben corregirse.
- **Menos de 70:** no demuestra todavía los requisitos mínimos del proyecto.

Los requisitos técnicos obligatorios de la sección 6 deben estar presentes para considerar el proyecto completo. Un requisito omitido o no demostrado obtiene el puntaje indicado como insuficiente en su criterio, aunque el programa tenga una interfaz atractiva.

## 9. Plan de trabajo y plazo

El proyecto debe completarse y entregarse **en un máximo de cuatro semanas**. Se recomienda organizar el trabajo así:

| Semana | Trabajo esperado |
|---|---|
| 1 | Analizar las necesidades, documentar supuestos, diseñar el diagrama entidad-relación e implementar la estructura inicial de la base de datos. |
| 2 | Completar relaciones, restricciones y datos de prueba; implementar y probar vistas, procedimientos, funciones y triggers. |
| 3 | Construir el programa y menú (se recomienda CLI para mantener el alcance), conectar con el usuario limitado y completar las operaciones CRUD y consultas principales. |
| 4 | Ejecutar la matriz de pruebas, corregir errores, preparar documentación, organizar el repositorio y realizar la demostración final. |

Para cumplir el plazo, se debe priorizar el flujo básico descrito en este documento. No se requiere desarrollar una tienda en línea ni agregar funciones no solicitadas, como carrito de compras web, pagos por internet, envíos, administración de sucursales, proveedores, compras a crédito, nómina, facturación o una interfaz visual avanzada.

## 10. Paquete de entrega

- Entregar el proyecto en un repositorio de GitHub. Compartir la URL con el docente y asegurarse de que tenga acceso para revisar el contenido. El repositorio debe incluir el código fuente del programa y sus instrucciones de ejecución.
- Archivos necesarios para crear y preparar la base de datos, incluyendo la cuenta de aplicación con sus permisos, las vistas, procedimientos, funciones y triggers.
- Diagrama entidad-relación actualizado.
- Datos de prueba no sensibles.
- Matriz de pruebas completada y evidencias.
- Documento breve con supuestos, instrucciones, credenciales de prueba entregadas de forma segura y explicación de los objetos de base de datos obligatorios.

El repositorio debe contener todo lo necesario para revisar y ejecutar el proyecto, organizado de forma clara. No incluyas contraseñas reales, credenciales ni información personal de clientes en el código, archivos de configuración o historial de Git. Para la demostración, utiliza registros ficticios y credenciales de prueba que puedan cambiarse y entrégalas de forma segura, fuera del repositorio.

La documentación descriptiva y de uso del proyecto —incluidos los supuestos, instrucciones de instalación y ejecución, preparación de la base de datos y explicación de los objetos implementados— debe escribirse en un archivo `README.md` (readme.md) ubicado en la raíz del repositorio de GitHub. El diagrama entidad-relación, los archivos de base de datos y la matriz de pruebas pueden entregarse como archivos independientes, claramente organizados y enlazados desde el README.

## Fecha límite de entrega

El proyecto debe entregarse a más tardar el **viernes 04 de diciembre de 2026**.
