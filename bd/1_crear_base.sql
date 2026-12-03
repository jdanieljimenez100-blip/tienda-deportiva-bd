-- =====================================================
--  Proyecto: Tienda deportiva "Deportes en Juego"
--  Archivo 1: crea la base de datos completa
--    - tablas
--    - funciones
--    - vistas
--    - procedimientos almacenados
--    - triggers
--  Se corre con admin_tienda (NO con root), despues del archivo 0
-- =====================================================

DROP DATABASE IF EXISTS tienda_deportiva;
CREATE DATABASE tienda_deportiva CHARACTER SET utf8mb4;
USE tienda_deportiva;


-- =====================================================
--  TABLAS
-- =====================================================

-- Categorias de productos (Futbol, Running, etc.)
CREATE TABLE categorias (
  id_categoria INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE,
  activo TINYINT NOT NULL DEFAULT 1
);

-- Articulos del catalogo
CREATE TABLE articulos (
  id_articulo INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  descripcion VARCHAR(200),
  id_categoria INT NOT NULL,
  marca VARCHAR(50),
  precio DECIMAL(10,2) NOT NULL,
  activo TINYINT NOT NULL DEFAULT 1,
  FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria),
  CHECK (precio >= 0)
);

-- Variantes: cada combinacion de talla y color de un articulo
-- Si no tiene talla o color se guarda 'Unica' y 'Sin color'
-- Si precio es NULL se usa el precio del articulo
CREATE TABLE variantes (
  id_variante INT AUTO_INCREMENT PRIMARY KEY,
  id_articulo INT NOT NULL,
  talla VARCHAR(10) NOT NULL DEFAULT 'Unica',
  color VARCHAR(30) NOT NULL DEFAULT 'Sin color',
  precio DECIMAL(10,2) NULL,
  existencia INT NOT NULL DEFAULT 0,
  activo TINYINT NOT NULL DEFAULT 1,
  FOREIGN KEY (id_articulo) REFERENCES articulos(id_articulo),
  UNIQUE (id_articulo, talla, color),
  CHECK (precio >= 0),
  CHECK (existencia >= 0)
);

-- Recepciones de mercancia (cuando llega producto a la tienda)
CREATE TABLE recepciones (
  id_recepcion INT AUTO_INCREMENT PRIMARY KEY,
  fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_variante INT NOT NULL,
  cantidad INT NOT NULL,
  nota VARCHAR(100),
  FOREIGN KEY (id_variante) REFERENCES variantes(id_variante),
  CHECK (cantidad > 0)
);

-- Ventas
-- estado: CAPTURA (se esta armando) o CONFIRMADA
-- pagada: 0 = pendiente de cobro, 1 = pagada (la cambia un trigger)
CREATE TABLE ventas (
  id_venta INT AUTO_INCREMENT PRIMARY KEY,
  fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado VARCHAR(15) NOT NULL DEFAULT 'CAPTURA',
  pagada TINYINT NOT NULL DEFAULT 0,
  CHECK (estado IN ('CAPTURA', 'CONFIRMADA'))
);

-- Detalle de venta (los articulos que lleva cada venta)
-- articulo, talla, color y precio se copian aqui a proposito
-- para que la venta no cambie si despues se cambia el catalogo
CREATE TABLE detalle_venta (
  id_detalle INT AUTO_INCREMENT PRIMARY KEY,
  id_venta INT NOT NULL,
  id_variante INT NOT NULL,
  articulo VARCHAR(100) NOT NULL,
  talla VARCHAR(10) NOT NULL,
  color VARCHAR(30) NOT NULL,
  cantidad INT NOT NULL,
  precio_unitario DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (id_venta) REFERENCES ventas(id_venta),
  FOREIGN KEY (id_variante) REFERENCES variantes(id_variante),
  UNIQUE (id_venta, id_variante),
  CHECK (cantidad > 0),
  CHECK (precio_unitario >= 0)
);

-- Pagos (solo uno por venta, por eso id_venta es UNIQUE)
CREATE TABLE pagos (
  id_pago INT AUTO_INCREMENT PRIMARY KEY,
  id_venta INT NOT NULL UNIQUE,
  fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  importe DECIMAL(10,2) NOT NULL,
  metodo VARCHAR(15) NOT NULL,
  FOREIGN KEY (id_venta) REFERENCES ventas(id_venta),
  CHECK (importe > 0),
  CHECK (metodo IN ('Efectivo', 'Tarjeta', 'Transferencia'))
);


