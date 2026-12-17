-- IMPORTAR EN LA BASE DE SISTEMA TOOLS (seleccionarla antes en phpMyAdmin).

-- Fuente: PUNTOS DE CONTROL - copia.xlsx

-- SHA256: d79ebad03e4528f62b2ea88395e1b51844561797c427bb7d99a41d1f1681c882

-- Hoja1: bases y tarifas de puntos fuera de base. Hoja2: líneas principales y rutas secundarias.

-- No contiene códigos de flota de Rotativos a CSV.

-- Actualiza bases y tarifas del Excel. Conserva enabled, sanción, tolerancia y número de puntos existentes.

-- No elimina líneas, rutas o puntos adicionales. Las rutas del Excel quedan asociadas a su línea principal.

-- Reglas del módulo, NO columnas del Excel: tarifa base $0.50 ($1 para L24), cobro directo $1 para L23A/B,

-- base 8 para L19 (no figura en Hoja1) y tres tolerancias de 1 minuto para L23A.

-- Esas reglas se insertan solo si faltan, respetando ajustes existentes.

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS minutes_lines (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 code VARCHAR(20) NOT NULL UNIQUE,
 name VARCHAR(100) NOT NULL,
 base_minutes INT UNSIGNED NOT NULL DEFAULT 8,
 base_rate_cents INT UNSIGNED NOT NULL DEFAULT 50,
 direct_rate_cents INT UNSIGNED NULL,
 enabled TINYINT(1) NOT NULL DEFAULT 1,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS minutes_route_aliases (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 line_id INT UNSIGNED NOT NULL,
 name VARCHAR(255) NOT NULL,
 normalized_name VARCHAR(255) NOT NULL UNIQUE,
 FOREIGN KEY (line_id) REFERENCES minutes_lines(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS minutes_points (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 line_id INT UNSIGNED NOT NULL,
 name VARCHAR(255) NOT NULL,
 normalized_name VARCHAR(255) NOT NULL,
 point_number INT UNSIGNED NOT NULL DEFAULT 0,
 sanction VARCHAR(8) NOT NULL DEFAULT 'inherit',
 rate_cents INT UNSIGNED NULL,
 tolerance_minutes INT UNSIGNED NOT NULL DEFAULT 0,
 enabled TINYINT(1) NOT NULL DEFAULT 1,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 UNIQUE KEY ux_minutes_point (line_id,normalized_name,point_number),
 FOREIGN KEY (line_id) REFERENCES minutes_lines(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE IF NOT EXISTS tools_migrations (version VARCHAR(100) PRIMARY KEY, applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP) ENGINE=InnoDB;

START TRANSACTION;

-- LINEA 06

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x36 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203036 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x36 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e4541203036 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203036 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x303641205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x303641205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x30364120535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x30364120535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x303642205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x303642205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x30364220535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x30364220535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x43524953544f20564956452d5445524d494e414c20544552524553545245204e USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x43524953544f2056495645205445524d494e414c20544552524553545245204e USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x554e494f4e204349564943412d5445524d494e414c USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x554e494f4e20434956494341205445524d494e414c USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: G.AKI

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x472e414b49 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4720414b49 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 06C

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x3643 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120303643 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x3643 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e454120303643 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120303643 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x303643205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x303643205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x30364320535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x30364320535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x47495241534f4c4553202d20504152515545204a454c454e2054454e4b41 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x47495241534f4c455320504152515545204a454c454e2054454e4b41 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: CHEVROLET

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x43484556524f4c4554 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x43484556524f4c4554 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 07

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x37 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203037 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x37 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e4541203037 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203037 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x3037205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x3037205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x303720535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x303720535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x434f4f5020434144454e412d484f53504954414c2053414e544f20444f4d494e474f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x434f4f5020434144454e4120484f53504954414c2053414e544f20444f4d494e474f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: CDP

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x434450 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x434450 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 10A

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x313041 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120313041 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x313041 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e454120313041 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120313041 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313041205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313041205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x31304120535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x31304120535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x44495350454e534152494f2043524953544f20564956452d4b4153414d41 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x44495350454e534152494f2043524953544f2056495645204b4153414d41 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: CDP

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x434450 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x434450 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 10B

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x313042 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120313042 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x313042 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e454120313042 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120313042 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313042205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313042205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x31304220535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x31304220535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c4f53204152524f594f532d4b4153414d41 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c4f53204152524f594f53204b4153414d41 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: CDP

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x434450 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x434450 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 11A

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x313141 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120313141 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x313141 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e454120313141 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120313141 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313141205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313141205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x31314120535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x31314120535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x504c4f52455441524941444f2d504152515545204a454c454e2054454e4b41 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x504c4f52455441524941444f20504152515545204a454c454e2054454e4b41 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: CHEVROLET

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x43484556524f4c4554 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x43484556524f4c4554 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 11B

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x313142 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120313142 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x313142 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e454120313142 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120313142 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c313142205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c313142205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c31314220535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c31314220535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4e554556412050524f56494e4349412d504152515545204a454c454e2054454e4b41 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4e554556412050524f56494e43494120504152515545204a454c454e2054454e4b41 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: T NUEVA PROVINCIA

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x54204e554556412050524f56494e434941 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x54204e554556412050524f56494e434941 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 11C

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x313143 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120313143 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x313143 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e454120313143 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120313143 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x414c494d454e5441444f52 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x414c494d454e5441444f52 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- LINEA 16

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x3136 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203136 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x3136 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e4541203136 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203136 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313643482042414a414441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313643482042414a414441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x3136434820535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x3136434820535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x31364d4d2042414a414441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x31364d4d2042414a414441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x31364d4d20535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x31364d4d20535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4348494755494c50452d5445524d494e414c20544552524553545245 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4348494755494c5045205445524d494e414c20544552524553545245 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4d415941204d4f4e4341594f2d5445524d494e414c20544552524553545245 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4d415941204d4f4e4341594f205445524d494e414c20544552524553545245 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: KFC

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x4b4643 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4b4643 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- Punto: S.LELIA

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x532e4c454c4941 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x53204c454c4941 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 100, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 17

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x3137 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203137 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x3137 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e4541203137 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203137 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313741205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313741205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x3137412055544520535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x3137412055544520535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313742204741534f4c494e45524120535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313742204741534f4c494e45524120535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313742205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313742205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x5155455a414441202d20504f5254414c USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x5155455a41444120504f5254414c USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x555445202d20504f5254414c USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x55544520504f5254414c USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: MONTONEROS

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x4d4f4e544f4e45524f53 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4d4f4e544f4e45524f53 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 100, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- Punto: ORANGINE

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x4f52414e47494e45 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4f52414e47494e45 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- Punto: S. ANITA

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x532e20414e495441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x5320414e495441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 100, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- Punto: KASAMA

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x4b4153414d41 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4b4153414d41 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 100, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 18

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x3138 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203138 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x3138 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e4541203138 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203138 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313841204b4d2038205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313841204b4d2038205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313841204b4d203820535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313841204b4d203820535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313842204b4d2037205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313842204b4d2037205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x313842204b4d203720535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x313842204b4d203720535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x564941205155455645444f204b4d2037202d205445524d494e414c20544552524553545245 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x564941205155455645444f204b4d2037205445524d494e414c20544552524553545245 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x564941205155455645444f204b4d2038202d205445524d494e414c20544552524553545245 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x564941205155455645444f204b4d2038205445524d494e414c20544552524553545245 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: MAINPRO

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x4d41494e50524f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4d41494e50524f USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 100, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- Punto: TSA/GUAY

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x5453412f47554159 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x5453412047554159 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 100, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- Punto: ENT. PUERTO LIMON

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x454e542e2050554552544f204c494d4f4e USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x454e542050554552544f204c494d4f4e USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 100, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- Punto: CHEVROLET

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x43484556524f4c4554 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x43484556524f4c4554 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 19

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x3139 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203139 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x3139 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e4541203139 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203139 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x445552414741532d53484f5050494e47 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x445552414741532053484f5050494e47 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x53414c4944412044555241474153 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x53414c4944412044555241474153 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x53414c4944412053484f4f50494e47 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x53414c4944412053484f4f50494e47 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- LINEA 20

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x3230 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203230 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 50, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x3230 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e4541203230 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203230 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x3230205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x3230205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x323020535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x323020535542494441 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x434955444144205645524445202d205445524d494e414c20544552524553545245 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x434955444144205645524445205445524d494e414c20544552524553545245 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: CDP

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x434450 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x434450 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

-- LINEA 23A

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x323341 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120323341 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, 50, 100) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x323341 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e454120323341 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120323341 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4a55414e2045554c4f47494f20534543544f522032 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4a55414e2045554c4f47494f20534543544f522032 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Compatibilidad con las tolerancias del módulo existente (no provienen del Excel).

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x322e55524220454c20424f59414c USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x55524220454c20424f59414c USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, NULL, 1) ON DUPLICATE KEY UPDATE id=id;

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x31302e4142524148414d2043414c415a41434f4e205920504552495041 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4142524148414d2043414c415a41434f4e205920504552495041 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, NULL, 1) ON DUPLICATE KEY UPDATE id=id;

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x31312e534d462e204741532e455850554d41 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x534d462047415320455850554d41 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, NULL, 1) ON DUPLICATE KEY UPDATE id=id;

-- LINEA 23B

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x323342 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120323342 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, 50, 100) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x323342 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e454120323342 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e454120323342 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4a55414e2045554c4f47494f2d3136204445204d41525a4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4a55414e2045554c4f47494f203136204445204d41525a4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4d554e49434950414c205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4d554e49434950414c205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x53414f205041554c4f205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x53414f205041554c4f205245544f524e4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x534543544f522033202d53414f205041554c4f USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x534543544f5220332053414f205041554c4f USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x534543544f5220332d4d554e49434950414c USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x534543544f522033204d554e49434950414c USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x5655454c54412056454c414441204a55414e2045554c4f47494f20534543544f522033 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x5655454c54412056454c414441204a55414e2045554c4f47494f20534543544f522033 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- LINEA 24

INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES (CONVERT(0x3234 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203234 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 8, 100, NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), base_minutes=VALUES(base_minutes);

SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code=CONVERT(0x3234 USING utf8mb4) COLLATE utf8mb4_unicode_ci);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x4c494e4541203234 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4c494e4541203234 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x414e494c4c4f205649414c2d205453414649515549 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x414e494c4c4f205649414c205453414649515549 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, CONVERT(0x414e494c4c4f205649414c2d45582046414252494341 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x414e494c4c4f205649414c2045582046414252494341 USING utf8mb4) COLLATE utf8mb4_unicode_ci) ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);

-- Punto: MERIDIAN CAR

INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, CONVERT(0x4d4552494449414e20434152 USING utf8mb4) COLLATE utf8mb4_unicode_ci, CONVERT(0x4d4552494449414e20434152 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 0, CONVERT(0x696e6865726974 USING utf8mb4) COLLATE utf8mb4_unicode_ci, 200, 0) ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);

INSERT INTO tools_migrations (version) VALUES ('20261119_daily_minutes') ON DUPLICATE KEY UPDATE version=version;

COMMIT;

-- Verificación: en una carga nueva se esperan 16 líneas, 74 rutas y 22 puntos (19 del Excel + 3 tolerancias).

SELECT l.name AS linea,l.base_minutes AS base_minutos,COUNT(DISTINCT a.id) AS rutas,COUNT(DISTINCT p.id) AS puntos FROM minutes_lines l LEFT JOIN minutes_route_aliases a ON a.line_id=l.id LEFT JOIN minutes_points p ON p.line_id=l.id GROUP BY l.id,l.name,l.base_minutes ORDER BY l.id;
