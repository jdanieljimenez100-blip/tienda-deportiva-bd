-- =====================================================
--  Archivo 0: usuarios del proyecto
--
--  Este es el UNICO archivo que se corre con root, y solo UNA vez,
--  porque solo un administrador del servidor puede crear usuarios.
--  Todo lo demas se hace con admin_tienda y con app_tienda.
--
--  IMPORTANTE: antes de correrlo cambia las 2 claves de ejemplo:
--    - la de admin_tienda la usas para correr los archivos 1 y 2
--    - la de app_tienda la pones en programa/config.ini
-- =====================================================

-- 1) ADMINISTRADOR del proyecto (prepara la base: archivos 1 y 2)
--    Tiene todos los permisos, pero SOLO en la base tienda_deportiva.
--    No puede entrar a otras bases ni crear usuarios.
--    OJO: no lo borres, los procedimientos y triggers se ejecutan a su nombre.
DROP USER IF EXISTS 'admin_tienda'@'localhost';
CREATE USER 'admin_tienda'@'localhost' IDENTIFIED BY 'Cambia_Clave_Admin_123';
GRANT ALL PRIVILEGES ON tienda_deportiva.* TO 'admin_tienda'@'localhost';

-- 2) Usuario de la APLICACION (el que usa el programa)
--    Solo puede:
--      SELECT  -> leer tablas y vistas
--      EXECUTE -> usar los procedimientos y funciones
--    No tiene INSERT, UPDATE, DELETE, DROP, CREATE ni permisos de administrador.
--    Todo lo que guarda o cambia lo hace por medio de los procedimientos.
DROP USER IF EXISTS 'app_tienda'@'localhost';
CREATE USER 'app_tienda'@'localhost' IDENTIFIED BY 'Cambia_Esta_Clave_123';
GRANT SELECT, EXECUTE ON tienda_deportiva.* TO 'app_tienda'@'localhost';

-- 3) MySQL 8 tiene prendido el registro binario (binlog).
--    Asi, solo root (con permiso SUPER) puede crear funciones y triggers.
--    Con este ajuste admin_tienda tambien los puede crear sin ser root.
--    SET PERSIST hace que se quede guardado aunque se reinicie MySQL.
SET PERSIST log_bin_trust_function_creators = 1;

-- Ver que permisos quedaron
SHOW GRANTS FOR 'admin_tienda'@'localhost';
SHOW GRANTS FOR 'app_tienda'@'localhost';
