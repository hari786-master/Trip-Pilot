mysqldump: [Warning] Using a password on the command line interface can be insecure.
-- MySQL dump 10.13  Distrib 8.0.40, for Linux (x86_64)
--
-- Host: localhost    Database: trip_management_system
-- ------------------------------------------------------
-- Server version	8.0.40-0ubuntu0.20.04.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `trip_management_system`
--

/*!40000 DROP DATABASE IF EXISTS `trip_management_system`*/;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `trip_management_system` /*!40100 DEFAULT CHARACTER SET utf8mb3 */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `trip_management_system`;

--
-- Table structure for table `activities`
--

DROP TABLE IF EXISTS `activities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `activities` (
  `activity_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `activity_name` varchar(150) NOT NULL,
  `activity_type` enum('INDOOR','OUTDOOR','TEAM','INDIVIDUAL') DEFAULT NULL,
  `activity_date` date DEFAULT NULL,
  `activity_time` time DEFAULT NULL,
  `reward_type` enum('NONE','CASH','GIFT','TROPHY') DEFAULT 'NONE',
  `reward_description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`activity_id`),
  KEY `trip_id` (`trip_id`),
  CONSTRAINT `activities_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `activities`
--

LOCK TABLES `activities` WRITE;
/*!40000 ALTER TABLE `activities` DISABLE KEYS */;
/*!40000 ALTER TABLE `activities` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `activity_participants`
--

DROP TABLE IF EXISTS `activity_participants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity_participants` (
  `participant_id` int NOT NULL AUTO_INCREMENT,
  `activity_id` int NOT NULL,
  `user_id` int NOT NULL,
  PRIMARY KEY (`participant_id`),
  UNIQUE KEY `activity_id` (`activity_id`,`user_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `activity_participants_ibfk_1` FOREIGN KEY (`activity_id`) REFERENCES `activities` (`activity_id`) ON DELETE CASCADE,
  CONSTRAINT `activity_participants_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `activity_participants`
--

LOCK TABLES `activity_participants` WRITE;
/*!40000 ALTER TABLE `activity_participants` DISABLE KEYS */;
/*!40000 ALTER TABLE `activity_participants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `balances`
--

DROP TABLE IF EXISTS `balances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `balances` (
  `balance_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `user_id` int NOT NULL,
  `balance_amount` decimal(10,2) NOT NULL,
  PRIMARY KEY (`balance_id`),
  UNIQUE KEY `trip_id` (`trip_id`,`user_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `balances_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `balances_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=57 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `balances`
--

LOCK TABLES `balances` WRITE;
/*!40000 ALTER TABLE `balances` DISABLE KEYS */;
/*!40000 ALTER TABLE `balances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expense_category`
--

DROP TABLE IF EXISTS `expense_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expense_category` (
  `category_id` int NOT NULL AUTO_INCREMENT,
  `category_name` varchar(100) NOT NULL,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `category_name` (`category_name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expense_category`
--

LOCK TABLES `expense_category` WRITE;
/*!40000 ALTER TABLE `expense_category` DISABLE KEYS */;
INSERT INTO `expense_category` VALUES (2,'ACCOMMODATION'),(1,'FOOD'),(4,'OTHERS'),(3,'TRAVEL');
/*!40000 ALTER TABLE `expense_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses`
--

DROP TABLE IF EXISTS `expenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses` (
  `expense_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `paid_by` int NOT NULL,
  `category_id` int NOT NULL,
  `expense_date` datetime DEFAULT CURRENT_TIMESTAMP,
  `description` text,
  PRIMARY KEY (`expense_id`),
  KEY `trip_id` (`trip_id`),
  KEY `paid_by` (`paid_by`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `expenses_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `expenses_ibfk_2` FOREIGN KEY (`paid_by`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `expenses_ibfk_3` FOREIGN KEY (`category_id`) REFERENCES `expense_category` (`category_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=102 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses`
--

LOCK TABLES `expenses` WRITE;
/*!40000 ALTER TABLE `expenses` DISABLE KEYS */;
INSERT INTO `expenses` VALUES (61,74,100.00,11,1,'2026-03-02 09:19:34','summa'),(62,74,2500.00,11,1,'2026-03-02 18:49:48','Lunch at Beach Shack – seafood platter, drinks, and desserts for 4 members.'),(63,74,8000.00,11,2,'2026-03-02 18:50:07','Hotel booking for 2 nights at a beachside resort (2 rooms).'),(64,74,1500.00,11,4,'2026-03-02 18:50:56','Water sports activity – Jet ski and parasailing.'),(65,74,1200.00,11,1,'2026-03-02 18:52:19','Breakfast buffet at hotel for 4 members'),(66,74,3800.00,11,1,'2026-03-02 18:52:42','Dinner at seaside restaurant – seafood and beverages'),(67,74,950.00,11,1,'2026-03-02 18:53:00','Evening snacks and coffee at beach café'),(68,74,12000.00,11,2,'2026-03-02 18:53:18','3-night stay at beach resort (2 deluxe rooms)'),(69,74,2000.00,11,2,'2026-03-02 18:53:37','Early check-in and service charges'),(70,74,2200.00,11,3,'2026-03-02 18:54:06','Fuel charges for sightseeing'),(71,74,1800.00,11,3,'2026-03-02 18:54:17','Local auto and cab rides'),(72,74,2500.00,11,4,'2026-03-02 18:54:37','Parasailing and banana boat ride'),(73,74,1000.00,11,4,'2026-03-02 18:55:02','Entry tickets to Fort Aguada'),(74,74,4500.00,11,3,'2026-03-02 18:55:21','Self-drive car rental for 2 days'),(75,74,3000.00,11,4,'2026-03-02 18:55:43','Night club entry and DJ cover charges'),(76,85,1000.00,10,1,'2026-03-03 03:32:42','Dinner at beach restaurant'),(77,85,800.00,10,3,'2026-03-03 03:33:26','Local taxi charges'),(78,85,1500.00,10,4,'2026-03-03 03:34:25','Boat ride activity'),(79,85,950.00,10,4,'2026-03-03 03:35:04','Entry tickets for sightseeing'),(80,88,10000.00,9,3,'2026-03-03 03:38:14','trip start'),(81,88,5000.00,9,2,'2026-03-03 03:39:03','stay comfort'),(82,88,1000.00,9,1,'2026-03-03 03:39:32','morning breakfast'),(83,89,2000.00,13,1,'2026-03-03 03:44:03','food'),(84,89,29000.00,13,2,'2026-03-03 03:44:21','Accommodation'),(85,89,50000.00,13,3,'2026-03-03 03:44:35','travel'),(86,89,20000.00,13,2,'2026-03-03 03:44:53','Stay'),(87,89,3000.00,13,3,'2026-03-03 03:45:16','Forest'),(88,89,10000.00,13,1,'2026-03-03 03:45:34','Hotel'),(89,89,20000.00,13,4,'2026-03-03 03:45:52','Dress'),(90,89,35000.00,13,2,'2026-03-03 03:46:06','2nd Day'),(91,86,10000.00,13,2,'2026-03-03 03:46:58','Day1'),(92,86,20000.00,13,1,'2026-03-03 03:47:16','Day1 Lunch'),(93,86,4000.00,13,4,'2026-03-03 03:47:31','Park'),(94,86,23000.00,13,3,'2026-03-03 03:47:55','Beach'),(95,74,2000.00,11,1,'2026-03-03 04:15:30','We had a snack'),(96,74,1000.00,11,4,'2026-03-03 06:54:43','Temp'),(97,74,200.00,11,1,'2026-03-03 07:09:29','snack'),(98,74,100.00,11,2,'2026-03-03 09:33:43','rentel stay'),(99,91,3000.00,11,2,'2026-03-03 10:00:45','Temp Rental'),(100,74,2000.00,11,4,'2026-03-03 10:29:15','This is for activity'),(101,74,1000.00,11,1,'2026-03-03 11:28:30','For dinner');
/*!40000 ALTER TABLE `expenses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `food_entries`
--

DROP TABLE IF EXISTS `food_entries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `food_entries` (
  `food_entry_id` int NOT NULL AUTO_INCREMENT,
  `food_id` int NOT NULL,
  `user_id` int NOT NULL,
  `amount` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`food_entry_id`),
  KEY `food_id` (`food_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `food_entries_ibfk_1` FOREIGN KEY (`food_id`) REFERENCES `food_menu` (`food_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `food_entries_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `food_entries`
--

LOCK TABLES `food_entries` WRITE;
/*!40000 ALTER TABLE `food_entries` DISABLE KEYS */;
/*!40000 ALTER TABLE `food_entries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `food_menu`
--

DROP TABLE IF EXISTS `food_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `food_menu` (
  `food_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `food_name` varchar(150) NOT NULL,
  `veg_nonveg` enum('VEG','NON_VEG') NOT NULL,
  PRIMARY KEY (`food_id`),
  KEY `trip_id` (`trip_id`),
  CONSTRAINT `food_menu_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `food_menu`
--

LOCK TABLES `food_menu` WRITE;
/*!40000 ALTER TABLE `food_menu` DISABLE KEYS */;
/*!40000 ALTER TABLE `food_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `itinerary`
--

DROP TABLE IF EXISTS `itinerary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `itinerary` (
  `itinerary_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `itinerary_date` date NOT NULL,
  `day_number` int NOT NULL,
  PRIMARY KEY (`itinerary_id`),
  KEY `trip_id` (`trip_id`),
  CONSTRAINT `itinerary_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=460 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `itinerary`
--

LOCK TABLES `itinerary` WRITE;
/*!40000 ALTER TABLE `itinerary` DISABLE KEYS */;
INSERT INTO `itinerary` VALUES (322,74,'2026-03-02',1),(323,74,'2026-03-03',2),(324,74,'2026-03-04',3),(325,74,'2026-03-05',4),(326,74,'2026-03-06',5),(327,74,'2026-03-07',6),(328,74,'2026-03-08',7),(329,74,'2026-03-09',8),(330,74,'2026-03-10',9),(331,74,'2026-03-11',10),(332,74,'2026-03-12',11),(333,74,'2026-03-13',12),(334,74,'2026-03-14',13),(335,74,'2026-03-15',14),(336,74,'2026-03-16',15),(337,74,'2026-03-17',16),(338,74,'2026-03-18',17),(339,74,'2026-03-19',18),(340,74,'2026-03-20',19),(341,74,'2026-03-21',20),(342,74,'2026-03-22',21),(343,74,'2026-03-23',22),(344,74,'2026-03-24',23),(345,74,'2026-03-25',24),(346,74,'2026-03-26',25),(347,74,'2026-03-27',26),(348,74,'2026-03-28',27),(349,74,'2026-03-29',28),(350,74,'2026-03-30',29),(351,74,'2026-03-31',30),(352,74,'2026-04-01',31),(353,74,'2026-04-02',32),(356,76,'2026-03-12',1),(357,76,'2026-03-13',2),(358,76,'2026-03-14',3),(359,76,'2026-03-15',4),(360,76,'2026-03-16',5),(361,76,'2026-03-17',6),(362,76,'2026-03-18',7),(363,76,'2026-03-19',8),(364,76,'2026-03-20',9),(365,76,'2026-03-21',10),(366,76,'2026-03-22',11),(367,76,'2026-03-23',12),(368,76,'2026-03-24',13),(369,76,'2026-03-25',14),(370,76,'2026-03-26',15),(371,76,'2026-03-27',16),(372,76,'2026-03-28',17),(373,76,'2026-03-29',18),(374,76,'2026-03-30',19),(375,76,'2026-03-31',20),(376,76,'2026-04-01',21),(377,76,'2026-04-02',22),(378,76,'2026-04-03',23),(379,76,'2026-04-04',24),(380,76,'2026-04-05',25),(381,76,'2026-04-06',26),(382,76,'2026-04-07',27),(383,76,'2026-04-08',28),(384,76,'2026-04-09',29),(385,76,'2026-04-10',30),(386,76,'2026-04-11',31),(387,76,'2026-04-12',32),(388,77,'2026-03-03',1),(389,77,'2026-03-04',2),(390,78,'2026-03-02',1),(391,78,'2026-03-03',2),(392,78,'2026-03-04',3),(402,81,'2026-03-15',1),(403,81,'2026-03-16',2),(404,81,'2026-03-17',3),(405,82,'2026-03-10',1),(406,82,'2026-03-11',2),(407,83,'2026-03-10',1),(408,83,'2026-03-11',2),(409,83,'2026-03-12',3),(410,83,'2026-03-13',4),(411,83,'2026-03-14',5),(412,83,'2026-03-15',6),(413,83,'2026-03-16',7),(414,83,'2026-03-17',8),(415,84,'2026-09-20',1),(416,84,'2026-09-21',2),(417,84,'2026-09-22',3),(418,84,'2026-09-23',4),(419,84,'2026-09-24',5),(420,84,'2026-09-25',6),(421,84,'2026-09-26',7),(422,85,'2027-01-14',1),(423,85,'2027-01-15',2),(424,85,'2027-01-16',3),(425,85,'2027-01-17',4),(426,85,'2027-01-18',5),(427,85,'2027-01-19',6),(428,85,'2027-01-20',7),(429,86,'2027-02-24',1),(430,86,'2027-02-25',2),(431,86,'2027-02-26',3),(432,86,'2027-02-27',4),(433,86,'2027-02-28',5),(434,87,'2026-05-06',1),(435,87,'2026-05-07',2),(436,87,'2026-05-08',3),(437,87,'2026-05-09',4),(438,87,'2026-05-10',5),(439,87,'2026-05-11',6),(440,87,'2026-05-12',7),(441,88,'2026-08-11',1),(442,88,'2026-08-12',2),(443,88,'2026-08-13',3),(444,88,'2026-08-14',4),(445,88,'2026-08-15',5),(446,89,'2026-12-15',1),(447,89,'2026-12-16',2),(448,89,'2026-12-17',3),(449,89,'2026-12-18',4),(450,89,'2026-12-19',5),(451,89,'2026-12-20',6),(452,90,'2090-11-11',1),(453,90,'2090-11-12',2),(454,91,'2090-11-11',1),(455,91,'2090-11-12',2),(456,91,'2090-11-13',3),(457,92,'2027-11-13',1),(458,92,'2027-11-14',2),(459,92,'2027-11-15',3);
/*!40000 ALTER TABLE `itinerary` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `itinerary_details`
--

DROP TABLE IF EXISTS `itinerary_details`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `itinerary_details` (
  `detail_id` int NOT NULL AUTO_INCREMENT,
  `itinerary_id` int NOT NULL,
  `start_time` time DEFAULT NULL,
  `end_time` time DEFAULT NULL,
  `description` text,
  PRIMARY KEY (`detail_id`),
  KEY `itinerary_id` (`itinerary_id`),
  CONSTRAINT `itinerary_details_ibfk_1` FOREIGN KEY (`itinerary_id`) REFERENCES `itinerary` (`itinerary_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=359 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `itinerary_details`
--

LOCK TABLES `itinerary_details` WRITE;
/*!40000 ALTER TABLE `itinerary_details` DISABLE KEYS */;
INSERT INTO `itinerary_details` VALUES (355,322,'13:11:00','14:22:00','Going for hidden waterfalls'),(356,446,'09:00:00','10:00:00','Morning Breakfast'),(357,323,'01:12:00','02:00:00','Going For Midnight Dinner'),(358,324,'13:00:00','14:00:00','Going for lunch');
/*!40000 ALTER TABLE `itinerary_details` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `locations`
--

DROP TABLE IF EXISTS `locations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `locations` (
  `location_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `name` varchar(150) DEFAULT NULL,
  `location_type` enum('CITY','TEMPLE','BEACH','HILL','MUSEUM','PARK','HOTEL','OTHER') DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `visit_status` enum('PLANNED','VISITED','SKIPPED') DEFAULT 'PLANNED',
  `notes` text,
  PRIMARY KEY (`location_id`),
  KEY `trip_id` (`trip_id`),
  CONSTRAINT `locations_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `locations`
--

LOCK TABLES `locations` WRITE;
/*!40000 ALTER TABLE `locations` DISABLE KEYS */;
/*!40000 ALTER TABLE `locations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notification_types`
--

DROP TABLE IF EXISTS `notification_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notification_types` (
  `type_id` int NOT NULL AUTO_INCREMENT,
  `type_code` varchar(50) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`type_id`),
  UNIQUE KEY `type_code` (`type_code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notification_types`
--

LOCK TABLES `notification_types` WRITE;
/*!40000 ALTER TABLE `notification_types` DISABLE KEYS */;
INSERT INTO `notification_types` VALUES (1,'INVITATION','Notification when an invitation is sent'),(2,'MEMBER REMOVED','Notification when a member is removed'),(3,'ROLE UPDATE','Notification when a role is updated');
/*!40000 ALTER TABLE `notification_types` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notification_users`
--

DROP TABLE IF EXISTS `notification_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notification_users` (
  `notification_user_id` int NOT NULL AUTO_INCREMENT,
  `notification_id` int NOT NULL,
  `user_id` int NOT NULL,
  `is_read` tinyint(1) DEFAULT '0',
  `read_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `sender_id` int NOT NULL,
  PRIMARY KEY (`notification_user_id`),
  UNIQUE KEY `notification_id` (`notification_id`,`user_id`),
  KEY `sender_id` (`sender_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `notification_users_ibfk_1` FOREIGN KEY (`sender_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `notification_users_ibfk_2` FOREIGN KEY (`notification_id`) REFERENCES `notifications` (`notification_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `notification_users_ibfk_3` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=109 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notification_users`
--

LOCK TABLES `notification_users` WRITE;
/*!40000 ALTER TABLE `notification_users` DISABLE KEYS */;
INSERT INTO `notification_users` VALUES (24,113,17,0,NULL,'2026-03-02 06:56:58',11),(26,115,15,0,NULL,'2026-03-02 06:59:01',11),(27,116,12,0,NULL,'2026-03-02 06:59:24',11),(31,120,19,0,NULL,'2026-03-02 07:06:38',9),(34,123,24,0,NULL,'2026-03-02 09:04:48',11),(37,126,29,0,NULL,'2026-03-02 09:17:09',11),(38,127,28,0,NULL,'2026-03-02 09:17:25',11),(42,131,32,0,NULL,'2026-03-02 09:32:13',11),(44,133,31,0,NULL,'2026-03-02 09:32:52',11),(47,136,10,0,NULL,'2026-03-02 10:53:39',11),(48,137,10,0,NULL,'2026-03-02 10:59:58',11),(49,138,10,0,NULL,'2026-03-02 11:00:06',11),(50,139,34,0,NULL,'2026-03-02 11:02:56',9),(54,143,10,0,NULL,'2026-03-02 11:42:16',11),(76,165,13,0,NULL,'2026-03-03 03:43:30',11),(92,181,37,0,NULL,'2026-03-03 04:14:24',11),(96,185,9,0,NULL,'2026-03-03 06:32:12',11),(98,187,9,0,NULL,'2026-03-03 07:00:58',11),(100,189,9,0,NULL,'2026-03-03 07:02:24',11),(101,190,9,0,NULL,'2026-03-03 09:01:25',11),(103,192,9,0,NULL,'2026-03-03 09:05:14',11),(105,194,10,0,NULL,'2026-03-03 09:15:54',11),(106,195,9,0,NULL,'2026-03-03 09:16:18',11),(108,197,9,0,NULL,'2026-03-03 09:59:29',11);
/*!40000 ALTER TABLE `notification_users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `notification_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `type_id` int NOT NULL,
  `message` varchar(255) DEFAULT NULL,
  `notify_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`notification_id`),
  KEY `trip_id` (`trip_id`),
  KEY `type_id` (`type_id`),
  CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE,
  CONSTRAINT `notifications_ibfk_2` FOREIGN KEY (`type_id`) REFERENCES `notification_types` (`type_id`)
) ENGINE=InnoDB AUTO_INCREMENT=198 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES (110,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Organizer\".','2026-03-02 06:55:24'),(111,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Organizer\".','2026-03-02 06:55:46'),(112,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 06:56:24'),(113,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 06:56:58'),(114,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 06:58:58'),(115,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 06:59:01'),(116,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 06:59:24'),(117,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 07:03:58'),(118,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 07:04:27'),(119,74,3,'Your role has been updated ORGANIZER in the trip \"Goa Beach Escape\" by the organizer.','2026-03-02 07:04:29'),(120,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 07:06:38'),(122,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Financial_manager\".','2026-03-02 09:04:39'),(123,74,3,'Your role has been updated MEMBER in the trip \"Goa Beach Escape\" by the organizer.','2026-03-02 09:04:48'),(124,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 09:14:57'),(125,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 09:16:49'),(126,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 09:17:09'),(127,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 09:17:25'),(128,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 09:17:54'),(129,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 09:19:04'),(130,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 09:31:25'),(131,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 09:32:13'),(132,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Financial_manager\".','2026-03-02 09:32:47'),(133,74,3,'Your role has been updated MEMBER in the trip \"Goa Beach Escape\" by the organizer.','2026-03-02 09:32:52'),(135,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Organizer\".','2026-03-02 09:40:47'),(136,74,3,'Your role has been updated MEMBER in the trip \"Goa Beach Escape\" by the organizer.','2026-03-02 10:53:39'),(137,74,3,'Your role has been updated ORGANIZER in the trip \"Goa Beach Escape\" by the organizer.','2026-03-02 10:59:58'),(138,74,3,'Your role has been updated MEMBER in the trip \"Goa Beach Escape\" by the organizer.','2026-03-02 11:00:06'),(139,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 11:02:56'),(143,74,2,'You have been removed from the trip \"Goa Beach Escape\" by the organizer.','2026-03-02 11:42:16'),(144,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Financial_manager\".','2026-03-02 11:42:27'),(145,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 11:46:10'),(146,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Member\".','2026-03-02 12:42:12'),(147,74,1,'You have been invited to join the trip \"Goa Beach Escape as a \"Organizer\".','2026-03-02 12:53:05'),(151,84,1,'You have been invited to join the trip \"Tea Trails Adventure as a \"Organizer\".','2026-03-03 03:27:55'),(152,84,1,'You have been invited to join the trip \"Tea Trails Adventure as a \"Organizer\".','2026-03-03 03:28:14'),(153,85,1,'You have been invited to join the trip \"Island Dream Quest  as a \"Organizer\".','2026-03-03 03:28:42'),(154,85,1,'You have been invited to join the trip \"Island Dream Quest  as a \"Organizer\".','2026-03-03 03:28:57'),(155,86,1,'You have been invited to join the trip \"Royal Desert Adventure as a \"Organizer\".','2026-03-03 03:29:27'),(156,86,1,'You have been invited to join the trip \"Royal Desert Adventure as a \"Organizer\".','2026-03-03 03:29:45'),(157,89,1,'You have been invited to join the trip \"Island Adventure Dream as a \"Organizer\".','2026-03-03 03:35:51'),(158,89,1,'You have been invited to join the trip \"Island Adventure Dream as a \"Organizer\".','2026-03-03 03:36:17'),(159,88,1,'You have been invited to join the trip \"Backwater Bliss Journey as a \"Organizer\".','2026-03-03 03:36:47'),(160,88,1,'You have been invited to join the trip \"Backwater Bliss Journey as a \"Organizer\".','2026-03-03 03:37:06'),(161,89,1,'You have been invited to join the trip \"Island Adventure Dream as a \"Financial_manager\".','2026-03-03 03:41:32'),(162,88,1,'You have been invited to join the trip \"Backwater Bliss Journey as a \"Organizer\".','2026-03-03 03:41:54'),(163,86,1,'You have been invited to join the trip \"Royal Desert Adventure as a \"Organizer\".','2026-03-03 03:42:19'),(164,85,1,'You have been invited to join the trip \"Island Dream Quest  as a \"Organizer\".','2026-03-03 03:42:39'),(165,89,3,'Your role has been updated ORGANIZER in the trip \"Island Adventure Dream\" by the organizer.','2026-03-03 03:43:30'),(166,86,1,'You have been invited to join the trip \"Royal Desert Adventure as a \"Member\".','2026-03-03 03:50:23'),(167,89,1,'You have been invited to join the trip \"Island Adventure Dream as a \"Member\".','2026-03-03 04:04:55'),(168,85,1,'You have been invited to join the trip \"Island Dream Quest  as a \"Member\".','2026-03-03 04:05:22'),(169,84,1,'You have been invited to join the trip \"Tea Trails Adventure as a \"Member\".','2026-03-03 04:05:48'),(170,89,1,'You have been invited to join the trip \"Island Adventure Dream as a \"Financial_manager\".','2026-03-03 04:05:56'),(171,88,1,'You have been invited to join the trip \"Backwater Bliss Journey as a \"Financial_manager\".','2026-03-03 04:06:08'),(172,85,1,'You have been invited to join the trip \"Island Dream Quest  as a \"Financial_manager\".','2026-03-03 04:06:26'),(173,84,1,'You have been invited to join the trip \"Tea Trails Adventure as a \"Financial_manager\".','2026-03-03 04:06:35'),(175,89,1,'You have been invited to join the trip \"Island Adventure Dream as a \"Financial_manager\".','2026-03-03 04:08:13'),(176,88,1,'You have been invited to join the trip \"Backwater Bliss Journey as a \"Financial_manager\".','2026-03-03 04:09:25'),(177,86,1,'You have been invited to join the trip \"Royal Desert Adventure as a \"Financial_manager\".','2026-03-03 04:09:35'),(178,85,1,'You have been invited to join the trip \"Island Dream Quest  as a \"Financial_manager\".','2026-03-03 04:09:54'),(179,84,1,'You have been invited to join the trip \"Tea Trails Adventure as a \"Financial_manager\".','2026-03-03 04:10:10'),(181,74,3,'Your role has been updated FINANCIAL_MANAGER in the trip \"Goa Beach Escape\" by the organizer.','2026-03-03 04:14:23'),(184,90,1,'You have been invited to join the trip \"ZS 2027 as a \"Member\".','2026-03-03 04:58:55'),(185,90,2,'You have been removed from the trip \"ZS 2027\" by the organizer.','2026-03-03 06:32:12'),(186,90,1,'You have been invited to join the trip \"ZS 2027 as a \"Member\".','2026-03-03 06:32:44'),(187,90,2,'You have been removed from the trip \"ZS 2027\" by the organizer.','2026-03-03 07:00:58'),(188,90,1,'You have been invited to join the trip \"ZS 2027 as a \"Member\".','2026-03-03 07:01:16'),(189,90,3,'Your role has been updated FINANCIAL_MANAGER in the trip \"ZS 2027\" by the organizer.','2026-03-03 07:02:24'),(190,90,2,'You have been removed from the trip \"ZS 2027\" by the organizer.','2026-03-03 09:01:25'),(191,90,1,'You have been invited to join the trip \"ZS 2027 as a \"Member\".','2026-03-03 09:01:42'),(192,90,2,'You have been removed from the trip \"ZS 2027\" by the organizer.','2026-03-03 09:05:14'),(193,90,1,'You have been invited to join the trip \"ZS 2027 as a \"Member\".','2026-03-03 09:05:25'),(194,90,1,'You have been invited to join the trip \"ZS 2027 as a \"Member\".','2026-03-03 09:15:53'),(195,90,2,'You have been removed from the trip \"ZS 2027\" by the organizer.','2026-03-03 09:16:18'),(196,91,1,'You have been invited to join the trip \"Trip Scotland as a \"Member\".','2026-03-03 09:57:05'),(197,91,3,'Your role has been updated FINANCIAL_MANAGER in the trip \"Trip Scotland\" by the organizer.','2026-03-03 09:59:29');
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `photos`
--

DROP TABLE IF EXISTS `photos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `photos` (
  `photo_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `user_id` int DEFAULT NULL,
  `photo_url` varchar(255) DEFAULT NULL,
  `photo_date` date DEFAULT NULL,
  PRIMARY KEY (`photo_id`),
  KEY `trip_id` (`trip_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `photos_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `photos_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `photos`
--

LOCK TABLES `photos` WRITE;
/*!40000 ALTER TABLE `photos` DISABLE KEYS */;
/*!40000 ALTER TABLE `photos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `role_id` int NOT NULL AUTO_INCREMENT,
  `role_name` varchar(50) NOT NULL,
  PRIMARY KEY (`role_id`),
  UNIQUE KEY `role_name` (`role_name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (3,'FINANCIAL_MANAGER'),(2,'MEMBER'),(1,'ORGANIZER'),(4,'SUPER_ORGANIZER');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `room_assignments`
--

DROP TABLE IF EXISTS `room_assignments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `room_assignments` (
  `assignment_id` int NOT NULL AUTO_INCREMENT,
  `room_id` int NOT NULL,
  `trip_id` int NOT NULL,
  `user_id` int NOT NULL,
  `profile` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`assignment_id`),
  UNIQUE KEY `trip_id` (`trip_id`,`user_id`),
  KEY `room_id` (`room_id`),
  CONSTRAINT `room_assignments_ibfk_1` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`room_id`) ON DELETE CASCADE,
  CONSTRAINT `room_assignments_ibfk_2` FOREIGN KEY (`trip_id`, `user_id`) REFERENCES `trip_members` (`trip_id`, `user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=356 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `room_assignments`
--

LOCK TABLES `room_assignments` WRITE;
/*!40000 ALTER TABLE `room_assignments` DISABLE KEYS */;
INSERT INTO `room_assignments` VALUES (191,37,74,35,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(252,38,74,27,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(274,39,74,31,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(276,40,74,10,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(279,53,89,13,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(288,53,89,11,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(294,53,89,9,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(303,55,91,9,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(305,37,74,25,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(323,38,74,20,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(326,35,74,36,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(329,35,74,37,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(333,41,74,14,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png'),(340,41,74,13,'https://nanthar-omstudio-dev-assets.zohostratus.in/user.png');
/*!40000 ALTER TABLE `room_assignments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rooms`
--

DROP TABLE IF EXISTS `rooms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rooms` (
  `room_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `hotel_name` varchar(150) DEFAULT NULL,
  `room_number` varchar(50) DEFAULT NULL,
  `room_type` enum('AC','NON_AC') NOT NULL,
  `max_capacity` int NOT NULL,
  PRIMARY KEY (`room_id`),
  KEY `trip_id` (`trip_id`),
  CONSTRAINT `rooms_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=56 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rooms`
--

LOCK TABLES `rooms` WRITE;
/*!40000 ALTER TABLE `rooms` DISABLE KEYS */;
INSERT INTO `rooms` VALUES (35,74,'Crowne Plaza','1001','AC',3),(37,74,'Sea View Residency','101','AC',2),(38,74,'Palm Grove Inn','204','NON_AC',3),(39,74,'Blue Lagoon Stay','305','AC',4),(40,74,'Sunset Paradise Hotel','112','NON_AC',3),(41,74,'Blue Lagoon Stay','306','AC',2),(53,89,'Blue Lagoon Stay','100','AC',3),(54,91,'Blue Lagoon Stay ','1001','AC',3),(55,91,'Blue Lagoon Stay ','1002','AC',2);
/*!40000 ALTER TABLE `rooms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `safety`
--

DROP TABLE IF EXISTS `safety`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `safety` (
  `safety_id` int NOT NULL AUTO_INCREMENT,
  `contact_name` varchar(255) NOT NULL,
  `emergency_mobile_num` varchar(100) DEFAULT NULL,
  `trip_id` int NOT NULL,
  PRIMARY KEY (`safety_id`),
  KEY `trip_id` (`trip_id`),
  CONSTRAINT `safety_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=72 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `safety`
--

LOCK TABLES `safety` WRITE;
/*!40000 ALTER TABLE `safety` DISABLE KEYS */;
INSERT INTO `safety` VALUES (49,'Hari','9837292782',74),(50,'Priya Sharma','9123456789',74),(51,'Arun Prakash','9988777665',74),(52,'Ambulance','108',74),(53,'Fire Service','101',74),(54,'National Emergency Helpline','112',74),(55,'Women Helpline','181',74),(56,'Child Helpline','1098',74),(57,'Police','100',88),(58,'Police','100',88),(59,'National Emergency Helpline','112',84),(60,'National Emergency Helpline','112',85),(61,'National Emergency Helpline','112',86),(62,'National Emergency Helpline','112',87),(63,'National Emergency Helpline','112',88),(64,'National Emergency Helpline','112',89),(65,'National Emergency Helpline','112',81),(66,'National Emergency Helpline','112',83),(68,'National Emergency Helpline','112',76),(69,'National Emergency Helpline','112',78),(70,'National Emergency Helpline','112',77),(71,'National Emergency Helpline','112',82);
/*!40000 ALTER TABLE `safety` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `seats`
--

DROP TABLE IF EXISTS `seats`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `seats` (
  `seat_id` int NOT NULL AUTO_INCREMENT,
  `vehicle_id` int NOT NULL,
  `seat_number` varchar(20) NOT NULL,
  `user_id` int DEFAULT NULL,
  PRIMARY KEY (`seat_id`),
  UNIQUE KEY `vehicle_id` (`vehicle_id`,`seat_number`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `seats_ibfk_1` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`vehicle_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `seats_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=632 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `seats`
--

LOCK TABLES `seats` WRITE;
/*!40000 ALTER TABLE `seats` DISABLE KEYS */;
INSERT INTO `seats` VALUES (349,32,'S1',9),(350,32,'S2',35),(351,32,'S3',33),(352,32,'S4',NULL),(353,32,'S5',26),(354,32,'S6',NULL),(355,32,'S7',37),(356,32,'S8',30),(357,32,'S9',25),(358,32,'S10',11),(491,35,'S1',NULL),(492,35,'S2',NULL),(493,35,'S3',NULL),(494,35,'S4',NULL),(495,35,'S5',NULL),(496,35,'S6',NULL),(497,35,'S7',NULL),(498,35,'S8',NULL),(499,35,'S9',NULL),(500,35,'S10',NULL),(501,35,'S11',NULL),(502,35,'S12',NULL),(503,36,'S1',NULL),(504,36,'S2',NULL),(505,36,'S3',NULL),(506,36,'S4',NULL),(507,36,'S5',NULL),(508,36,'S6',NULL),(509,36,'S7',NULL),(510,36,'S8',NULL),(511,36,'S9',NULL),(512,36,'S10',NULL),(513,36,'S11',NULL),(514,36,'S12',NULL),(515,36,'S13',NULL),(516,36,'S14',NULL),(517,36,'S15',NULL),(518,36,'S16',NULL),(519,37,'S1',11),(520,37,'S2',NULL),(521,37,'S3',NULL),(522,37,'S4',NULL),(523,37,'S5',NULL),(524,37,'S6',NULL),(525,37,'S7',NULL),(526,37,'S8',NULL),(527,37,'S9',NULL),(528,37,'S10',13),(529,38,'S1',NULL),(530,38,'S2',NULL),(531,38,'S3',NULL),(532,38,'S4',NULL),(533,38,'S5',NULL),(534,38,'S6',NULL),(535,38,'S7',NULL),(536,38,'S8',NULL),(537,38,'S9',NULL),(538,38,'S10',NULL),(539,38,'S11',NULL),(540,38,'S12',NULL),(541,38,'S13',NULL),(542,38,'S14',NULL),(543,38,'S15',NULL),(544,38,'S16',NULL),(545,39,'S1',NULL),(546,39,'S2',NULL),(547,39,'S3',NULL),(548,39,'S4',NULL),(549,39,'S5',NULL),(550,39,'S6',NULL),(551,40,'S1',NULL),(552,40,'S2',9),(553,40,'S3',NULL),(554,40,'S4',NULL),(555,40,'S5',NULL),(556,40,'S6',NULL),(557,40,'S7',NULL),(558,40,'S8',NULL),(559,40,'S9',NULL),(560,40,'S10',11),(561,41,'S1',NULL),(562,41,'S2',NULL),(563,41,'S3',NULL),(564,41,'S4',NULL),(565,41,'S5',NULL),(566,41,'S6',NULL),(567,41,'S7',NULL),(568,41,'S8',NULL),(569,41,'S9',NULL),(570,41,'S10',NULL),(571,41,'S11',NULL),(572,41,'S12',NULL),(573,41,'S13',NULL),(574,41,'S14',NULL),(575,41,'S15',NULL),(576,41,'S16',NULL),(577,41,'S17',NULL),(578,41,'S18',NULL),(579,41,'S19',NULL),(580,41,'S20',NULL),(581,41,'S21',NULL),(582,41,'S22',NULL),(583,41,'S23',NULL),(584,41,'S24',NULL),(585,41,'S25',NULL),(586,41,'S26',NULL),(587,41,'S27',NULL),(588,41,'S28',NULL),(589,41,'S29',NULL),(590,41,'S30',NULL),(591,41,'S31',NULL),(592,41,'S32',NULL),(593,41,'S33',NULL),(594,41,'S34',NULL),(595,41,'S35',NULL),(596,41,'S36',NULL),(597,41,'S37',NULL),(598,41,'S38',NULL),(599,41,'S39',NULL),(600,41,'S40',NULL),(601,42,'S1',NULL),(602,42,'S2',NULL),(603,42,'S3',NULL),(604,42,'S4',NULL),(605,42,'S5',NULL),(606,42,'S6',NULL),(607,42,'S7',NULL),(608,42,'S8',NULL),(609,42,'S9',NULL),(610,42,'S10',NULL),(611,42,'S11',NULL),(612,42,'S12',NULL),(613,42,'S13',NULL),(614,42,'S14',NULL),(615,42,'S15',NULL),(616,43,'S1',NULL),(617,43,'S2',NULL),(618,43,'S3',NULL),(619,43,'S4',NULL),(620,43,'S5',NULL),(621,43,'S6',NULL),(622,44,'S1',NULL),(623,44,'S2',NULL),(624,44,'S3',NULL),(625,44,'S4',NULL),(626,44,'S5',NULL),(627,44,'S6',NULL),(628,44,'S7',NULL),(629,44,'S8',NULL),(630,44,'S9',NULL),(631,44,'S10',NULL);
/*!40000 ALTER TABLE `seats` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trip_invitations`
--

DROP TABLE IF EXISTS `trip_invitations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `trip_invitations` (
  `invitation_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `user_id` int NOT NULL,
  `role_id` int NOT NULL,
  `status` enum('PENDING','ACCEPTED','DECLINED','CREATOR') DEFAULT 'PENDING',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`invitation_id`),
  UNIQUE KEY `trip_id` (`trip_id`,`user_id`),
  KEY `user_id` (`user_id`),
  KEY `role_id` (`role_id`),
  CONSTRAINT `trip_invitations_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE,
  CONSTRAINT `trip_invitations_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `trip_invitations_ibfk_3` FOREIGN KEY (`role_id`) REFERENCES `roles` (`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=187 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trip_invitations`
--

LOCK TABLES `trip_invitations` WRITE;
/*!40000 ALTER TABLE `trip_invitations` DISABLE KEYS */;
INSERT INTO `trip_invitations` VALUES (99,74,11,4,'CREATOR','2026-03-02 06:54:45'),(100,74,9,1,'ACCEPTED','2026-03-02 06:55:24'),(102,74,14,2,'ACCEPTED','2026-03-02 06:56:24'),(103,74,17,2,'PENDING','2026-03-02 06:56:58'),(104,74,13,2,'ACCEPTED','2026-03-02 06:58:58'),(105,74,15,2,'PENDING','2026-03-02 06:59:01'),(106,74,12,2,'PENDING','2026-03-02 06:59:24'),(108,74,20,2,'ACCEPTED','2026-03-02 07:04:27'),(109,74,19,2,'PENDING','2026-03-02 07:06:38'),(112,74,24,2,'ACCEPTED','2026-03-02 09:04:39'),(113,74,25,2,'ACCEPTED','2026-03-02 09:14:57'),(114,76,26,4,'CREATOR','2026-03-02 09:16:45'),(115,74,26,2,'ACCEPTED','2026-03-02 09:16:49'),(116,74,29,2,'PENDING','2026-03-02 09:17:09'),(117,74,28,2,'PENDING','2026-03-02 09:17:25'),(118,74,27,2,'ACCEPTED','2026-03-02 09:17:54'),(119,74,30,2,'ACCEPTED','2026-03-02 09:19:04'),(120,77,32,4,'CREATOR','2026-03-02 09:26:53'),(121,78,31,4,'CREATOR','2026-03-02 09:28:20'),(122,74,33,2,'ACCEPTED','2026-03-02 09:31:25'),(123,74,32,2,'PENDING','2026-03-02 09:32:13'),(124,74,31,2,'ACCEPTED','2026-03-02 09:32:47'),(128,74,34,2,'PENDING','2026-03-02 11:02:56'),(132,74,10,3,'ACCEPTED','2026-03-02 11:42:27'),(133,74,35,2,'ACCEPTED','2026-03-02 11:46:10'),(134,81,10,4,'CREATOR','2026-03-02 12:13:38'),(135,74,36,2,'ACCEPTED','2026-03-02 12:42:12'),(136,74,37,3,'ACCEPTED','2026-03-02 12:53:05'),(139,82,38,4,'CREATOR','2026-03-02 13:31:18'),(140,83,10,4,'CREATOR','2026-03-03 03:17:33'),(141,84,9,4,'CREATOR','2026-03-03 03:20:52'),(142,85,9,4,'CREATOR','2026-03-03 03:25:55'),(143,86,9,4,'CREATOR','2026-03-03 03:27:11'),(144,84,11,1,'ACCEPTED','2026-03-03 03:27:55'),(145,84,10,1,'ACCEPTED','2026-03-03 03:28:14'),(146,85,11,1,'ACCEPTED','2026-03-03 03:28:42'),(147,85,10,1,'ACCEPTED','2026-03-03 03:28:57'),(148,86,11,1,'ACCEPTED','2026-03-03 03:29:27'),(149,86,10,1,'ACCEPTED','2026-03-03 03:29:45'),(150,87,9,4,'CREATOR','2026-03-03 03:32:02'),(151,88,9,4,'CREATOR','2026-03-03 03:33:17'),(152,89,9,4,'CREATOR','2026-03-03 03:34:24'),(153,89,11,1,'ACCEPTED','2026-03-03 03:35:51'),(154,89,10,1,'ACCEPTED','2026-03-03 03:36:17'),(155,88,11,1,'ACCEPTED','2026-03-03 03:36:47'),(156,88,10,1,'ACCEPTED','2026-03-03 03:37:06'),(157,89,13,1,'ACCEPTED','2026-03-03 03:41:32'),(158,88,13,1,'ACCEPTED','2026-03-03 03:41:54'),(159,86,13,1,'ACCEPTED','2026-03-03 03:42:19'),(160,85,13,1,'ACCEPTED','2026-03-03 03:42:39'),(161,86,20,2,'ACCEPTED','2026-03-03 03:50:23'),(162,89,20,2,'ACCEPTED','2026-03-03 04:04:55'),(163,85,20,2,'ACCEPTED','2026-03-03 04:05:22'),(164,84,20,2,'ACCEPTED','2026-03-03 04:05:48'),(165,89,36,3,'ACCEPTED','2026-03-03 04:05:56'),(166,88,36,3,'ACCEPTED','2026-03-03 04:06:08'),(167,85,36,3,'ACCEPTED','2026-03-03 04:06:26'),(168,84,36,3,'ACCEPTED','2026-03-03 04:06:35'),(170,89,40,3,'ACCEPTED','2026-03-03 04:08:13'),(171,88,40,3,'ACCEPTED','2026-03-03 04:09:25'),(172,86,40,3,'ACCEPTED','2026-03-03 04:09:35'),(173,85,40,3,'ACCEPTED','2026-03-03 04:09:54'),(174,84,40,3,'ACCEPTED','2026-03-03 04:10:10'),(177,90,11,4,'CREATOR','2026-03-03 04:58:04'),(183,90,10,2,'PENDING','2026-03-03 09:15:53'),(184,91,11,4,'CREATOR','2026-03-03 09:56:36'),(185,91,9,3,'ACCEPTED','2026-03-03 09:57:05'),(186,92,11,4,'CREATOR','2026-03-03 10:23:35');
/*!40000 ALTER TABLE `trip_invitations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trip_members`
--

DROP TABLE IF EXISTS `trip_members`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `trip_members` (
  `trip_member_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `user_id` int NOT NULL,
  PRIMARY KEY (`trip_member_id`),
  UNIQUE KEY `trip_id` (`trip_id`,`user_id`),
  UNIQUE KEY `trip_id_2` (`trip_id`,`user_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `trip_members_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `trip_members_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=187 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trip_members`
--

LOCK TABLES `trip_members` WRITE;
/*!40000 ALTER TABLE `trip_members` DISABLE KEYS */;
INSERT INTO `trip_members` VALUES (113,74,9),(132,74,10),(112,74,11),(158,74,13),(121,74,14),(114,74,20),(116,74,24),(117,74,25),(119,74,26),(138,74,27),(120,74,30),(128,74,31),(124,74,33),(133,74,35),(160,74,36),(135,74,37),(118,76,26),(122,77,32),(123,78,31),(134,81,10),(137,82,38),(139,83,10),(140,84,9),(145,84,10),(153,84,11),(167,84,20),(162,84,36),(172,84,40),(141,85,9),(144,85,10),(152,85,11),(154,85,13),(169,85,20),(163,85,36),(173,85,40),(142,86,9),(143,86,10),(151,86,11),(155,86,13),(159,86,20),(174,86,40),(146,87,9),(147,88,9),(179,88,10),(149,88,11),(156,88,13),(164,88,36),(170,88,40),(148,89,9),(178,89,10),(150,89,11),(157,89,13),(168,89,20),(165,89,36),(166,89,40),(176,90,11),(185,91,9),(184,91,11),(186,92,11);
/*!40000 ALTER TABLE `trip_members` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trip_poll_options`
--

DROP TABLE IF EXISTS `trip_poll_options`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `trip_poll_options` (
  `option_id` int NOT NULL AUTO_INCREMENT,
  `poll_id` int NOT NULL,
  `option_text` varchar(255) NOT NULL,
  PRIMARY KEY (`option_id`),
  KEY `poll_id` (`poll_id`),
  CONSTRAINT `trip_poll_options_ibfk_1` FOREIGN KEY (`poll_id`) REFERENCES `trip_polls` (`poll_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=66 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trip_poll_options`
--

LOCK TABLES `trip_poll_options` WRITE;
/*!40000 ALTER TABLE `trip_poll_options` DISABLE KEYS */;
INSERT INTO `trip_poll_options` VALUES (52,27,'Coffee'),(53,27,'Tea'),(58,30,'yes'),(59,30,'no'),(60,31,'Good'),(61,31,'Bad'),(62,32,'Take Photos'),(63,32,'Explore'),(64,33,'Waterfall'),(65,33,'Wall');
/*!40000 ALTER TABLE `trip_poll_options` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trip_poll_votes`
--

DROP TABLE IF EXISTS `trip_poll_votes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `trip_poll_votes` (
  `vote_id` int NOT NULL AUTO_INCREMENT,
  `poll_id` int NOT NULL,
  `option_id` int NOT NULL,
  `user_id` int NOT NULL,
  `voted_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`vote_id`),
  UNIQUE KEY `unique_vote` (`poll_id`,`user_id`),
  KEY `option_id` (`option_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `trip_poll_votes_ibfk_1` FOREIGN KEY (`poll_id`) REFERENCES `trip_polls` (`poll_id`) ON DELETE CASCADE,
  CONSTRAINT `trip_poll_votes_ibfk_2` FOREIGN KEY (`option_id`) REFERENCES `trip_poll_options` (`option_id`) ON DELETE CASCADE,
  CONSTRAINT `trip_poll_votes_ibfk_3` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=240 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trip_poll_votes`
--

LOCK TABLES `trip_poll_votes` WRITE;
/*!40000 ALTER TABLE `trip_poll_votes` DISABLE KEYS */;
INSERT INTO `trip_poll_votes` VALUES (185,27,52,33,'2026-03-02 09:36:36'),(209,27,52,37,'2026-03-02 13:05:00'),(218,27,53,10,'2026-03-03 00:08:28'),(225,31,60,11,'2026-03-03 04:54:23'),(230,27,53,11,'2026-03-03 08:33:23'),(233,33,64,11,'2026-03-04 17:35:53'),(234,27,53,9,'2026-03-05 12:00:57'),(236,33,65,9,'2026-03-05 12:01:14'),(238,27,52,35,'2026-03-05 15:34:50'),(239,33,64,35,'2026-03-05 15:34:52');
/*!40000 ALTER TABLE `trip_poll_votes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trip_polls`
--

DROP TABLE IF EXISTS `trip_polls`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `trip_polls` (
  `poll_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `question` varchar(255) NOT NULL,
  `description` text,
  `poll_type` enum('FOOD','ROOM','VEHICLE','ACTIVITY','GENERAL') DEFAULT 'GENERAL',
  `created_by` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `poll_image` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`poll_id`),
  KEY `trip_id` (`trip_id`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `trip_polls_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE,
  CONSTRAINT `trip_polls_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trip_polls`
--

LOCK TABLES `trip_polls` WRITE;
/*!40000 ALTER TABLE `trip_polls` DISABLE KEYS */;
INSERT INTO `trip_polls` VALUES (27,74,'Do you prefer tea or coffee?','Pick your daily favorite drink.','FOOD',11,'2026-03-02 09:26:36','https://menakar-omstudio-dev-assets.zohostratus.in/food.jpg'),(30,88,'Are you ready for lunch?','Enjoy your plate','FOOD',9,'2026-03-03 03:46:34','https://menakar-omstudio-dev-assets.zohostratus.in/food.jpg'),(31,89,'How’s your trip mood right now','Feel freee to poll your answer','GENERAL',13,'2026-03-03 03:51:49','https://menakar-omstudio-dev-assets.zohostratus.in/other.jpg'),(32,86,'What should we do first at the next stop?','Feel free to poll your answer','ACTIVITY',13,'2026-03-03 03:53:48','https://menakar-omstudio-dev-assets.zohostratus.in/others.jpg'),(33,74,'What to do in the morning','Feel free to poll','ACTIVITY',11,'2026-03-03 06:25:33','https://menakar-omstudio-dev-assets.zohostratus.in/others.jpg');
/*!40000 ALTER TABLE `trip_polls` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trips`
--

DROP TABLE IF EXISTS `trips`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `trips` (
  `trip_id` int NOT NULL AUTO_INCREMENT,
  `trip_name` varchar(100) NOT NULL,
  `city_name` varchar(100) DEFAULT NULL,
  `image_src` text,
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `created_by` int DEFAULT NULL,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`trip_id`),
  KEY `trips_ibfk_1` (`created_by`),
  CONSTRAINT `trips_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=93 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trips`
--

LOCK TABLES `trips` WRITE;
/*!40000 ALTER TABLE `trips` DISABLE KEYS */;
INSERT INTO `trips` VALUES (74,'Goa Beach Escape','Goa ','https://res.cloudinary.com/durykcmfs/image/upload/v1772434484/ctjg09qlfygthyjwm3db.jpg','2026-03-02','2026-04-02',11,'2026-03-02 06:54:45'),(76,'Test','Switzerland','https://res.cloudinary.com/durykcmfs/image/upload/v1772425648/ez5gffywmwenvufn4w4u.jpg','2026-03-12','2026-04-12',26,'2026-03-02 09:16:45'),(77,'solo trip','just for fun','https://res.cloudinary.com/durykcmfs/image/upload/v1772425648/ez5gffywmwenvufn4w4u.jpg','2026-03-03','2026-03-04',32,'2026-03-02 09:26:53'),(78,'ragul-testing','ragul-home','https://res.cloudinary.com/durykcmfs/image/upload/v1772425648/ez5gffywmwenvufn4w4u.jpg','2026-03-02','2026-03-04',31,'2026-03-02 09:28:20'),(81,'School Trip','Kodaikaanal','https://res.cloudinary.com/durykcmfs/image/upload/v1772425648/ez5gffywmwenvufn4w4u.jpg','2026-03-15','2026-03-17',10,'2026-03-02 12:13:38'),(82,'Wondarla 1 Da trip','Wondarla, kerala','https://res.cloudinary.com/durykcmfs/image/upload/v1772425648/ez5gffywmwenvufn4w4u.jpg','2026-03-10','2026-03-11',38,'2026-03-02 13:31:18'),(83,'Misty Mountain Magic','Manali','https://res.cloudinary.com/durykcmfs/image/upload/v1772507853/aipu9enzxujk4igztx2a.jpg','2026-03-10','2026-03-17',10,'2026-03-03 03:17:33'),(84,'Tea Trails Adventure','Munnar','https://res.cloudinary.com/durykcmfs/image/upload/v1772508051/fcpeejqaovf8ihs8leym.jpg','2026-09-20','2026-09-26',9,'2026-03-03 03:20:52'),(85,'Island Dream Quest ','Andaman and Nicobar Island','https://res.cloudinary.com/durykcmfs/image/upload/v1772508355/pgxi1a5osnpjs3isq2pe.jpg','2027-01-14','2027-01-20',9,'2026-03-03 03:25:55'),(86,'Royal Desert Adventure','Jaisalmer','https://res.cloudinary.com/durykcmfs/image/upload/v1772508431/xx3j1tn2ynojp74i7inn.jpg','2027-02-24','2027-02-28',9,'2026-03-03 03:27:11'),(87,'Lake Serenity Escape ','Udaipur','https://res.cloudinary.com/durykcmfs/image/upload/v1772508721/ergarnof5syviyrafa4p.webp','2026-05-06','2026-05-12',9,'2026-03-03 03:32:02'),(88,'Backwater Bliss Journey','Alleppey','https://res.cloudinary.com/durykcmfs/image/upload/v1772508797/gghce1n6lgvjh0dxu03u.webp','2026-08-11','2026-08-15',9,'2026-03-03 03:33:17'),(89,'Island Adventure Dream','Lakshadweep','https://res.cloudinary.com/durykcmfs/image/upload/v1772508863/artyuxcgikxfctxgv6s9.jpg','2026-12-15','2026-12-20',9,'2026-03-03 03:34:24'),(90,'ZS 2027','Kodaikanal','https://res.cloudinary.com/durykcmfs/image/upload/v1772425648/ez5gffywmwenvufn4w4u.jpg','2090-11-11','2090-11-12',11,'2026-03-03 04:58:04'),(91,'Trip Scotland','Scotland','https://res.cloudinary.com/durykcmfs/image/upload/v1772531796/tlojxf7vv2rmj3uri9la.jpg','2090-11-11','2090-11-13',11,'2026-03-03 09:56:36'),(92,'ZS 2026','Tenkasi','https://res.cloudinary.com/durykcmfs/image/upload/v1772425648/ez5gffywmwenvufn4w4u.jpg','2027-11-13','2027-11-15',11,'2026-03-03 10:23:35');
/*!40000 ALTER TABLE `trips` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_roles`
--

DROP TABLE IF EXISTS `user_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_roles` (
  `user_role_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `role_id` int NOT NULL,
  `trip_id` int NOT NULL,
  PRIMARY KEY (`user_role_id`),
  UNIQUE KEY `user_id` (`user_id`,`role_id`,`trip_id`),
  KEY `role_id` (`role_id`),
  KEY `trip_id` (`trip_id`),
  CONSTRAINT `user_roles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `user_roles_ibfk_2` FOREIGN KEY (`role_id`) REFERENCES `roles` (`role_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `user_roles_ibfk_3` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=186 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_roles`
--

LOCK TABLES `user_roles` WRITE;
/*!40000 ALTER TABLE `user_roles` DISABLE KEYS */;
INSERT INTO `user_roles` VALUES (112,9,1,74),(184,9,3,91),(139,9,4,84),(140,9,4,85),(141,9,4,86),(145,9,4,87),(146,9,4,88),(147,9,4,89),(144,10,1,84),(143,10,1,85),(142,10,1,86),(178,10,1,88),(177,10,1,89),(131,10,3,74),(133,10,4,81),(138,10,4,83),(152,11,1,84),(151,11,1,85),(150,11,1,86),(148,11,1,88),(149,11,1,89),(111,11,4,74),(175,11,4,90),(183,11,4,91),(185,11,4,92),(153,13,1,85),(154,13,1,86),(155,13,1,88),(156,13,1,89),(157,13,2,74),(120,14,2,74),(113,20,2,74),(166,20,2,84),(168,20,2,85),(158,20,2,86),(167,20,2,89),(115,24,2,74),(116,25,2,74),(118,26,2,74),(117,26,4,76),(137,27,2,74),(119,30,2,74),(127,31,2,74),(122,31,4,78),(121,32,4,77),(123,33,2,74),(132,35,2,74),(159,36,2,74),(161,36,3,84),(162,36,3,85),(163,36,3,88),(164,36,3,89),(134,37,3,74),(136,38,4,82),(171,40,3,84),(172,40,3,85),(173,40,3,86),(169,40,3,88),(165,40,3,89);
/*!40000 ALTER TABLE `user_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(200) NOT NULL,
  `email` varchar(200) NOT NULL,
  `profile_img` varchar(500) DEFAULT NULL,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (9,'Menaka R','menaka.r@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772346550/l2wfjmepgdu6fnvoty74.jpg','2026-03-01 06:29:11'),(10,'Nanthakumar R','nantha.r@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772346740/toamkmrlrmtxzqkrxw91.jpg','2026-03-01 06:32:20'),(11,'Harihara Suthan','hariharasuthan.d@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772347090/zdzjg90rqjo3iznlelvy.jpg','2026-03-01 06:38:10'),(12,'Hari Vignesh R','harivignesh.r@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772351951/pyw03qvwo9ibkeksiedk.jpg','2026-03-01 07:59:11'),(13,'Ishwarya R','ishwarya.r@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772353090/lvgfavvyxitrsoaauowr.jpg','2026-03-01 08:18:11'),(14,'Lubina X','lubina.xavier@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772355405/omxa8daradv1uvd5xnsr.jpg','2026-03-01 08:56:45'),(15,'Matheswaran M','matheswaran.m@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772365260/opwex9hmfojkj780uzbn.jpg','2026-03-01 11:41:00'),(16,'Pirthika C','pirthika.c@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772365504/mwxlkg4b5wbxufpx3da6.jpg','2026-03-01 11:45:04'),(17,'Sivasurya Murugaraj','sivasurya.mg@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772423014/kxn2hh0slk9i1u6t9zoh.jpg','2026-03-02 03:43:35'),(19,'Muppudathi R','muppudathi.r@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772435022/n3r7fnza7j8hntrt7nvo.jpg','2026-03-02 07:03:42'),(20,'Ragul M','ragul.murugan@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772435051/zpbeqtateqxjizhg8tod.jpg','2026-03-02 07:04:11'),(21,'pulse24x7','pulse24x7@zohomail.in','','2026-03-02 07:07:41'),(22,'poorana.k+feb10','poorana.k+feb10@zohotest.com','','2026-03-02 07:19:49'),(23,'Poorana Selvan','poorana.k@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772441908/mgooh08bhfpypeqlfxn8.jpg','2026-03-02 08:58:28'),(24,'Vijaya Priya G','vijayapriya.gs@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772442273/pmrkwiqzspfusjtr9i1f.jpg','2026-03-02 09:04:33'),(25,'Sri Ram','sriram.sailappan@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772442839/xywgdlc4tjdtrz44q48n.jpg','2026-03-02 09:14:00'),(26,'Krishnakumarprabha M.s.','krishna.ms@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772442957/jfp7o9hlewf5td27nckq.jpg','2026-03-02 09:15:58'),(27,'Venkatesh Rajagopal','venkat.r@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772442958/mulh1fqzs9pzfuuriewg.jpg','2026-03-02 09:15:59'),(28,'Darshan Muthaiah','darshan.pm@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772442986/jhb183uhpzholvig2u3o.jpg','2026-03-02 09:16:27'),(29,'Abi Prasath R','abiprasath.r@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772442994/n6fkefhms3ffv6vikbyk.png','2026-03-02 09:16:34'),(30,'Gowtham S K','gowtham.sk@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772443120/cqqdvoahl2gaxaemwgk3.jpg','2026-03-02 09:18:40'),(31,'Vijay R','vijay.rajapriyan@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772443319/fph850ympdgnfhtsi2mi.jpg','2026-03-02 09:22:00'),(32,'Ajithkumar C','ajithkumar.chermathurai@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772443535/vu9bn7qeoepphsrvbqtr.jpg','2026-03-02 09:25:35'),(33,'Mahakamalesh K','mahakamalesh.k@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772443539/ghpyghodzdrf3pwkox3d.jpg','2026-03-02 09:25:40'),(34,'Sanjeevi V','sanjeevi.v@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772446690/ctlzrq2qhpq5zpvtsheh.jpg','2026-03-02 10:18:13'),(35,'Narasinga Moorthi Esakki Iyappan','narasingamoorthi.e@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772451954/hyqgz6dk9yv4xvpjiklg.jpg','2026-03-02 11:45:54'),(36,'Kowsik M','kowsik.m@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772455096/vrscf0dpbxe64dxlw109.jpg','2026-03-02 12:38:16'),(37,'Ragavan R','ragavan.r@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772455925/fx4jogavlhwzfhy7gzwf.png','2026-03-02 12:52:05'),(38,'Kesavan','kesavan.t@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772458224/rpdchgjvltotqyluba74.jpg','2026-03-02 13:30:26'),(39,'Priya Dharshini','priya.as@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772458524/evb6myx8qrcfdri2cb6u.jpg','2026-03-02 13:35:25'),(40,'Aathesh Kumar','aathesh.r@zohocorp.com','https://res.cloudinary.com/durykcmfs/image/upload/v1772510844/q8jxocc3vpmrgp0lgv4j.jpg','2026-03-03 04:07:25');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicles`
--

DROP TABLE IF EXISTS `vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicles` (
  `vehicle_id` int NOT NULL AUTO_INCREMENT,
  `trip_id` int NOT NULL,
  `vehicle_name` varchar(255) NOT NULL,
  `ac_non_ac` enum('AC','NON_AC') DEFAULT NULL,
  `seating_capacity` int DEFAULT NULL,
  `driver_mobile` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`vehicle_id`),
  KEY `trip_id` (`trip_id`),
  CONSTRAINT `vehicles_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=45 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicles`
--

LOCK TABLES `vehicles` WRITE;
/*!40000 ALTER TABLE `vehicles` DISABLE KEYS */;
INSERT INTO `vehicles` VALUES (32,74,'Bus','AC',10,'1234567890'),(35,74,'Pothigai','AC',12,'1234567890'),(36,88,'Wild Route','AC',16,'1234567890'),(37,89,'Murai','NON_AC',10,'1234567890'),(38,88,'Sunny Safari','AC',16,'7898789089'),(39,74,'Bus 3','AC',6,'9360186021'),(40,90,'Bus','AC',10,'1234567890'),(41,74,'Bus 5','AC',40,'93088772984'),(42,89,'Bus','AC',15,'7867890878'),(43,92,'Bus','AC',6,'1234567890'),(44,92,'Bus 1','AC',10,'1234567890');
/*!40000 ALTER TABLE `vehicles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'trip_management_system'
--

--
-- Dumping routines for database 'trip_management_system'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-03-08 11:19:26
