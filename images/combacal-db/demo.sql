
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
DROP TABLE IF EXISTS `couchdb_metadata`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `couchdb_metadata` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `worker_id` int(11) DEFAULT NULL,
  `couchdb_url` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_ABEDD13D6B20BA36` (`worker_id`),
  CONSTRAINT `FK_ABEDD13D6B20BA36` FOREIGN KEY (`worker_id`) REFERENCES `worker` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `couchdb_metadata` WRITE;
/*!40000 ALTER TABLE `couchdb_metadata` DISABLE KEYS */;
INSERT INTO `couchdb_metadata` VALUES
(1,1,'http://localhost:5984/userdb-63637731'),
(2,2,'http://localhost:5984/userdb-63637732'),
(3,3,'http://localhost:5984/userdb-63637733'),
(4,4,'http://localhost:5984/userdb-63637734');
/*!40000 ALTER TABLE `couchdb_metadata` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `doctrine_migration_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `doctrine_migration_versions` (
  `version` varchar(191) NOT NULL,
  `executed_at` datetime DEFAULT NULL,
  `execution_time` int(11) DEFAULT NULL,
  PRIMARY KEY (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `doctrine_migration_versions` WRITE;
/*!40000 ALTER TABLE `doctrine_migration_versions` DISABLE KEYS */;
INSERT INTO `doctrine_migration_versions` VALUES
('DoctrineMigrations\\Version20230315093419','2026-12-07 13:51:35',135),
('DoctrineMigrations\\Version20230323140752','2026-12-07 13:51:35',15),
('DoctrineMigrations\\Version20230326152927','2026-12-07 13:51:35',31),
('DoctrineMigrations\\Version20230330072959','2026-12-07 13:51:35',6),
('DoctrineMigrations\\Version20230330181443','2026-12-07 13:51:35',34),
('DoctrineMigrations\\Version20230401083930','2026-12-07 13:51:35',6),
('DoctrineMigrations\\Version20230402092621','2026-12-07 13:51:35',26),
('DoctrineMigrations\\Version20230418082421','2026-12-07 13:51:35',24),
('DoctrineMigrations\\Version20230418140102','2026-12-07 13:51:35',6),
('DoctrineMigrations\\Version20230420093010','2026-12-07 13:51:35',29),
('DoctrineMigrations\\Version20230422075435','2026-12-07 13:51:35',7),
('DoctrineMigrations\\Version20230423093434','2026-12-07 13:51:35',31),
('DoctrineMigrations\\Version20230502091341','2026-12-07 13:51:35',12),
('DoctrineMigrations\\Version20230506064646','2026-12-07 13:51:35',6),
('DoctrineMigrations\\Version20230506070016','2026-12-07 13:51:35',7),
('DoctrineMigrations\\Version20230506070445','2026-12-07 13:51:35',6),
('DoctrineMigrations\\Version20230506084212','2026-12-07 13:51:35',6),
('DoctrineMigrations\\Version20230510045330','2026-12-07 13:51:35',137),
('DoctrineMigrations\\Version20230607195906','2026-12-07 13:51:35',7),
('DoctrineMigrations\\Version20230608145218','2026-12-07 13:51:35',20),
('DoctrineMigrations\\Version20261206000000','2026-12-07 13:51:35',13);
/*!40000 ALTER TABLE `doctrine_migration_versions` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `health_facility`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `health_facility` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(180) NOT NULL,
  `roles` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`roles`)),
  `password` varchar(255) NOT NULL,
  `name` varchar(255) DEFAULT NULL,
  `district` varchar(255) DEFAULT NULL,
  `telephone` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_F87CE91CF85E0677` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `health_facility` WRITE;
/*!40000 ALTER TABLE `health_facility` DISABLE KEYS */;
INSERT INTO `health_facility` VALUES
(1,'hf1@combacal.com','[\"ROLE_USER\",\"ROLE_HF\"]','$2y$13$OIWrvNX6fhYn8jY1mk9lbe7BdFlJ784daGqXpt9sdI2jjdkPXhfGq','HealthFacility1 (Butha-Buthe)','Butha-Buthe District','+26612345678'),
(2,'hf2@combacal.com','[\"ROLE_USER\",\"ROLE_HF\"]','$2y$13$OIWrvNX6fhYn8jY1mk9lbe7BdFlJ784daGqXpt9sdI2jjdkPXhfGq','HealthFacility2 (Butha-Buthe)','Butha-Buthe District','+26612345678');
/*!40000 ALTER TABLE `health_facility` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `health_facility_inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `health_facility_inventory` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `belongs_to_id` int(11) DEFAULT NULL,
  `supply_id` int(11) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_FBD84D9C33C857F5` (`belongs_to_id`),
  KEY `IDX_FBD84D9CFF28C0D8` (`supply_id`),
  CONSTRAINT `FK_FBD84D9C33C857F5` FOREIGN KEY (`belongs_to_id`) REFERENCES `health_facility` (`id`),
  CONSTRAINT `FK_FBD84D9CFF28C0D8` FOREIGN KEY (`supply_id`) REFERENCES `supply` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `health_facility_inventory` WRITE;
/*!40000 ALTER TABLE `health_facility_inventory` DISABLE KEYS */;
/*!40000 ALTER TABLE `health_facility_inventory` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `notification`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `notification` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `receiver_id` int(11) DEFAULT NULL,
  `sender_id` int(11) DEFAULT NULL,
  `message` longtext DEFAULT NULL,
  `read_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `route` varchar(255) DEFAULT NULL,
  `route_arguments` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`route_arguments`)),
  PRIMARY KEY (`id`),
  KEY `IDX_BF5476CACD53EDB6` (`receiver_id`),
  KEY `IDX_BF5476CAF624B39D` (`sender_id`),
  CONSTRAINT `FK_BF5476CACD53EDB6` FOREIGN KEY (`receiver_id`) REFERENCES `user` (`id`),
  CONSTRAINT `FK_BF5476CAF624B39D` FOREIGN KEY (`sender_id`) REFERENCES `user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `notification` WRITE;
/*!40000 ALTER TABLE `notification` DISABLE KEYS */;
INSERT INTO `notification` VALUES
(1,1,1,'(07.12.26 13:51) Order for ccw1: 2x Lancet for 11.10.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":1}'),
(2,1,1,'(07.12.26 13:51) Order for ccw4: 18x HbA1c Device for 03.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":2}'),
(3,1,1,'(07.12.26 13:51) Order for ccw3: 20x Lipid Device for 30.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":3}'),
(4,1,1,'(07.12.26 13:51) Order for ccw2: 2x 10mg Atorvastatin for 03.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":4}'),
(5,1,1,'(07.12.26 13:51) Order for ccw1: 10x 10mg Atorvastatin for 21.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":5}'),
(6,1,1,'(07.12.26 13:51) Order for ccw1: 13x HbA1c Device for 11.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":6}'),
(7,1,1,'(07.12.26 13:51) Order for ccw2: 10x 1000mg Metformin for 23.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":7}'),
(8,1,1,'(07.12.26 13:51) Order for ccw4: 13x HbA1c Device for 06.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":8}'),
(9,1,1,'(07.12.26 13:51) Order for ccw4: 20x Plaster for 17.10.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":9}'),
(10,1,1,'(07.12.26 13:51) Order for ccw3: 1x Lancet for 29.10.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":10}'),
(11,1,1,'(07.12.26 13:51) Order for ccw2: 4x 1000mg Metformin for 16.10.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":11}'),
(12,1,1,'(07.12.26 13:51) Order for ccw4: 13x Glucose Machine for 18.10.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":12}'),
(13,1,1,'(07.12.26 13:51) Order for ccw2: 4x Aspirin for 06.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":13}'),
(14,1,1,'(07.12.26 13:51) Order for ccw1: 11x HbA1c Device for 28.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":14}'),
(15,1,1,'(07.12.26 13:51) Order for ccw4: 4x Plaster for 25.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":15}'),
(16,1,1,'(07.12.26 13:51) Order for ccw2: 20x 1000mg Metformin for 02.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":16}'),
(17,1,1,'(07.12.26 13:51) Order for ccw3: 19x 500mg Metformin for 15.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":17}'),
(18,1,1,'(07.12.26 13:51) Order for ccw1: 20x 10mg Atorvastatin for 30.10.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":18}'),
(19,1,1,'(07.12.26 13:51) Order for ccw2: 4x Lipid Device for 05.11.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":19}'),
(20,1,1,'(07.12.26 13:51) Order for ccw1: 10x 1000mg Metformin for 20.10.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":20}'),
(21,1,1,'(07.12.26 13:51) Order for ccw1: 19x 1000mg Metformin for 08.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":21}'),
(22,1,1,'(07.12.26 13:51) Order for ccw4: 20x Lancet for 20.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":22}'),
(23,1,1,'(07.12.26 13:51) Order for ccw1: 1x 10mg Atorvastatin for 13.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":23}'),
(24,1,1,'(07.12.26 13:51) Order for ccw3: 16x Swabs for 25.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":24}'),
(25,1,1,'(07.12.26 13:51) Order for ccw1: 13x 500mg Metformin for 08.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":25}'),
(26,1,1,'(07.12.26 13:51) Order for ccw1: 3x 1000mg Metformin for 06.01.27',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":26}'),
(27,1,1,'(07.12.26 13:51) Order for ccw2: 10x Swabs for 05.01.27',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":27}'),
(28,1,1,'(07.12.26 13:51) Order for ccw1: 5x Lipid Device for 28.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":28}'),
(29,1,1,'(07.12.26 13:51) Order for ccw3: 18x Aspirin for 02.01.27',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":29}'),
(30,1,1,'(07.12.26 13:51) Order for ccw4: 15x Glucose Machine for 11.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":30}'),
(31,1,1,'(07.12.26 13:51) Order for ccw4: 19x Lipid Device for 17.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":31}'),
(32,1,1,'(07.12.26 13:51) Order for ccw2: 11x Aspirin for 25.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":32}'),
(33,1,1,'(07.12.26 13:51) Order for ccw4: 1x Lancet for 03.01.27',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":33}'),
(34,1,1,'(07.12.26 13:51) Order for ccw2: 7x Gloves for 29.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":34}'),
(35,1,1,'(07.12.26 13:51) Order for ccw1: 6x Gloves for 23.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":35}'),
(36,1,1,'(07.12.26 13:51) Order for ccw3: 6x Swabs for 06.01.27',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":36}'),
(37,1,1,'(07.12.26 13:51) Order for ccw1: 6x 10mg Atorvastatin for 02.01.27',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":37}'),
(38,1,1,'(07.12.26 13:51) Order for ccw2: 9x Lipid Device for 17.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":38}'),
(39,1,1,'(07.12.26 13:51) Order for ccw2: 3x 500mg Metformin for 15.12.26',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":39}'),
(40,1,1,'(07.12.26 13:51) Order for ccw1: 11x Lipid Device for 09.01.27',NULL,'2026-12-07 13:51:37','2026-12-07 13:51:37','order_show','{\"id\":40}');
/*!40000 ALTER TABLE `notification` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `placed_by_id` int(11) NOT NULL,
  `amount` int(11) NOT NULL,
  `status` varchar(255) NOT NULL,
  `pickup_date` datetime NOT NULL,
  `supply_id` int(11) NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_E52FFDEE28753A59` (`placed_by_id`),
  KEY `IDX_E52FFDEEFF28C0D8` (`supply_id`),
  CONSTRAINT `FK_E52FFDEE28753A59` FOREIGN KEY (`placed_by_id`) REFERENCES `worker` (`id`),
  CONSTRAINT `FK_E52FFDEEFF28C0D8` FOREIGN KEY (`supply_id`) REFERENCES `supply` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES
(1,1,2,'picked-up','2026-10-11 23:06:29',3,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(2,4,18,'picked-up','2026-12-03 16:49:00',6,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(3,3,20,'picked-up','2026-11-30 16:14:49',7,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(4,2,2,'picked-up','2026-11-03 21:12:37',10,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(5,1,10,'picked-up','2026-11-21 09:45:00',10,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(6,1,13,'picked-up','2026-11-11 23:46:37',6,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(7,2,10,'picked-up','2026-11-23 06:29:01',9,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(8,4,13,'picked-up','2026-11-06 20:33:10',6,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(9,4,20,'picked-up','2026-10-17 10:43:00',4,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(10,3,1,'picked-up','2026-10-29 13:06:59',3,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(11,2,4,'picked-up','2026-10-16 08:14:37',9,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(12,4,13,'picked-up','2026-10-18 11:47:21',5,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(13,2,4,'picked-up','2026-11-06 23:49:30',11,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(14,1,11,'picked-up','2026-11-28 11:18:15',6,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(15,4,4,'picked-up','2026-11-25 05:04:35',4,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(16,2,20,'picked-up','2026-12-02 05:07:43',9,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(17,3,19,'picked-up','2026-11-15 09:56:22',8,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(18,1,20,'picked-up','2026-10-30 05:58:33',10,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(19,2,4,'picked-up','2026-11-05 23:15:45',7,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(20,1,10,'picked-up','2026-10-20 17:24:24',9,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(21,1,19,'open','2026-12-08 14:58:08',9,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(22,4,20,'available','2026-12-20 07:06:44',3,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(23,1,1,'available','2026-12-13 04:54:15',10,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(24,3,16,'available','2026-12-25 12:30:14',2,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(25,1,13,'open','2026-12-08 15:19:25',8,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(26,1,3,'available','2027-01-06 19:45:57',9,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(27,2,10,'open','2027-01-05 09:40:06',2,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(28,1,5,'open','2026-12-28 21:04:42',7,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(29,3,18,'open','2027-01-02 10:09:49',11,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(30,4,15,'open','2026-12-11 03:15:37',5,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(31,4,19,'open','2026-12-17 11:20:07',7,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(32,2,11,'open','2026-12-25 12:41:02',11,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(33,4,1,'open','2027-01-03 06:17:24',3,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(34,2,7,'open','2026-12-29 14:49:33',1,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(35,1,6,'available','2026-12-23 13:09:38',1,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(36,3,6,'open','2027-01-06 18:53:19',2,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(37,1,6,'open','2027-01-02 05:44:49',10,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(38,2,9,'available','2026-12-17 10:22:25',7,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(39,2,3,'available','2026-12-15 14:03:48',8,'2026-12-07 13:51:36','2026-12-07 13:51:36'),
(40,1,11,'available','2027-01-09 16:36:41',7,'2026-12-07 13:51:36','2026-12-07 13:51:36');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `report`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `report` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `belongs_to_id` int(11) NOT NULL,
  `cht_report_id` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_C42F7784392CA63E` (`cht_report_id`),
  KEY `IDX_C42F778433C857F5` (`belongs_to_id`),
  CONSTRAINT `FK_C42F778433C857F5` FOREIGN KEY (`belongs_to_id`) REFERENCES `worker` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `report` WRITE;
/*!40000 ALTER TABLE `report` DISABLE KEYS */;
/*!40000 ALTER TABLE `report` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `routine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `routine` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `routine` WRITE;
/*!40000 ALTER TABLE `routine` DISABLE KEYS */;
INSERT INTO `routine` VALUES
(1,'Measure blood sugar'),
(2,'Administer 10mg Atorvastatin'),
(3,'Administer Aspirin'),
(4,'Measure HbA1c'),
(5,'Measure lipid'),
(6,'Administer Atorvastatin Pills'),
(7,'Administer 500mg Metformin'),
(8,'Administer 1000mg Metformin');
/*!40000 ALTER TABLE `routine` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `routine_exception`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `routine_exception` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `routine_id` int(11) DEFAULT NULL,
  `field` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`field`)),
  `status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`status`)),
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_B08D0F11F27A94C7` (`routine_id`),
  CONSTRAINT `FK_B08D0F11F27A94C7` FOREIGN KEY (`routine_id`) REFERENCES `routine` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `routine_exception` WRITE;
/*!40000 ALTER TABLE `routine_exception` DISABLE KEYS */;
INSERT INTO `routine_exception` VALUES
(1,2,'[\"atorva_stat\"]','[[\"refused\"]]','In the last report the patient refused'),
(2,2,'[\"atorva_stat\"]','[[\"intolerant\"]]','In the last report the patient was intolerant'),
(3,2,'[\"ass_stat\",\"t_ass_stat\"]','[[\"refused\",\"intolerant\"],[\"refused\",\"intolerant\"]]','In the last two reports the patient was intolerant or refused');
/*!40000 ALTER TABLE `routine_exception` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `routine_supply`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `routine_supply` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `routine_id` int(11) NOT NULL,
  `supply_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_9635A1F3F27A94C7` (`routine_id`),
  KEY `IDX_9635A1F3FF28C0D8` (`supply_id`),
  CONSTRAINT `FK_9635A1F3F27A94C7` FOREIGN KEY (`routine_id`) REFERENCES `routine` (`id`),
  CONSTRAINT `FK_9635A1F3FF28C0D8` FOREIGN KEY (`supply_id`) REFERENCES `supply` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `routine_supply` WRITE;
/*!40000 ALTER TABLE `routine_supply` DISABLE KEYS */;
INSERT INTO `routine_supply` VALUES
(1,1,5,1),
(2,1,1,1),
(3,1,2,1),
(4,1,4,1),
(5,1,3,1),
(6,4,6,1),
(7,4,4,1),
(8,4,3,1),
(9,4,1,1),
(10,4,2,1),
(11,5,7,1),
(12,5,4,1),
(13,5,3,1),
(14,5,1,1),
(15,5,2,1),
(16,6,10,1),
(17,3,11,1),
(18,7,8,1),
(19,8,9,1),
(20,2,10,1);
/*!40000 ALTER TABLE `routine_supply` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `supply`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `supply` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type_id` int(11) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `description` longtext DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_D219948CC54C8C93` (`type_id`),
  CONSTRAINT `FK_D219948CC54C8C93` FOREIGN KEY (`type_id`) REFERENCES `supply_type` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `supply` WRITE;
/*!40000 ALTER TABLE `supply` DISABLE KEYS */;
INSERT INTO `supply` VALUES
(1,1,'Gloves','Protective coverings for the hands used in medical settings.'),
(2,2,'Swabs','Small sterile sticks used for various medical purposes.'),
(3,2,'Lancet','Small, sharp instrument for pricking the skin to obtain blood samples.'),
(4,2,'Plaster','Flexible material with adhesive backing used to cover minor wounds.'),
(5,4,'Glucose Machine','Portable electronic device for measuring blood glucose levels.'),
(6,4,'HbA1c Device','Medical device for measuring average blood sugar level over the past months.'),
(7,4,'Lipid Device','Diagnostic tool for measuring various components of lipids in the blood.'),
(8,3,'500mg Metformin','Oral medication for managing type 2 diabetes.'),
(9,3,'1000mg Metformin','Oral medication with a higher dosage for managing diabetes.'),
(10,3,'10mg Atorvastatin','Medication for managing high cholesterol levels and reducing cardiovascular risk.'),
(11,3,'Aspirin','Common medication with analgesic, anti-inflammatory, and antiplatelet properties.');
/*!40000 ALTER TABLE `supply` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `supply_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `supply_type` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `icon` varchar(255) DEFAULT NULL,
  `consumable` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `supply_type` WRITE;
/*!40000 ALTER TABLE `supply_type` DISABLE KEYS */;
INSERT INTO `supply_type` VALUES
(1,'Gloves','fa-solid fa-mitten',1),
(2,'Consumables','fa-solid fa-bandage',1),
(3,'Pills','fa-solid fa-pills',1),
(4,'Device','fa-solid fa-pager',0);
/*!40000 ALTER TABLE `supply_type` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `task`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `cht_id` longtext DEFAULT NULL,
  `due_on` datetime NOT NULL,
  `task_of_id` int(11) NOT NULL,
  `form` longtext DEFAULT NULL,
  `state` longtext DEFAULT NULL,
  `contact` longtext DEFAULT NULL,
  `task_type_id` int(11) DEFAULT NULL,
  `report_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_527EDB259DA9B85C` (`task_of_id`),
  KEY `IDX_527EDB25DAADA679` (`task_type_id`),
  KEY `IDX_527EDB254BD2A4C0` (`report_id`),
  CONSTRAINT `FK_527EDB254BD2A4C0` FOREIGN KEY (`report_id`) REFERENCES `report` (`id`),
  CONSTRAINT `FK_527EDB259DA9B85C` FOREIGN KEY (`task_of_id`) REFERENCES `worker` (`id`),
  CONSTRAINT `FK_527EDB25DAADA679` FOREIGN KEY (`task_type_id`) REFERENCES `task_type` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `task` WRITE;
/*!40000 ALTER TABLE `task` DISABLE KEYS */;
/*!40000 ALTER TABLE `task` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `task_routine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_routine` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `task_id` int(11) NOT NULL,
  `routine_id` int(11) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_5417F23C8DB60186` (`task_id`),
  KEY `IDX_5417F23CF27A94C7` (`routine_id`),
  CONSTRAINT `FK_5417F23C8DB60186` FOREIGN KEY (`task_id`) REFERENCES `task` (`id`),
  CONSTRAINT `FK_5417F23CF27A94C7` FOREIGN KEY (`routine_id`) REFERENCES `routine` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `task_routine` WRITE;
/*!40000 ALTER TABLE `task_routine` DISABLE KEYS */;
/*!40000 ALTER TABLE `task_routine` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `task_routine_exception`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_routine_exception` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `task_id` int(11) DEFAULT NULL,
  `routine_exception_id` int(11) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_597E534C8DB60186` (`task_id`),
  KEY `IDX_597E534C6F34EF95` (`routine_exception_id`),
  CONSTRAINT `FK_597E534C6F34EF95` FOREIGN KEY (`routine_exception_id`) REFERENCES `routine_exception` (`id`),
  CONSTRAINT `FK_597E534C8DB60186` FOREIGN KEY (`task_id`) REFERENCES `task` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `task_routine_exception` WRITE;
/*!40000 ALTER TABLE `task_routine_exception` DISABLE KEYS */;
/*!40000 ALTER TABLE `task_routine_exception` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `task_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_type` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `form` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `task_type` WRITE;
/*!40000 ALTER TABLE `task_type` DISABLE KEYS */;
INSERT INTO `task_type` VALUES
(1,'Diabetes Form','dm_int'),
(2,'Diabetes Form','dm_cont'),
(3,'Cohort Form','cohort_bsl'),
(4,'Flow Decider Form','flow_decider'),
(5,'(Pre)Diabetes Twic 6 Month','dtwic_baseline'),
(6,'Household Form','hh_form'),
(7,'Consent Form','econsent');
/*!40000 ALTER TABLE `task_type` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `task_type_routine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_type_routine` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `task_type_id` int(11) NOT NULL,
  `routine_id` int(11) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_AB46930EDAADA679` (`task_type_id`),
  KEY `IDX_AB46930EF27A94C7` (`routine_id`),
  CONSTRAINT `FK_AB46930EDAADA679` FOREIGN KEY (`task_type_id`) REFERENCES `task_type` (`id`),
  CONSTRAINT `FK_AB46930EF27A94C7` FOREIGN KEY (`routine_id`) REFERENCES `routine` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `task_type_routine` WRITE;
/*!40000 ALTER TABLE `task_type_routine` DISABLE KEYS */;
INSERT INTO `task_type_routine` VALUES
(1,1,1,'Standard for this TaskType'),
(2,1,2,'Standard for this TaskType'),
(3,1,3,'Standard for this TaskType'),
(4,1,4,'Standard for this TaskType'),
(5,1,5,'Standard for this TaskType'),
(6,2,1,'Standard for this TaskType'),
(7,2,6,'Standard for this TaskType'),
(8,2,3,'Standard for this TaskType'),
(9,2,4,'Standard for this TaskType'),
(10,2,5,'Standard for this TaskType');
/*!40000 ALTER TABLE `task_type_routine` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(180) NOT NULL,
  `roles` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`roles`)),
  `password` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_8D93D649F85E0677` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `user` WRITE;
/*!40000 ALTER TABLE `user` DISABLE KEYS */;
INSERT INTO `user` VALUES
(1,'admin@combacal.com','[\"ROLE_ADMIN\"]','$2y$13$OIWrvNX6fhYn8jY1mk9lbe7BdFlJ784daGqXpt9sdI2jjdkPXhfGq');
/*!40000 ALTER TABLE `user` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `worker`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `worker` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `belongs_to_id` int(11) DEFAULT NULL,
  `username` varchar(180) NOT NULL,
  `roles` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`roles`)),
  `password` varchar(255) NOT NULL,
  `cht_user` varchar(255) NOT NULL,
  `given_name` varchar(255) DEFAULT NULL,
  `family_name` varchar(255) DEFAULT NULL,
  `telephone` varchar(255) DEFAULT NULL,
  `village_name` varchar(255) DEFAULT NULL,
  `group_type` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_9FB2BF62F85E0677` (`username`),
  UNIQUE KEY `UNIQ_9FB2BF62538642B` (`cht_user`),
  KEY `IDX_9FB2BF6233C857F5` (`belongs_to_id`),
  CONSTRAINT `FK_9FB2BF6233C857F5` FOREIGN KEY (`belongs_to_id`) REFERENCES `health_facility` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `worker` WRITE;
/*!40000 ALTER TABLE `worker` DISABLE KEYS */;
INSERT INTO `worker` VALUES
(1,1,'ccw1','[\"ROLE_USER\",\"ROLE_CCW\"]','$2y$13$OIWrvNX6fhYn8jY1mk9lbe7BdFlJ784daGqXpt9sdI2jjdkPXhfGq','mastergroup','Harmony','Erdman','+26612345678','Butha-Buthe','Intervention'),
(2,1,'ccw2','[\"ROLE_USER\",\"ROLE_CCW\"]','$2y$13$OIWrvNX6fhYn8jY1mk9lbe7BdFlJ784daGqXpt9sdI2jjdkPXhfGq','test','Miguel','Konopelski','+26612345678','Butha-Buthe','Control'),
(3,1,'ccw3','[\"ROLE_USER\",\"ROLE_CCW\"]','$2y$13$OIWrvNX6fhYn8jY1mk9lbe7BdFlJ784daGqXpt9sdI2jjdkPXhfGq','sesale_vcl','Audie','Abbott','+26612345678','Hlotse','Intervention'),
(4,1,'ccw4','[\"ROLE_USER\",\"ROLE_CCW\"]','$2y$13$OIWrvNX6fhYn8jY1mk9lbe7BdFlJ784daGqXpt9sdI2jjdkPXhfGq','random_ccw','Brody','Reilly','+26612345678','Hlotse','Control');
/*!40000 ALTER TABLE `worker` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `worker_inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `worker_inventory` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `belongs_to_id` int(11) DEFAULT NULL,
  `supply_id` int(11) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_332DE72533C857F5` (`belongs_to_id`),
  KEY `IDX_332DE725FF28C0D8` (`supply_id`),
  CONSTRAINT `FK_332DE72533C857F5` FOREIGN KEY (`belongs_to_id`) REFERENCES `worker` (`id`),
  CONSTRAINT `FK_332DE725FF28C0D8` FOREIGN KEY (`supply_id`) REFERENCES `supply` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `worker_inventory` WRITE;
/*!40000 ALTER TABLE `worker_inventory` DISABLE KEYS */;
/*!40000 ALTER TABLE `worker_inventory` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

