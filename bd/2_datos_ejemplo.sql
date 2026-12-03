-- =====================================================
--  Archivo 2: datos de ejemplo (todo es inventado)
--  Se corre con admin_tienda despues de 1_crear_base.sql
-- =====================================================

USE tienda_deportiva;

-- ---------- Categorias ----------
INSERT INTO categorias (id_categoria, nombre) VALUES
(1, 'Futbol'),
(2, 'Running'),
(3, 'Basquetbol'),
(4, 'Gimnasio'),
(5, 'Accesorios');

-- ---------- Articulos ----------
INSERT INTO articulos (id_articulo, nombre, descripcion, id_categoria, marca, precio) VALUES
(1, 'Camiseta de futbol',    'Camiseta transpirable para jugar',     1, 'Golazo',  350.00),
(2, 'Balon de futbol No. 5', 'Balon cosido para pasto',              1, 'Golazo',  450.00),
(3, 'Tenis para correr',     'Tenis ligeros con suela acolchada',    2, 'Rayo',   1200.00),
(4, 'Short deportivo',       'Short con bolsa para llaves',          2, 'Rayo',    280.00),
(5, 'Balon de basquetbol',   'Balon de hule tamano oficial',         3, 'Rebote',  520.00),
(6, 'Guantes de gimnasio',   'Guantes con agarre para pesas',        4, 'Atletik', 220.00),
(7, 'Mochila deportiva',     'Mochila con bolsa para tenis',         5, 'Atletik', 600.00),
(8, 'Termo 750 ml',          'Termo de plastico',                    5, NULL,      150.00);

-- ---------- Variantes ----------
-- precio NULL = usa el precio del articulo
-- la variante 8 (tenis talla 28) tiene su propio precio
-- el balon y el termo no tienen talla y el termo no tiene color
INSERT INTO variantes (id_variante, id_articulo, talla, color, precio) VALUES
(1,  1, 'CH',    'Rojo',      NULL),
(2,  1, 'M',     'Rojo',      NULL),
(3,  1, 'G',     'Rojo',      NULL),
(4,  1, 'M',     'Azul',      NULL),
(5,  2, 'Unica', 'Blanco',    NULL),
(6,  3, '26',    'Negro',     NULL),
(7,  3, '27',    'Negro',     NULL),
(8,  3, '28',    'Blanco',    1250.00),
(9,  4, 'M',     'Gris',      NULL),
(10, 4, 'G',     'Gris',      NULL),
(11, 5, 'Unica', 'Naranja',   NULL),
(12, 6, 'M',     'Negro',     NULL),
(13, 6, 'G',     'Negro',     NULL),
(14, 7, 'Unica', 'Negro',     NULL),
(15, 8, 'Unica', 'Sin color', NULL);

-- ---------- Recepciones de mercancia ----------
-- las existencias empiezan en 0 y el trigger trg_recepcion_sumar las va subiendo
INSERT INTO recepciones (fecha, id_variante, cantidad, nota) VALUES
(NOW() - INTERVAL 7 DAY, 1,  6, 'Primer pedido'),
(NOW() - INTERVAL 7 DAY, 2,  8, 'Primer pedido'),
(NOW() - INTERVAL 7 DAY, 3,  2, 'Primer pedido'),
(NOW() - INTERVAL 7 DAY, 4,  5, 'Primer pedido'),
(NOW() - INTERVAL 7 DAY, 5, 10, 'Primer pedido'),
(NOW() - INTERVAL 6 DAY, 6,  4, 'Llegaron tenis'),
(NOW() - INTERVAL 6 DAY, 7,  5, 'Llegaron tenis'),
(NOW() - INTERVAL 6 DAY, 8,  3, 'Llegaron tenis'),
(NOW() - INTERVAL 6 DAY, 9,  7, NULL),
(NOW() - INTERVAL 6 DAY, 10, 6, NULL),
(NOW() - INTERVAL 5 DAY, 11, 4, NULL),
(NOW() - INTERVAL 5 DAY, 12, 6, NULL),
(NOW() - INTERVAL 5 DAY, 13, 1, 'Solo vino uno'),
(NOW() - INTERVAL 5 DAY, 14, 5, NULL),
(NOW() - INTERVAL 5 DAY, 15, 12, NULL),
(NOW() - INTERVAL 4 DAY, 2,  4, 'Resurtido de camisetas M');

-- ---------- Ventas ----------
-- se hacen con los procedimientos, igual que en el programa

-- Venta 1: hace 2 dias, pagada en efectivo
-- 2 camisetas M rojo (2 x 350) + 1 balon de futbol (450) = 1150
CALL sp_nueva_venta(@venta);
CALL sp_agregar_a_venta(@venta, 2, 2);
CALL sp_agregar_a_venta(@venta, 5, 1);
CALL sp_confirmar_venta(@venta);
CALL sp_registrar_pago(@venta, 1150.00, 'Efectivo');
UPDATE ventas SET fecha = NOW() - INTERVAL 2 DAY WHERE id_venta = @venta;
UPDATE pagos  SET fecha = NOW() - INTERVAL 2 DAY WHERE id_venta = @venta;

-- Venta 2: ayer, pagada con tarjeta
-- 1 tenis 27 negro (1200) + 1 short M (280) = 1480
CALL sp_nueva_venta(@venta);
CALL sp_agregar_a_venta(@venta, 7, 1);
CALL sp_agregar_a_venta(@venta, 9, 1);
CALL sp_confirmar_venta(@venta);
CALL sp_registrar_pago(@venta, 1480.00, 'Tarjeta');
UPDATE ventas SET fecha = NOW() - INTERVAL 1 DAY WHERE id_venta = @venta;
UPDATE pagos  SET fecha = NOW() - INTERVAL 1 DAY WHERE id_venta = @venta;

-- Venta 3: hoy, pagada por transferencia
-- 1 camiseta CH rojo (350) + 1 termo (150) = 500
CALL sp_nueva_venta(@venta);
CALL sp_agregar_a_venta(@venta, 1, 1);
CALL sp_agregar_a_venta(@venta, 15, 1);
CALL sp_confirmar_venta(@venta);
CALL sp_registrar_pago(@venta, 500.00, 'Transferencia');

-- Venta 4: hoy, confirmada pero todavia sin pagar
-- 1 par de guantes M (220)
CALL sp_nueva_venta(@venta);
CALL sp_agregar_a_venta(@venta, 12, 1);
CALL sp_confirmar_venta(@venta);

-- Venta 5: hoy, todavia en captura (no se ha confirmado)
-- 1 mochila (600)
CALL sp_nueva_venta(@venta);
CALL sp_agregar_a_venta(@venta, 14, 1);

-- Revisar como quedo
SELECT * FROM vw_ventas;
SELECT * FROM vw_existencias;
