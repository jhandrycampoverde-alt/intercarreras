USE db_competencias_deportivas_jahir;

ALTER TABLE disciplina ADD COLUMN IF NOT EXISTS max_jugadores INT NULL;
ALTER TABLE hoja_inscripcion
  ADD COLUMN IF NOT EXISTS id_disciplina_categoria INT NULL,
  ADD COLUMN IF NOT EXISTS estado ENUM('Pendiente','Confirmada') NOT NULL DEFAULT 'Pendiente',
  ADD COLUMN IF NOT EXISTS monto_pagado DECIMAL(8,2) NOT NULL DEFAULT 0;
ALTER TABLE hoja_inscripcion
  ADD UNIQUE KEY IF NOT EXISTS uq_hoja (id_carrera, id_disciplina_categoria),
  ADD FOREIGN KEY IF NOT EXISTS fk_hoja_dc (id_disciplina_categoria)
      REFERENCES disciplina_categoria(id_disciplina_categoria);

CREATE TABLE IF NOT EXISTS inscripcion_jugador (
  id_inscripcion INT NOT NULL,
  id_estudiante INT NOT NULL,
  PRIMARY KEY (id_inscripcion, id_estudiante),
  FOREIGN KEY (id_inscripcion) REFERENCES hoja_inscripcion(id_inscripcion),
  FOREIGN KEY (id_estudiante) REFERENCES estudiante(id_estudiante)
);
CREATE TABLE IF NOT EXISTS tarjeta (
  id_tarjeta INT AUTO_INCREMENT PRIMARY KEY,
  id_inscripcion INT NOT NULL,
  id_estudiante INT NOT NULL,
  tipo ENUM('Amarilla','Roja') NOT NULL,
  multa DECIMAL(5,2) NOT NULL DEFAULT 0,
  partidos_suspension INT NOT NULL DEFAULT 0,
  FOREIGN KEY (id_inscripcion, id_estudiante)
    REFERENCES inscripcion_jugador(id_inscripcion, id_estudiante)
);
CREATE TABLE IF NOT EXISTS partido (
  id_partido INT AUTO_INCREMENT PRIMARY KEY,
  id_local INT NOT NULL,
  id_visitante INT NOT NULL,
  fecha DATE NOT NULL,
  ausente ENUM('Ninguno','Local','Visitante') NOT NULL DEFAULT 'Ninguno',
  goles_local INT NULL,
  goles_visitante INT NULL,
  FOREIGN KEY (id_local) REFERENCES hoja_inscripcion(id_inscripcion),
  FOREIGN KEY (id_visitante) REFERENCES hoja_inscripcion(id_inscripcion)
);

-- Datos de prueba (solo si las tablas están vacías)
INSERT INTO carrera (nombre)
SELECT t.n FROM (SELECT 'Computación' n UNION SELECT 'Derecho' UNION SELECT 'Medicina') t
WHERE NOT EXISTS (SELECT 1 FROM carrera);
INSERT INTO competencia (nombre, fecha_inicio, fecha_fin, fecha_inscripcion_inicio, fecha_inscripcion_final)
SELECT 'Intercarreras (prueba)','2027-11-06','2027-11-17','2026-10-01 00:00:00','2027-10-30 18:00:00'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM competencia);
INSERT INTO disciplina (nombre, modalidad, min_jugadores, max_jugadores)
SELECT * FROM (
  SELECT 'Ajedrez' n,'individual' m, NULL mi, NULL ma UNION ALL
  SELECT 'Atletismo','individual',NULL,NULL UNION ALL
  SELECT 'Baloncesto','equipo',8,12 UNION ALL
  SELECT 'Tenis de mesa','individual',NULL,NULL UNION ALL
  SELECT 'Ecuavoley','equipo',NULL,NULL UNION ALL
  SELECT 'Fútbol 9','equipo',9,18) t
