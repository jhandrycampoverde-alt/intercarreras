/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.6.23-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: db_competencias_deportivas_jahir
-- ------------------------------------------------------
-- Server version	10.6.23-MariaDB-0ubuntu0.22.04.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `db_competencias_deportivas_jahir`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `db_competencias_deportivas_jahir` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `db_competencias_deportivas_jahir`;

--
-- Table structure for table `carrera`
--

DROP TABLE IF EXISTS `carrera`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `carrera` (
  `id_carrera` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(70) NOT NULL,
  `id_facultad` int(11) DEFAULT NULL,
  PRIMARY KEY (`id_carrera`),
  KEY `fk_carrera_facultad` (`id_facultad`),
  CONSTRAINT `fk_carrera_facultad` FOREIGN KEY (`id_facultad`) REFERENCES `facultad` (`id_facultad`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `competencia`
--

DROP TABLE IF EXISTS `competencia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `competencia` (
  `id_competencia` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `fecha_inscripcion_inicio` datetime NOT NULL,
  `fecha_inscripcion_final` datetime NOT NULL,
  PRIMARY KEY (`id_competencia`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `disciplina`
--

DROP TABLE IF EXISTS `disciplina`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `disciplina` (
  `id_disciplina` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(60) NOT NULL,
  `modalidad` enum('individual','equipo') NOT NULL,
  `min_jugadores` int(11) DEFAULT NULL,
  `max_jugadores` int(11) DEFAULT NULL,
  PRIMARY KEY (`id_disciplina`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `disciplina_categoria`
--

DROP TABLE IF EXISTS `disciplina_categoria`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `disciplina_categoria` (
  `id_disciplina_categoria` int(11) NOT NULL AUTO_INCREMENT,
  `categoria_genero` enum('masculino','femenino','mixto') NOT NULL,
  `id_disciplina` int(11) NOT NULL,
  `id_competencia` int(11) NOT NULL,
  PRIMARY KEY (`id_disciplina_categoria`),
  UNIQUE KEY `id_disciplina` (`id_disciplina`,`id_competencia`,`categoria_genero`),
  KEY `id_competencia` (`id_competencia`),
  CONSTRAINT `disciplina_categoria_ibfk_1` FOREIGN KEY (`id_disciplina`) REFERENCES `disciplina` (`id_disciplina`),
  CONSTRAINT `disciplina_categoria_ibfk_2` FOREIGN KEY (`id_competencia`) REFERENCES `competencia` (`id_competencia`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `estudiante`
--

DROP TABLE IF EXISTS `estudiante`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `estudiante` (
  `id_estudiante` int(11) NOT NULL AUTO_INCREMENT,
  `cedula` varchar(10) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `apellidos` varchar(20) NOT NULL,
  `genero` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`id_estudiante`),
  UNIQUE KEY `cedula` (`cedula`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `facultad`
--

DROP TABLE IF EXISTS `facultad`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `facultad` (
  `id_facultad` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(70) NOT NULL,
  `siglas` varchar(10) NOT NULL,
  PRIMARY KEY (`id_facultad`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `grupo`
--

DROP TABLE IF EXISTS `grupo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `grupo` (
  `id_grupo` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  `estado` varchar(20) NOT NULL,
  PRIMARY KEY (`id_grupo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `hoja_inscripcion`
--

DROP TABLE IF EXISTS `hoja_inscripcion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `hoja_inscripcion` (
  `id_inscripcion` int(11) NOT NULL AUTO_INCREMENT,
  `id_carrera` int(11) NOT NULL,
  `fecha_inscripcion` date NOT NULL,
  `id_disciplina_categoria` int(11) DEFAULT NULL,
  `estado` enum('Pendiente','Confirmada') NOT NULL DEFAULT 'Pendiente',
  `monto_pagado` decimal(8,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id_inscripcion`),
  UNIQUE KEY `uq_hoja` (`id_carrera`,`id_disciplina_categoria`),
  KEY `fk_hoja_dc` (`id_disciplina_categoria`),
  CONSTRAINT `fk_hoja_dc` FOREIGN KEY (`id_disciplina_categoria`) REFERENCES `disciplina_categoria` (`id_disciplina_categoria`),
  CONSTRAINT `hoja_inscripcion_ibfk_1` FOREIGN KEY (`id_carrera`) REFERENCES `carrera` (`id_carrera`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_confirmar BEFORE UPDATE ON hoja_inscripcion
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `inscripcion_jugador`
--

DROP TABLE IF EXISTS `inscripcion_jugador`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `inscripcion_jugador` (
  `id_inscripcion` int(11) NOT NULL,
  `id_estudiante` int(11) NOT NULL,
  PRIMARY KEY (`id_inscripcion`,`id_estudiante`),
  KEY `id_estudiante` (`id_estudiante`),
  CONSTRAINT `inscripcion_jugador_ibfk_1` FOREIGN KEY (`id_inscripcion`) REFERENCES `hoja_inscripcion` (`id_inscripcion`),
  CONSTRAINT `inscripcion_jugador_ibfk_2` FOREIGN KEY (`id_estudiante`) REFERENCES `estudiante` (`id_estudiante`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_validar_jugador BEFORE INSERT ON inscripcion_jugador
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_proteger_nomina BEFORE DELETE ON inscripcion_jugador
FOR EACH ROW
BEGIN
  IF EXISTS (SELECT 1 FROM hoja_inscripcion i
      JOIN disciplina_categoria dc USING (id_disciplina_categoria)
      JOIN competencia co USING (id_competencia)
      WHERE i.id_inscripcion = OLD.id_inscripcion AND NOW() > co.fecha_inscripcion_final) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La nómina ya está cerrada';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `partido`
--

DROP TABLE IF EXISTS `partido`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `partido` (
  `id_partido` int(11) NOT NULL AUTO_INCREMENT,
  `id_local` int(11) NOT NULL,
  `id_visitante` int(11) NOT NULL,
  `fecha` date NOT NULL,
  `ausente` enum('Ninguno','Local','Visitante') NOT NULL DEFAULT 'Ninguno',
  `goles_local` int(11) DEFAULT NULL,
  `goles_visitante` int(11) DEFAULT NULL,
  PRIMARY KEY (`id_partido`),
  KEY `id_local` (`id_local`),
  KEY `id_visitante` (`id_visitante`),
  CONSTRAINT `partido_ibfk_1` FOREIGN KEY (`id_local`) REFERENCES `hoja_inscripcion` (`id_inscripcion`),
  CONSTRAINT `partido_ibfk_2` FOREIGN KEY (`id_visitante`) REFERENCES `hoja_inscripcion` (`id_inscripcion`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_partido BEFORE INSERT ON partido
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `tarjeta`
--

DROP TABLE IF EXISTS `tarjeta`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tarjeta` (
  `id_tarjeta` int(11) NOT NULL AUTO_INCREMENT,
  `id_inscripcion` int(11) NOT NULL,
  `id_estudiante` int(11) NOT NULL,
  `tipo` enum('Amarilla','Roja') NOT NULL,
  `multa` decimal(5,2) NOT NULL DEFAULT 0.00,
  `partidos_suspension` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_tarjeta`),
  KEY `id_inscripcion` (`id_inscripcion`,`id_estudiante`),
  CONSTRAINT `tarjeta_ibfk_1` FOREIGN KEY (`id_inscripcion`, `id_estudiante`) REFERENCES `inscripcion_jugador` (`id_inscripcion`, `id_estudiante`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_tarjeta BEFORE INSERT ON tarjeta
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary table structure for view `vw_nomina`
--

DROP TABLE IF EXISTS `vw_nomina`;
/*!50001 DROP VIEW IF EXISTS `vw_nomina`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_nomina` AS SELECT
 1 AS `carrera`,
  1 AS `disciplina`,
  1 AS `categoria`,
  1 AS `cedula`,
  1 AS `jugador` */;
SET character_set_client = @saved_cs_client;

--
-- Current Database: `db_competencias_deportivas_jahir`
--

USE `db_competencias_deportivas_jahir`;

--
-- Final view structure for view `vw_nomina`
--

/*!50001 DROP VIEW IF EXISTS `vw_nomina`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb3 */;
/*!50001 SET character_set_results     = utf8mb3 */;
/*!50001 SET collation_connection      = utf8mb3_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_nomina` AS select `c`.`nombre` AS `carrera`,`d`.`nombre` AS `disciplina`,`dc`.`categoria_genero` AS `categoria`,`e`.`cedula` AS `cedula`,concat(`e`.`nombre`,' ',`e`.`apellidos`) AS `jugador` from (((((`hoja_inscripcion` `i` join `carrera` `c` on(`c`.`id_carrera` = `i`.`id_carrera`)) join `disciplina_categoria` `dc` on(`dc`.`id_disciplina_categoria` = `i`.`id_disciplina_categoria`)) join `disciplina` `d` on(`d`.`id_disciplina` = `dc`.`id_disciplina`)) join `inscripcion_jugador` `ij` on(`ij`.`id_inscripcion` = `i`.`id_inscripcion`)) join `estudiante` `e` on(`e`.`id_estudiante` = `ij`.`id_estudiante`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-14  7:56:07
