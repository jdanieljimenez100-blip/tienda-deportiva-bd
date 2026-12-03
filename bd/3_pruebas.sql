-- =====================================================
--  Archivo 3: pruebas de la base de datos (matriz de pruebas)
--
--  Se corre con el usuario app_tienda (NO con root),
--  en una base recien creada con los archivos 1 y 2.
--
--  Varias pruebas DEBEN dar error (asi se ve que la regla funciona),
--  por eso se usa --force para que siga despues de cada error.
--  Desde PowerShell:
--    Get-Content bd\3_pruebas.sql | mysql -u app_tienda -p --force -t -vv tienda_deportiva
--
--  Al terminar se vuelve a correr 1 y 2 (con admin_tienda) para dejar la base limpia.
-- =====================================================

USE tienda_deportiva;

-- =============== P02: permisos del usuario ===============
SELECT CURRENT_USER() AS usuario_conectado;
SHOW GRANTS;
-- Las 4 siguientes DEBEN dar error de acceso denegado
SELECT * FROM mysql.user;
CREATE DATABASE otra_base;
DROP TABLE ventas;
DELETE FROM pagos;

-- =============== P03: registrar una categoria ===============
CALL sp_agregar_categoria('Natacion');
SELECT * FROM categorias WHERE nombre = 'Natacion';
-- la misma otra vez: DEBE dar error y no duplicarse
CALL sp_agregar_categoria('Natacion');
SELECT COUNT(*) AS veces_que_existe FROM categorias WHERE nombre = 'Natacion';

-- =============== P04: articulo + variante + cambio de precio ===============
SET @cat = (SELECT id_categoria FROM categorias WHERE nombre = 'Natacion');
CALL sp_agregar_articulo('Goggles de natacion', 'Goggles que no se empanan', @cat, 'Delfin', 180.00);
SET @art = (SELECT id_articulo FROM articulos WHERE nombre = 'Goggles de natacion');
CALL sp_agregar_variante(@art, 'Unica', 'Azul', NULL);
SET @var_azul = (SELECT id_variante FROM variantes WHERE id_articulo = @art AND color = 'Azul');
SELECT id_variante, articulo, talla, color, precio, precio_propio FROM vw_existencias WHERE id_articulo = @art;
-- cambiar precio de la variante a 199
CALL sp_editar_variante(@var_azul, 'Unica', 'Azul', 199.00, 1);
SELECT id_variante, articulo, talla, color, precio, precio_propio FROM vw_existencias WHERE id_articulo = @art;
SELECT COUNT(*) AS variantes_del_articulo FROM variantes WHERE id_articulo = @art;

-- =============== P05: articulo sin nombre o con precio negativo ===============
-- Las 2 DEBEN dar error
CALL sp_agregar_articulo('', 'sin nombre', 1, 'X', 100.00);
CALL sp_agregar_articulo('Gorra', 'precio negativo', 1, 'X', -50.00);
SELECT COUNT(*) AS articulos_guardados FROM articulos WHERE nombre IN ('', 'Gorra');

-- =============== P06: dos variantes del mismo articulo ===============
CALL sp_agregar_variante(@art, 'Unica', 'Negro', 210.00);
SET @var_negro = (SELECT id_variante FROM variantes WHERE id_articulo = @art AND color = 'Negro');
SELECT id_variante, articulo, talla, color, precio, existencia FROM vw_existencias WHERE id_articulo = @art;
-- repetir talla y color: DEBE dar error
CALL sp_agregar_variante(@art, 'Unica', 'Negro', NULL);

-- =============== P07: recepcion valida ===============
SELECT existencia AS existencia_antes FROM variantes WHERE id_variante = @var_azul;
CALL sp_registrar_recepcion(@var_azul, 10, 'Prueba P07');
SELECT existencia AS existencia_despues FROM variantes WHERE id_variante = @var_azul;
SELECT * FROM vw_recepciones WHERE id_variante = @var_azul;

-- =============== P08: recepciones invalidas ===============
-- Las 3 DEBEN dar error y la existencia no cambia
CALL sp_registrar_recepcion(@var_azul, 0, 'cantidad cero');
CALL sp_registrar_recepcion(@var_azul, -5, 'cantidad negativa');
CALL sp_editar_variante(@var_negro, 'Unica', 'Negro', 210.00, 0);
CALL sp_registrar_recepcion(@var_negro, 5, 'variante desactivada');
SELECT id_variante, color, existencia, activa FROM vw_existencias WHERE id_articulo = @art;