WHERE NOT EXISTS (SELECT 1 FROM disciplina);
INSERT IGNORE INTO disciplina_categoria (categoria_genero, id_disciplina, id_competencia)
SELECT g.g, d.id_disciplina, (SELECT MIN(id_competencia) FROM competencia)
FROM disciplina d, (SELECT 'femenino' g UNION SELECT 'masculino') g;

CREATE OR REPLACE VIEW vw_nomina AS
SELECT c.nombre AS carrera, d.nombre AS disciplina, dc.categoria_genero AS categoria,
       e.cedula, CONCAT(e.nombre,' ',e.apellidos) AS jugador
FROM hoja_inscripcion i
JOIN carrera c ON c.id_carrera = i.id_carrera
JOIN disciplina_categoria dc ON dc.id_disciplina_categoria = i.id_disciplina_categoria
JOIN disciplina d ON d.id_disciplina = dc.id_disciplina
JOIN inscripcion_jugador ij ON ij.id_inscripcion = i.id_inscripcion
JOIN estudiante e ON e.id_estudiante = ij.id_estudiante;

DELIMITER //
CREATE OR REPLACE TRIGGER trg_validar_jugador BEFORE INSERT ON inscripcion_jugador
FOR EACH ROW
BEGIN
  DECLARE v_cat, v_gen VARCHAR(20);
  DECLARE v_max, v_total INT;
  DECLARE v_ini, v_fin DATETIME;
  SELECT dc.categoria_genero, d.max_jugadores, co.fecha_inscripcion_inicio, co.fecha_inscripcion_final
    INTO v_cat, v_max, v_ini, v_fin
  FROM hoja_inscripcion i
  JOIN disciplina_categoria dc ON dc.id_disciplina_categoria = i.id_disciplina_categoria
  JOIN disciplina d ON d.id_disciplina = dc.id_disciplina
  JOIN competencia co ON co.id_competencia = dc.id_competencia
  WHERE i.id_inscripcion = NEW.id_inscripcion;
  SELECT genero INTO v_gen FROM estudiante WHERE id_estudiante = NEW.id_estudiante;
  SELECT COUNT(*) INTO v_total FROM inscripcion_jugador WHERE id_inscripcion = NEW.id_inscripcion;
  IF NOW() NOT BETWEEN v_ini AND v_fin THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Las inscripciones están cerradas';
  END IF;
  IF v_cat <> 'mixto' AND UPPER(LEFT(v_gen,1)) <> UPPER(LEFT(v_cat,1)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El género no corresponde a la categoría';
  END IF;
  IF v_total >= v_max THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El equipo ya tiene el máximo de jugadores';
  END IF;
END//

CREATE OR REPLACE TRIGGER trg_confirmar BEFORE UPDATE ON hoja_inscripcion
FOR EACH ROW
BEGIN
  DECLARE v_total, v_min INT;
  IF NEW.estado = 'Confirmada' AND OLD.estado = 'Pendiente' THEN
    SELECT COUNT(*) INTO v_total FROM inscripcion_jugador WHERE id_inscripcion = NEW.id_inscripcion;
    SELECT d.min_jugadores INTO v_min FROM disciplina_categoria dc
      JOIN disciplina d USING (id_disciplina)
      WHERE dc.id_disciplina_categoria = NEW.id_disciplina_categoria;
    IF v_total < COALESCE(v_min, 1) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se cumple el mínimo de jugadores';
    END IF;
    IF NEW.monto_pagado < 2 * v_total THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago incompleto: son $2 por jugador';
    END IF;
  END IF;
END//

CREATE OR REPLACE TRIGGER trg_proteger_nomina BEFORE DELETE ON inscripcion_jugador
FOR EACH ROW
BEGIN
  IF EXISTS (SELECT 1 FROM hoja_inscripcion i
      JOIN disciplina_categoria dc USING (id_disciplina_categoria)
      JOIN competencia co USING (id_competencia)
      WHERE i.id_inscripcion = OLD.id_inscripcion AND NOW() > co.fecha_inscripcion_final) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La nómina ya está cerrada';
  END IF;
END//
-- Fútbol 9: roja = $2 y 1 partido; amarilla = $1 y la segunda suspende
CREATE OR REPLACE TRIGGER trg_tarjeta BEFORE INSERT ON tarjeta
FOR EACH ROW
BEGIN
  DECLARE v_amarillas INT;
  IF NOT EXISTS (SELECT 1 FROM hoja_inscripcion i
      JOIN disciplina_categoria dc USING (id_disciplina_categoria)
      JOIN disciplina d USING (id_disciplina)
      WHERE i.id_inscripcion = NEW.id_inscripcion AND d.nombre = 'Fútbol 9') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Las tarjetas son solo de Fútbol 9';
  END IF;
  IF NEW.tipo = 'Roja' THEN
    SET NEW.multa = 2, NEW.partidos_suspension = 1;
  ELSE
    SELECT COUNT(*) INTO v_amarillas FROM tarjeta
      WHERE id_estudiante = NEW.id_estudiante
        AND id_inscripcion = NEW.id_inscripcion AND tipo = 'Amarilla';
    SET NEW.multa = 1, NEW.partidos_suspension = IF(MOD(v_amarillas, 2) = 1, 1, 0);
  END IF;
END//

-- Partido: misma categoría, fechas del torneo y 3-0 si alguien no llega
CREATE OR REPLACE TRIGGER trg_partido BEFORE INSERT ON partido
FOR EACH ROW
BEGIN
  DECLARE v_cat_l, v_cat_v INT;
  DECLARE v_ini, v_fin DATE;
  DECLARE v_deporte VARCHAR(50);
  SELECT id_disciplina_categoria INTO v_cat_l FROM hoja_inscripcion WHERE id_inscripcion = NEW.id_local;
  SELECT id_disciplina_categoria INTO v_cat_v FROM hoja_inscripcion WHERE id_inscripcion = NEW.id_visitante;
  IF NEW.id_local = NEW.id_visitante OR v_cat_l <> v_cat_v THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Deben ser dos equipos de la misma categoría';
  END IF;
  SELECT co.fecha_inicio, co.fecha_fin, d.nombre INTO v_ini, v_fin, v_deporte
    FROM disciplina_categoria dc
    JOIN disciplina d USING (id_disciplina)
    JOIN competencia co USING (id_competencia)
    WHERE dc.id_disciplina_categoria = v_cat_l;
  IF NEW.fecha NOT BETWEEN v_ini AND v_fin THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fecha fuera del torneo';
  END IF;
  IF v_deporte = 'Fútbol 9' AND NEW.ausente <> 'Ninguno' THEN
    SET NEW.goles_local = IF(NEW.ausente = 'Local', 0, 3),
        NEW.goles_visitante = IF(NEW.ausente = 'Visitante', 0, 3);
  END IF;
END//
DELIMITER ;

CREATE USER IF NOT EXISTS 'api_deportes'@'%';
ALTER USER 'api_deportes'@'%' IDENTIFIED BY 'Deportes2026*';
GRANT SELECT ON db_competencias_deportivas_jahir.carrera TO 'api_deportes'@'%';
GRANT SELECT ON db_competencias_deportivas_jahir.disciplina TO 'api_deportes'@'%';
GRANT SELECT ON db_competencias_deportivas_jahir.disciplina_categoria TO 'api_deportes'@'%';
GRANT SELECT ON db_competencias_deportivas_jahir.vw_nomina TO 'api_deportes'@'%';
GRANT SELECT, INSERT ON db_competencias_deportivas_jahir.estudiante TO 'api_deportes'@'%';
GRANT SELECT, INSERT ON db_competencias_deportivas_jahir.hoja_inscripcion TO 'api_deportes'@'%';
GRANT SELECT, INSERT ON db_competencias_deportivas_jahir.inscripcion_jugador TO 'api_deportes'@'%';
GRANT UPDATE (estado, monto_pagado) ON db_competencias_deportivas_jahir.hoja_inscripcion TO 'api_deportes'@'%';