-- =====================================================
--  FUNCIONES
-- =====================================================

DELIMITER //

-- Total de una venta (suma de cantidad * precio)
CREATE FUNCTION fn_total_venta(p_id_venta INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(10,2);

  SELECT SUM(cantidad * precio_unitario) INTO v_total
  FROM detalle_venta
  WHERE id_venta = p_id_venta;

  RETURN IFNULL(v_total, 0);
END //

-- Ingresos (pagos cobrados) entre dos fechas
-- para un solo dia se manda la misma fecha dos veces
CREATE FUNCTION fn_ingresos_periodo(p_fecha_inicio DATE, p_fecha_fin DATE)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(10,2);

  SELECT SUM(importe) INTO v_total
  FROM pagos
  WHERE DATE(fecha) BETWEEN p_fecha_inicio AND p_fecha_fin;

  RETURN IFNULL(v_total, 0);
END //

DELIMITER ;


-- =====================================================
--  VISTAS (las usa el programa para consultar)
-- =====================================================

-- Catalogo de articulos con el nombre de su categoria
CREATE VIEW vw_articulos AS
SELECT a.id_articulo, a.nombre AS articulo, a.descripcion, c.nombre AS categoria,
       a.marca, a.precio, IF(a.activo = 1, 'Si', 'No') AS activo
FROM articulos a
JOIN categorias c ON c.id_categoria = a.id_categoria;

-- Existencias por talla y color
-- disponible = 'Si' solo si la variante, el articulo y la categoria estan activos
CREATE VIEW vw_existencias AS
SELECT v.id_variante, a.id_articulo, a.nombre AS articulo, c.nombre AS categoria, a.marca,
       v.talla, v.color,
       IFNULL(v.precio, a.precio) AS precio,
       v.precio AS precio_propio,
       v.existencia,
       IF(v.activo = 1, 'Si', 'No') AS activa,
       IF(v.activo = 1 AND a.activo = 1 AND c.activo = 1, 'Si', 'No') AS disponible
FROM variantes v
JOIN articulos a ON a.id_articulo = v.id_articulo
JOIN categorias c ON c.id_categoria = a.id_categoria;

-- Variantes que ya casi se acaban (3 piezas o menos)
CREATE VIEW vw_reabastecer AS
SELECT id_variante, articulo, talla, color, existencia
FROM vw_existencias
WHERE disponible = 'Si' AND existencia <= 3;

-- Historial de recepciones de mercancia
CREATE VIEW vw_recepciones AS
SELECT r.id_recepcion, r.fecha, r.id_variante, a.nombre AS articulo,
       v.talla, v.color, r.cantidad, r.nota
FROM recepciones r
JOIN variantes v ON v.id_variante = r.id_variante
JOIN articulos a ON a.id_articulo = v.id_articulo;

-- Lista de ventas con su total y su pago
CREATE VIEW vw_ventas AS
SELECT ve.id_venta, ve.fecha, ve.estado,
       CASE
         WHEN ve.pagada = 1 THEN 'Pagada'
         WHEN ve.estado = 'CONFIRMADA' THEN 'Pendiente de cobro'
         ELSE 'En captura'
       END AS cobro,
       fn_total_venta(ve.id_venta) AS total,
       p.metodo, p.fecha AS fecha_pago, p.importe AS importe_pagado
FROM ventas ve
LEFT JOIN pagos p ON p.id_venta = ve.id_venta;

-- Detalle legible de cada venta
CREATE VIEW vw_detalle_ventas AS
SELECT d.id_venta, ve.fecha, ve.estado,
       IF(ve.pagada = 1, 'Pagada', 'Pendiente') AS cobro,
       d.id_variante, d.articulo, d.talla, d.color, d.cantidad, d.precio_unitario,
       d.cantidad * d.precio_unitario AS importe,
       fn_total_venta(d.id_venta) AS total_venta
FROM detalle_venta d
JOIN ventas ve ON ve.id_venta = d.id_venta;

-- Ingresos por dia (suma de pagos)
CREATE VIEW vw_ingresos_por_dia AS
SELECT DATE(fecha) AS dia, COUNT(*) AS num_pagos, SUM(importe) AS ingresos
FROM pagos
GROUP BY DATE(fecha);

-- Articulos vendidos (solo ventas confirmadas), sirve para "los mas vendidos"
CREATE VIEW vw_articulos_vendidos AS
SELECT d.id_venta, DATE(ve.fecha) AS fecha, d.articulo, d.talla, d.color,
       d.cantidad, d.cantidad * d.precio_unitario AS importe
FROM detalle_venta d
JOIN ventas ve ON ve.id_venta = d.id_venta
WHERE ve.estado = 'CONFIRMADA';


-- =====================================================
--  PROCEDIMIENTOS ALMACENADOS
--  (el programa los usa para guardar y modificar datos)
--  Si algo esta mal mandan un error con SIGNAL
-- =====================================================

DELIMITER //

-- ---------- CATEGORIAS ----------

CREATE PROCEDURE sp_agregar_categoria(IN p_nombre VARCHAR(50))
BEGIN
  IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de la categoria es obligatorio';
  END IF;

  IF EXISTS (SELECT * FROM categorias WHERE nombre = TRIM(p_nombre)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe una categoria con ese nombre';
  END IF;

  INSERT INTO categorias (nombre) VALUES (TRIM(p_nombre));
END //

CREATE PROCEDURE sp_editar_categoria(IN p_id INT, IN p_nombre VARCHAR(50), IN p_activo TINYINT)
BEGIN
  IF NOT EXISTS (SELECT * FROM categorias WHERE id_categoria = p_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La categoria no existe';
  END IF;

  IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de la categoria es obligatorio';
  END IF;

  IF EXISTS (SELECT * FROM categorias WHERE nombre = TRIM(p_nombre) AND id_categoria <> p_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe otra categoria con ese nombre';
  END IF;

  UPDATE categorias
  SET nombre = TRIM(p_nombre), activo = IF(p_activo = 1, 1, 0)
  WHERE id_categoria = p_id;
END //


-- ---------- ARTICULOS ----------

CREATE PROCEDURE sp_agregar_articulo(IN p_nombre VARCHAR(100), IN p_descripcion VARCHAR(200),
                                     IN p_id_categoria INT, IN p_marca VARCHAR(50),
                                     IN p_precio DECIMAL(10,2))
BEGIN
  IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del articulo es obligatorio';
  END IF;

  IF p_precio IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio es obligatorio';
  END IF;

  IF p_precio < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio no puede ser negativo';
  END IF;

  IF NOT EXISTS (SELECT * FROM categorias WHERE id_categoria = p_id_categoria AND activo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Elige una categoria que exista y este activa';
  END IF;

  IF EXISTS (SELECT * FROM articulos WHERE nombre = TRIM(p_nombre)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe un articulo con ese nombre';
  END IF;

  INSERT INTO articulos (nombre, descripcion, id_categoria, marca, precio)
  VALUES (TRIM(p_nombre), NULLIF(TRIM(p_descripcion), ''), p_id_categoria,
          NULLIF(TRIM(p_marca), ''), p_precio);
END //

CREATE PROCEDURE sp_editar_articulo(IN p_id INT, IN p_nombre VARCHAR(100), IN p_descripcion VARCHAR(200),
                                    IN p_id_categoria INT, IN p_marca VARCHAR(50),
                                    IN p_precio DECIMAL(10,2), IN p_activo TINYINT)
BEGIN
  IF NOT EXISTS (SELECT * FROM articulos WHERE id_articulo = p_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El articulo no existe';
  END IF;

  IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del articulo es obligatorio';
  END IF;

  IF p_precio IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio es obligatorio';
  END IF;

  IF p_precio < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio no puede ser negativo';
  END IF;

  IF NOT EXISTS (SELECT * FROM categorias WHERE id_categoria = p_id_categoria) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La categoria no existe';
  END IF;

  IF EXISTS (SELECT * FROM articulos WHERE nombre = TRIM(p_nombre) AND id_articulo <> p_id) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe otro articulo con ese nombre';
  END IF;

  UPDATE articulos
  SET nombre = TRIM(p_nombre),
      descripcion = NULLIF(TRIM(p_descripcion), ''),
      id_categoria = p_id_categoria,
      marca = NULLIF(TRIM(p_marca), ''),
      precio = p_precio,
      activo = IF(p_activo = 1, 1, 0)
  WHERE id_articulo = p_id;
END //


-- ---------- VARIANTES ----------

-- p_precio puede ir vacio (NULL) y entonces usa el precio del articulo
CREATE PROCEDURE sp_agregar_variante(IN p_id_articulo INT, IN p_talla VARCHAR(10),
                                     IN p_color VARCHAR(30), IN p_precio DECIMAL(10,2))
BEGIN
  DECLARE v_talla VARCHAR(10);
  DECLARE v_color VARCHAR(30);

  -- si no ponen talla o color se usa 'Unica' y 'Sin color'
  SET v_talla = IFNULL(NULLIF(TRIM(p_talla), ''), 'Unica');
  SET v_color = IFNULL(NULLIF(TRIM(p_color), ''), 'Sin color');

  IF NOT EXISTS (SELECT * FROM articulos WHERE id_articulo = p_id_articulo AND activo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Elige un articulo que exista y este activo';
  END IF;

  IF p_precio < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio no puede ser negativo';
  END IF;

  IF EXISTS (SELECT * FROM variantes
             WHERE id_articulo = p_id_articulo AND talla = v_talla AND color = v_color) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ese articulo ya tiene una variante con esa talla y color';
  END IF;

  INSERT INTO variantes (id_articulo, talla, color, precio)
  VALUES (p_id_articulo, v_talla, v_color, p_precio);
END //

CREATE PROCEDURE sp_editar_variante(IN p_id_variante INT, IN p_talla VARCHAR(10),
                                    IN p_color VARCHAR(30), IN p_precio DECIMAL(10,2),
                                    IN p_activo TINYINT)
BEGIN
  DECLARE v_id_articulo INT;
  DECLARE v_talla VARCHAR(10);
  DECLARE v_color VARCHAR(30);

  SET v_id_articulo = (SELECT id_articulo FROM variantes WHERE id_variante = p_id_variante);
  SET v_talla = IFNULL(NULLIF(TRIM(p_talla), ''), 'Unica');
  SET v_color = IFNULL(NULLIF(TRIM(p_color), ''), 'Sin color');

  IF v_id_articulo IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La variante no existe';
  END IF;

  IF p_precio < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio no puede ser negativo';
  END IF;

  IF EXISTS (SELECT * FROM variantes
             WHERE id_articulo = v_id_articulo AND talla = v_talla AND color = v_color
               AND id_variante <> p_id_variante) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ese articulo ya tiene otra variante con esa talla y color';
  END IF;

  UPDATE variantes
  SET talla = v_talla, color = v_color, precio = p_precio, activo = IF(p_activo = 1, 1, 0)
  WHERE id_variante = p_id_variante;
END //


-- ---------- RECEPCIONES ----------

-- Solo inserta. El trigger trg_recepcion_validar revisa los datos
-- y el trigger trg_recepcion_sumar aumenta la existencia
CREATE PROCEDURE sp_registrar_recepcion(IN p_id_variante INT, IN p_cantidad INT, IN p_nota VARCHAR(100))
BEGIN
  INSERT INTO recepciones (fecha, id_variante, cantidad, nota)
  VALUES (NOW(), p_id_variante, p_cantidad, NULLIF(TRIM(p_nota), ''));
END //


-- ---------- VENTAS ----------

-- Crea una venta vacia en estado CAPTURA y regresa su numero
CREATE PROCEDURE sp_nueva_venta(OUT p_id_venta INT)
BEGIN
  INSERT INTO ventas (fecha, estado) VALUES (NOW(), 'CAPTURA');
  SET p_id_venta = LAST_INSERT_ID();
END //

-- Agrega un articulo a la venta.
-- Si ese articulo ya estaba en la venta, solo le cambia la cantidad.
CREATE PROCEDURE sp_agregar_a_venta(IN p_id_venta INT, IN p_id_variante INT, IN p_cantidad INT)
BEGIN
  DECLARE v_estado VARCHAR(15);
  DECLARE v_disponible VARCHAR(2);

  SET v_estado = (SELECT estado FROM ventas WHERE id_venta = p_id_venta);
  SET v_disponible = (SELECT disponible FROM vw_existencias WHERE id_variante = p_id_variante);

  IF v_estado IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La venta no existe';
  END IF;

  IF v_estado <> 'CAPTURA' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La venta ya esta confirmada, ya no se puede cambiar';
  END IF;

  IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad debe ser mayor que cero';
  END IF;

  IF v_disponible IS NULL OR v_disponible <> 'Si' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ese articulo no existe o esta desactivado';
  END IF;

  IF EXISTS (SELECT * FROM detalle_venta WHERE id_venta = p_id_venta AND id_variante = p_id_variante) THEN
    UPDATE detalle_venta
    SET cantidad = p_cantidad
    WHERE id_venta = p_id_venta AND id_variante = p_id_variante;
  ELSE
    -- se guarda el nombre, talla, color y precio de este momento
    INSERT INTO detalle_venta (id_venta, id_variante, articulo, talla, color, cantidad, precio_unitario)
    SELECT p_id_venta, id_variante, articulo, talla, color, p_cantidad, precio
    FROM vw_existencias
    WHERE id_variante = p_id_variante;
  END IF;
END //

-- Quita un articulo de una venta que todavia esta en captura
CREATE PROCEDURE sp_quitar_de_venta(IN p_id_venta INT, IN p_id_variante INT)
BEGIN
  DECLARE v_estado VARCHAR(15);

  SET v_estado = (SELECT estado FROM ventas WHERE id_venta = p_id_venta);

  IF v_estado IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La venta no existe';
  END IF;

  IF v_estado <> 'CAPTURA' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La venta ya esta confirmada, ya no se puede cambiar';
  END IF;

  DELETE FROM detalle_venta WHERE id_venta = p_id_venta AND id_variante = p_id_variante;
END //

-- Confirma la venta:
--  1. revisa que tenga articulos y que todos esten activos
--  2. revisa que alcance la existencia de TODOS
--  3. guarda el precio de ese momento y descuenta las existencias
-- Todo va en una transaccion: si algo falla no se descuenta nada
CREATE PROCEDURE sp_confirmar_venta(IN p_id_venta INT)
BEGIN
  DECLARE v_estado VARCHAR(15);
  DECLARE v_lineas INT;
  DECLARE v_problema VARCHAR(200);
  DECLARE v_mensaje VARCHAR(255);

  -- si pasa cualquier error se deshace todo
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  SET v_estado = (SELECT estado FROM ventas WHERE id_venta = p_id_venta);

  IF v_estado IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La venta no existe';
  END IF;

  IF v_estado <> 'CAPTURA' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La venta ya estaba confirmada';
  END IF;

  SET v_lineas = (SELECT COUNT(*) FROM detalle_venta WHERE id_venta = p_id_venta);
  IF v_lineas = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede confirmar una venta sin articulos';
  END IF;

  -- algun articulo desactivado?
  SET v_problema = (SELECT CONCAT(e.articulo, ' talla ', e.talla, ' color ', e.color)
                    FROM detalle_venta d
                    JOIN vw_existencias e ON e.id_variante = d.id_variante
                    WHERE d.id_venta = p_id_venta AND e.disponible = 'No'
                    LIMIT 1);
  IF v_problema IS NOT NULL THEN
    SET v_mensaje = CONCAT('Este articulo ya esta desactivado: ', v_problema);
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  -- alcanza la existencia?
  SET v_problema = (SELECT CONCAT(e.articulo, ' talla ', e.talla, ' color ', e.color,
                                  ' (hay ', e.existencia, ', se piden ', d.cantidad, ')')
                    FROM detalle_venta d
                    JOIN vw_existencias e ON e.id_variante = d.id_variante
                    WHERE d.id_venta = p_id_venta AND d.cantidad > e.existencia
                    LIMIT 1);
  IF v_problema IS NOT NULL THEN
    SET v_mensaje = CONCAT('No hay suficiente existencia de ', v_problema);
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  -- guardar nombre, talla, color y precio vigentes en este momento
  UPDATE detalle_venta d
  JOIN variantes v ON v.id_variante = d.id_variante
  JOIN articulos a ON a.id_articulo = v.id_articulo
  SET d.articulo = a.nombre,
      d.talla = v.talla,
      d.color = v.color,
      d.precio_unitario = IFNULL(v.precio, a.precio)
  WHERE d.id_venta = p_id_venta;

  -- descontar existencias
  -- (si alguna quedara negativa, el CHECK de la tabla marca error y se hace ROLLBACK)
  UPDATE variantes v
  JOIN detalle_venta d ON d.id_variante = v.id_variante
  SET v.existencia = v.existencia - d.cantidad
  WHERE d.id_venta = p_id_venta;

  UPDATE ventas SET estado = 'CONFIRMADA', fecha = NOW() WHERE id_venta = p_id_venta;

  COMMIT;
END //


-- ---------- PAGOS ----------

-- Solo inserta el pago. El trigger trg_pago_validar revisa que sea correcto
-- y el trigger trg_pago_marcar pone la venta como pagada
CREATE PROCEDURE sp_registrar_pago(IN p_id_venta INT, IN p_importe DECIMAL(10,2), IN p_metodo VARCHAR(15))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  INSERT INTO pagos (id_venta, fecha, importe, metodo)
  VALUES (p_id_venta, NOW(), p_importe, p_metodo);

  COMMIT;
END //

DELIMITER ;


-- =====================================================
--  TRIGGERS
-- =====================================================

DELIMITER //

-- Antes de guardar una recepcion: revisa cantidad y variante
CREATE TRIGGER trg_recepcion_validar
BEFORE INSERT ON recepciones
FOR EACH ROW
BEGIN
  IF NEW.cantidad IS NULL OR NEW.cantidad <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad recibida debe ser mayor que cero';
  END IF;

  IF NOT EXISTS (SELECT *
                 FROM variantes v
                 JOIN articulos a ON a.id_articulo = v.id_articulo
                 JOIN categorias c ON c.id_categoria = a.id_categoria
                 WHERE v.id_variante = NEW.id_variante
                   AND v.activo = 1 AND a.activo = 1 AND c.activo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La variante no existe o esta desactivada';
  END IF;
END //

-- Despues de guardar una recepcion: sube la existencia de la variante
CREATE TRIGGER trg_recepcion_sumar
AFTER INSERT ON recepciones
FOR EACH ROW
BEGIN
  UPDATE variantes
  SET existencia = existencia + NEW.cantidad
  WHERE id_variante = NEW.id_variante;
END //

-- Antes de guardar un pago: revisa que la venta exista, este confirmada,
-- no tenga otro pago y que el importe sea igual al total
CREATE TRIGGER trg_pago_validar
BEFORE INSERT ON pagos
FOR EACH ROW
BEGIN
  DECLARE v_estado VARCHAR(15);
  DECLARE v_pagada TINYINT;
  DECLARE v_total DECIMAL(10,2);
  DECLARE v_mensaje VARCHAR(255);

  SET v_estado = (SELECT estado FROM ventas WHERE id_venta = NEW.id_venta);
  SET v_pagada = (SELECT pagada FROM ventas WHERE id_venta = NEW.id_venta);
  SET v_total = fn_total_venta(NEW.id_venta);

  IF v_estado IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede pagar: la venta no existe';
  END IF;

  IF v_estado <> 'CONFIRMADA' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Primero hay que confirmar la venta para poder pagarla';
  END IF;

  IF v_pagada = 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Esta venta ya tiene un pago registrado';
  END IF;

  IF NEW.importe IS NULL OR NEW.importe <> v_total THEN
    SET v_mensaje = CONCAT('El importe debe ser exactamente el total de la venta: $', v_total);
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  IF NEW.metodo IS NULL OR NEW.metodo NOT IN ('Efectivo', 'Tarjeta', 'Transferencia') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El metodo de pago debe ser Efectivo, Tarjeta o Transferencia';
  END IF;
END //

-- Despues de guardar el pago: marca la venta como pagada
CREATE TRIGGER trg_pago_marcar
AFTER INSERT ON pagos
FOR EACH ROW
BEGIN
  UPDATE ventas SET pagada = 1 WHERE id_venta = NEW.id_venta;
END //

DELIMITER ;

-- Listo :)
SELECT 'Base de datos tienda_deportiva creada' AS mensaje;