-- =============== P09: existencias de varias tallas y colores ===============
CALL sp_registrar_recepcion(3, 4, 'Prueba P09');
CALL sp_registrar_recepcion(4, 3, 'Prueba P09');
-- esperado: CH Rojo 5, M Rojo 10, G Rojo 6, M Azul 8
SELECT id_variante, articulo, talla, color, existencia FROM vw_existencias WHERE id_articulo = 1;

-- =============== P10: crear venta con dos variantes ===============
SELECT id_variante, existencia AS antes_de_la_venta FROM variantes WHERE id_variante IN (6, 11);
CALL sp_nueva_venta(@v10);
CALL sp_agregar_a_venta(@v10, 6, 1);
CALL sp_agregar_a_venta(@v10, 11, 2);
SELECT id_venta, estado, articulo, talla, color, cantidad, precio_unitario, importe, total_venta
FROM vw_detalle_ventas WHERE id_venta = @v10;
-- todavia NO se descuenta (siguen 4 y 4)
SELECT id_variante, existencia AS sin_confirmar FROM variantes WHERE id_variante IN (6, 11);

-- =============== P11: confirmar venta con existencia suficiente ===============
CALL sp_confirmar_venta(@v10);
SELECT id_venta, estado, cobro, total FROM vw_ventas WHERE id_venta = @v10;
-- esperado: 6 -> 3 y 11 -> 2
SELECT id_variante, existencia AS despues_de_confirmar FROM variantes WHERE id_variante IN (6, 11);

-- =============== P12: confirmar con existencia insuficiente ===============
CALL sp_nueva_venta(@v12);
CALL sp_agregar_a_venta(@v12, 10, 1);
CALL sp_agregar_a_venta(@v12, 13, 5);
SELECT id_variante, existencia AS antes FROM variantes WHERE id_variante IN (10, 13);
-- DEBE dar error: guantes G solo hay 1
CALL sp_confirmar_venta(@v12);
-- no se desconto nada y la venta sigue en captura
SELECT id_variante, existencia AS despues FROM variantes WHERE id_variante IN (10, 13);
SELECT id_venta, estado FROM vw_ventas WHERE id_venta = @v12;

-- =============== P13: cambiar precio despues de una venta ===============
CALL sp_editar_variante(2, 'M', 'Rojo', 399.00, 1);
SELECT id_variante, articulo, talla, color, precio AS precio_nuevo_catalogo FROM vw_existencias WHERE id_variante = 2;
-- la venta 1 conserva 350 y total 1150
SELECT id_venta, articulo, talla, color, cantidad, precio_unitario, importe, total_venta
FROM vw_detalle_ventas WHERE id_venta = 1;
-- una venta confirmada ya no se puede cambiar: DEBE dar error
CALL sp_agregar_a_venta(1, 3, 1);

-- =============== P14: operaciones invalidas en ventas ===============
CALL sp_nueva_venta(@v14);
-- Las 4 DEBEN dar error
CALL sp_agregar_a_venta(@v14, @var_negro, 1);
CALL sp_agregar_a_venta(@v14, 1, 0);
CALL sp_agregar_a_venta(@v14, 1, -1);
CALL sp_confirmar_venta(@v14);
SELECT COUNT(*) AS articulos_en_la_venta FROM detalle_venta WHERE id_venta = @v14;
SELECT id_variante, existencia FROM variantes WHERE id_variante = 1;

-- =============== P15: detalle de venta y existencias (vistas) ===============
SELECT * FROM vw_detalle_ventas WHERE id_venta = @v10;
SELECT articulo, talla, color, precio, existencia, disponible FROM vw_existencias ORDER BY articulo, talla, color;

-- =============== P16: pago exacto ===============
SELECT id_venta, total, cobro AS antes FROM vw_ventas WHERE id_venta = @v10;
CALL sp_registrar_pago(@v10, 2240.00, 'Tarjeta');
SELECT id_venta, total, cobro AS despues, metodo, importe_pagado FROM vw_ventas WHERE id_venta = @v10;
SELECT COUNT(*) AS pagos_de_la_venta FROM pagos WHERE id_venta = @v10;

-- =============== P17: pagos invalidos ===============
-- Los 4 DEBEN dar error
CALL sp_registrar_pago(9999, 100.00, 'Efectivo');
CALL sp_registrar_pago(4, 200.00, 'Efectivo');
CALL sp_registrar_pago(@v10, 2240.00, 'Efectivo');
CALL sp_registrar_pago(5, 600.00, 'Efectivo');
SELECT id_venta, COUNT(*) AS num_pagos FROM pagos GROUP BY id_venta;
SELECT id_venta, estado, cobro FROM vw_ventas WHERE id_venta IN (4, 5);

-- =============== P18: funciones contra calculos a mano ===============
-- venta 1: 2 x 350 + 450 = 1150 ; venta 2: 1200 + 280 = 1480
SELECT fn_total_venta(1) AS total_venta_1, fn_total_venta(2) AS total_venta_2,
       fn_total_venta(@v10) AS total_venta_p10;
-- hace 2 dias = 1150 ; ayer = 1480 ; hoy = 500 + 2240 = 2740
SELECT fn_ingresos_periodo(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY) AS hace_2_dias,
       fn_ingresos_periodo(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY) AS ayer,
       fn_ingresos_periodo(CURDATE(), CURDATE()) AS hoy,
       fn_ingresos_periodo(CURDATE() - INTERVAL 2 DAY, CURDATE()) AS tres_dias;
-- periodo sin pagos: debe dar 0
SELECT fn_ingresos_periodo('2020-01-01', '2020-01-31') AS enero_2020;

-- =============== P19: informes ===============
SELECT * FROM vw_ingresos_por_dia ORDER BY dia;
SELECT articulo, SUM(cantidad) AS piezas, SUM(importe) AS vendido
FROM vw_articulos_vendidos
WHERE fecha BETWEEN CURDATE() - INTERVAL 7 DAY AND CURDATE()
GROUP BY articulo
ORDER BY piezas DESC;
SELECT * FROM vw_reabastecer ORDER BY existencia;

-- =============== P20: desactivar articulo con historial ===============
CALL sp_editar_articulo(8, 'Termo 750 ml', 'Termo de plastico', 5, NULL, 150.00, 0);
CALL sp_editar_categoria(@cat, 'Natacion', 0);
-- Las 3 DEBEN dar error (ya no se ofrecen)
CALL sp_nueva_venta(@v20);
CALL sp_agregar_a_venta(@v20, 15, 1);
CALL sp_registrar_recepcion(15, 5, 'termo desactivado');
CALL sp_registrar_recepcion(@var_azul, 5, 'categoria desactivada');
-- pero su historial sigue ahi
SELECT * FROM vw_recepciones WHERE id_variante IN (15, @var_azul);
SELECT id_venta, articulo, cantidad, precio_unitario FROM vw_detalle_ventas WHERE id_variante = 15;

-- =============== P21: error a media operacion ===============
-- venta con 2 articulos: el balon si alcanza, la camiseta G no (se piden 50)
CALL sp_nueva_venta(@v21);
CALL sp_agregar_a_venta(@v21, 5, 1);
CALL sp_agregar_a_venta(@v21, 3, 50);
SELECT id_variante, existencia AS antes FROM variantes WHERE id_variante IN (3, 5);
-- DEBE dar error
CALL sp_confirmar_venta(@v21);
-- ninguna se desconto (ni siquiera el balon)
SELECT id_variante, existencia AS despues FROM variantes WHERE id_variante IN (3, 5);
-- pago con error: no queda pago huerfano ni venta marcada como pagada
CALL sp_registrar_pago(4, 999.00, 'Efectivo');
SELECT COUNT(*) AS pagos_venta_4 FROM pagos WHERE id_venta = 4;
SELECT id_venta, cobro FROM vw_ventas WHERE id_venta = 4;

-- =============== P22: texto con comillas ===============
CALL sp_agregar_categoria('Yoga''); DROP TABLE ventas; --');
SELECT id_categoria, nombre FROM categorias WHERE nombre LIKE '%DROP%';
-- la tabla ventas sigue existiendo
SELECT COUNT(*) AS ventas_que_siguen FROM ventas;

SELECT 'Fin de las pruebas' AS mensaje;
