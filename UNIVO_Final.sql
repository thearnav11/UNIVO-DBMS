-- MySQL dump 10.13  Distrib 9.7.1, for macos26.4 (arm64)
--
-- Host: localhost    Database: UNIVO_Phase3
-- ------------------------------------------------------
-- Server version	9.7.1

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
-- Current Database: `UNIVO_Phase3`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `UNIVO_Phase3` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `UNIVO_Phase3`;

--
-- Table structure for table `Assignment`
--

DROP TABLE IF EXISTS `Assignment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Assignment` (
  `AssignmentID` int unsigned NOT NULL AUTO_INCREMENT,
  `SubjectCode` varchar(10) NOT NULL,
  `FacultyID` int unsigned NOT NULL,
  `Title` varchar(150) NOT NULL,
  `Description` text,
  `DueDate` date NOT NULL,
  `TotalMarks` decimal(5,2) NOT NULL,
  `Priority` enum('High','Medium','Low') NOT NULL,
  PRIMARY KEY (`AssignmentID`),
  KEY `fk_assignment_subject` (`SubjectCode`),
  KEY `fk_assignment_faculty` (`FacultyID`),
  CONSTRAINT `fk_assignment_faculty` FOREIGN KEY (`FacultyID`) REFERENCES `Faculty` (`FacultyID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_assignment_subject` FOREIGN KEY (`SubjectCode`) REFERENCES `Subject` (`SubjectCode`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_assignment_marks` CHECK ((`TotalMarks` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Assignment`
--

LOCK TABLES `Assignment` WRITE;
/*!40000 ALTER TABLE `Assignment` DISABLE KEYS */;
INSERT INTO `Assignment` VALUES (1,'CS201',1,'ER Diagram Design','Draw an ER diagram for a library system.','2025-11-20',20.00,'High'),(2,'CS201',1,'Normalization Exercise','Normalize the given relation up to BCNF.','2025-12-05',25.00,'Medium'),(3,'CS202',2,'Linked List Program','Implement a singly linked list.','2025-11-28',15.00,'Low');
/*!40000 ALTER TABLE `Assignment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `AssignmentSubmission`
--

DROP TABLE IF EXISTS `AssignmentSubmission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AssignmentSubmission` (
  `SubmissionID` int unsigned NOT NULL AUTO_INCREMENT,
  `AssignmentID` int unsigned NOT NULL,
  `StudentID` int unsigned NOT NULL,
  `Status` enum('Pending','Submitted','Graded') NOT NULL DEFAULT 'Pending',
  `SubmittedDate` date DEFAULT NULL,
  `SubmissionNotes` text,
  `AttachmentName` varchar(255) DEFAULT NULL,
  `Marks` decimal(5,2) DEFAULT NULL,
  `Grade` varchar(2) DEFAULT NULL,
  `Feedback` text,
  PRIMARY KEY (`SubmissionID`),
  UNIQUE KEY `uq_submission` (`StudentID`,`AssignmentID`),
  KEY `fk_submission_assignment` (`AssignmentID`),
  CONSTRAINT `fk_submission_assignment` FOREIGN KEY (`AssignmentID`) REFERENCES `Assignment` (`AssignmentID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_submission_student` FOREIGN KEY (`StudentID`) REFERENCES `Student` (`StudentID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_submission_marks` CHECK ((`Marks` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AssignmentSubmission`
--

LOCK TABLES `AssignmentSubmission` WRITE;
/*!40000 ALTER TABLE `AssignmentSubmission` DISABLE KEYS */;
INSERT INTO `AssignmentSubmission` VALUES (1,1,1,'Graded','2025-11-18','Submitted before the due date.','er_diagram_aarav.pdf',18.00,'A','Good work. Mark the keys clearly.'),(2,1,2,'Submitted','2025-11-19',NULL,'er_diagram_simran.pdf',NULL,NULL,NULL),(3,2,1,'Pending',NULL,NULL,NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `AssignmentSubmission` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `p4_validate_marks_insert` BEFORE INSERT ON `assignmentsubmission` FOR EACH ROW BEGIN
    DECLARE v_total_marks INT DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_total_marks = NULL;

    SELECT TotalMarks
    INTO v_total_marks
    FROM Assignment
    WHERE AssignmentID = NEW.AssignmentID;

    IF v_total_marks IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Assignment not found or total marks unavailable';
    END IF;

    IF NEW.Marks IS NOT NULL
       AND (NEW.Marks < 0 OR NEW.Marks > v_total_marks) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Marks cannot exceed assignment total marks';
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
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `p4_validate_marks_update` BEFORE UPDATE ON `assignmentsubmission` FOR EACH ROW BEGIN
    DECLARE v_total_marks INT DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_total_marks = NULL;

    SELECT TotalMarks
    INTO v_total_marks
    FROM Assignment
    WHERE AssignmentID = NEW.AssignmentID;

    IF v_total_marks IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Assignment not found or total marks unavailable';
    END IF;

    IF NEW.Marks IS NOT NULL
       AND (NEW.Marks < 0 OR NEW.Marks > v_total_marks) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Updated marks cannot exceed assignment total marks';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `AttendanceRecord`
--

DROP TABLE IF EXISTS `AttendanceRecord`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AttendanceRecord` (
  `AttendanceID` int unsigned NOT NULL AUTO_INCREMENT,
  `StudentID` int unsigned NOT NULL,
  `SubjectCode` varchar(10) NOT NULL,
  `AttendedClasses` smallint unsigned NOT NULL DEFAULT '0',
  `TotalClasses` smallint unsigned NOT NULL DEFAULT '0',
  `Status` enum('Safe','Warning','Critical') NOT NULL,
  PRIMARY KEY (`AttendanceID`),
  UNIQUE KEY `uq_attendance` (`StudentID`,`SubjectCode`),
  KEY `fk_attendance_subject` (`SubjectCode`),
  CONSTRAINT `fk_attendance_student` FOREIGN KEY (`StudentID`) REFERENCES `Student` (`StudentID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_attendance_subject` FOREIGN KEY (`SubjectCode`) REFERENCES `Subject` (`SubjectCode`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_attendance_classes` CHECK ((`AttendedClasses` <= `TotalClasses`))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AttendanceRecord`
--

LOCK TABLES `AttendanceRecord` WRITE;
/*!40000 ALTER TABLE `AttendanceRecord` DISABLE KEYS */;
INSERT INTO `AttendanceRecord` VALUES (1,1,'CS201',36,40,'Safe'),(2,1,'CS202',20,40,'Critical'),(3,2,'CS201',34,40,'Safe'),(4,3,'EC201',28,35,'Safe');
/*!40000 ALTER TABLE `AttendanceRecord` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Department`
--

DROP TABLE IF EXISTS `Department`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Department` (
  `DepartmentID` int unsigned NOT NULL AUTO_INCREMENT,
  `DepartmentName` varchar(100) NOT NULL,
  `HeadOfDepartment` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`DepartmentID`),
  UNIQUE KEY `uq_department_name` (`DepartmentName`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Department`
--

LOCK TABLES `Department` WRITE;
/*!40000 ALTER TABLE `Department` DISABLE KEYS */;
INSERT INTO `Department` VALUES (1,'Computer Science and Engineering','Dr. Rajesh Verma'),(2,'Electronics and Communication Engineering','Dr. Sunita Rao');
/*!40000 ALTER TABLE `Department` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Enrollment`
--

DROP TABLE IF EXISTS `Enrollment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Enrollment` (
  `EnrollmentID` int unsigned NOT NULL AUTO_INCREMENT,
  `StudentID` int unsigned NOT NULL,
  `SubjectCode` varchar(10) NOT NULL,
  `Semester` tinyint unsigned NOT NULL,
  `AcademicYear` char(9) NOT NULL,
  PRIMARY KEY (`EnrollmentID`),
  UNIQUE KEY `uq_enrollment` (`StudentID`,`SubjectCode`,`AcademicYear`),
  KEY `fk_enrollment_subject` (`SubjectCode`),
  CONSTRAINT `fk_enrollment_student` FOREIGN KEY (`StudentID`) REFERENCES `Student` (`StudentID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_enrollment_subject` FOREIGN KEY (`SubjectCode`) REFERENCES `Subject` (`SubjectCode`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_enrollment_semester` CHECK ((`Semester` >= 1)),
  CONSTRAINT `chk_enrollment_year` CHECK (regexp_like(`AcademicYear`,_utf8mb4'^[0-9]{4}-[0-9]{4}$'))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Enrollment`
--

LOCK TABLES `Enrollment` WRITE;
/*!40000 ALTER TABLE `Enrollment` DISABLE KEYS */;
INSERT INTO `Enrollment` VALUES (1,1,'CS201',3,'2025-2026'),(2,1,'CS202',3,'2025-2026'),(3,2,'CS201',3,'2025-2026'),(4,3,'EC201',3,'2025-2026');
/*!40000 ALTER TABLE `Enrollment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Faculty`
--

DROP TABLE IF EXISTS `Faculty`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Faculty` (
  `FacultyID` int unsigned NOT NULL AUTO_INCREMENT,
  `FacultyName` varchar(100) NOT NULL,
  `Email` varchar(100) NOT NULL,
  `Phone` varchar(15) DEFAULT NULL,
  `Designation` varchar(50) DEFAULT NULL,
  `DepartmentID` int unsigned NOT NULL,
  PRIMARY KEY (`FacultyID`),
  UNIQUE KEY `uq_faculty_email` (`Email`),
  KEY `fk_faculty_department` (`DepartmentID`),
  CONSTRAINT `fk_faculty_department` FOREIGN KEY (`DepartmentID`) REFERENCES `Department` (`DepartmentID`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Faculty`
--

LOCK TABLES `Faculty` WRITE;
/*!40000 ALTER TABLE `Faculty` DISABLE KEYS */;
INSERT INTO `Faculty` VALUES (1,'Dr. Anil Kumar','anil.kumar@univo.edu','9876500001','Professor',1),(2,'Ms. Neha Gupta','neha.gupta@univo.edu','9876500002','Assistant Professor',1),(3,'Dr. Meera Iyer','meera.iyer@univo.edu',NULL,'Associate Professor',2);
/*!40000 ALTER TABLE `Faculty` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Student`
--

DROP TABLE IF EXISTS `Student`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Student` (
  `StudentID` int unsigned NOT NULL AUTO_INCREMENT,
  `RollNo` varchar(20) NOT NULL,
  `FirstName` varchar(50) NOT NULL,
  `LastName` varchar(50) NOT NULL,
  `Email` varchar(100) NOT NULL,
  `Phone` varchar(15) DEFAULT NULL,
  `Street` varchar(100) DEFAULT NULL,
  `City` varchar(50) DEFAULT NULL,
  `State` varchar(50) DEFAULT NULL,
  `PIN` char(6) DEFAULT NULL,
  `DepartmentID` int unsigned NOT NULL,
  `Semester` tinyint unsigned NOT NULL,
  `Section` varchar(5) NOT NULL,
  `CGPA` decimal(4,2) DEFAULT NULL,
  PRIMARY KEY (`StudentID`),
  UNIQUE KEY `uq_student_rollno` (`RollNo`),
  UNIQUE KEY `uq_student_email` (`Email`),
  KEY `fk_student_department` (`DepartmentID`),
  CONSTRAINT `fk_student_department` FOREIGN KEY (`DepartmentID`) REFERENCES `Department` (`DepartmentID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_student_cgpa` CHECK (((`CGPA` >= 0) and (`CGPA` <= 10))),
  CONSTRAINT `chk_student_pin` CHECK (regexp_like(`PIN`,_utf8mb4'^[0-9]{6}$')),
  CONSTRAINT `chk_student_semester` CHECK ((`Semester` >= 1))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Student`
--

LOCK TABLES `Student` WRITE;
/*!40000 ALTER TABLE `Student` DISABLE KEYS */;
INSERT INTO `Student` VALUES (1,'2510990101','Aarav','Mehta','aarav.mehta@univo.edu','9811000001','12 Model Town','Patiala','Punjab','147001',1,3,'3G10',8.45),(2,'2510990102','Simran','Kaur','simran.kaur@univo.edu','9811000002','45 Sector 17','Chandigarh','Chandigarh','160017',1,3,'3G10',9.10),(3,'2510990107','Rohan','Das','rohan.das@univo.edu',NULL,NULL,NULL,NULL,NULL,2,3,'3G11',NULL);
/*!40000 ALTER TABLE `Student` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `StudyNote`
--

DROP TABLE IF EXISTS `StudyNote`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `StudyNote` (
  `NoteID` int unsigned NOT NULL AUTO_INCREMENT,
  `SubjectCode` varchar(10) NOT NULL,
  `FacultyID` int unsigned NOT NULL,
  `Title` varchar(150) NOT NULL,
  `NoteType` enum('PDF','PPT','DOCX') NOT NULL,
  `UploadDate` date NOT NULL,
  PRIMARY KEY (`NoteID`),
  KEY `fk_note_subject` (`SubjectCode`),
  KEY `fk_note_faculty` (`FacultyID`),
  CONSTRAINT `fk_note_faculty` FOREIGN KEY (`FacultyID`) REFERENCES `Faculty` (`FacultyID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_note_subject` FOREIGN KEY (`SubjectCode`) REFERENCES `Subject` (`SubjectCode`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `StudyNote`
--

LOCK TABLES `StudyNote` WRITE;
/*!40000 ALTER TABLE `StudyNote` DISABLE KEYS */;
INSERT INTO `StudyNote` VALUES (1,'CS201',1,'DBMS Unit 3: Normalization','PDF','2025-10-10'),(2,'CS201',1,'ER Modelling Slides','PPT','2025-09-25'),(3,'CS202',2,'Linked Lists Notes','DOCX','2025-10-05');
/*!40000 ALTER TABLE `StudyNote` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Subject`
--

DROP TABLE IF EXISTS `Subject`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Subject` (
  `SubjectCode` varchar(10) NOT NULL,
  `SubjectName` varchar(100) NOT NULL,
  `DepartmentID` int unsigned NOT NULL,
  `FacultyID` int unsigned NOT NULL,
  `Semester` tinyint unsigned NOT NULL,
  `Credits` tinyint unsigned NOT NULL,
  PRIMARY KEY (`SubjectCode`),
  KEY `fk_subject_department` (`DepartmentID`),
  KEY `fk_subject_faculty` (`FacultyID`),
  CONSTRAINT `fk_subject_department` FOREIGN KEY (`DepartmentID`) REFERENCES `Department` (`DepartmentID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_subject_faculty` FOREIGN KEY (`FacultyID`) REFERENCES `Faculty` (`FacultyID`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_subject_credits` CHECK ((`Credits` > 0)),
  CONSTRAINT `chk_subject_semester` CHECK ((`Semester` >= 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Subject`
--

LOCK TABLES `Subject` WRITE;
/*!40000 ALTER TABLE `Subject` DISABLE KEYS */;
INSERT INTO `Subject` VALUES ('CS201','Database Management Systems',1,1,3,4),('CS202','Data Structures',1,2,3,4),('EC201','Digital Electronics',2,3,3,3);
/*!40000 ALTER TABLE `Subject` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `TimetableSlot`
--

DROP TABLE IF EXISTS `TimetableSlot`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `TimetableSlot` (
  `SlotID` int unsigned NOT NULL AUTO_INCREMENT,
  `SubjectCode` varchar(10) NOT NULL,
  `Day` enum('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday') NOT NULL,
  `StartTime` time NOT NULL,
  `EndTime` time NOT NULL,
  `Room` varchar(20) NOT NULL,
  `SessionType` enum('Lecture','Lab','Tutorial') NOT NULL,
  PRIMARY KEY (`SlotID`),
  KEY `fk_timetable_subject` (`SubjectCode`),
  CONSTRAINT `fk_timetable_subject` FOREIGN KEY (`SubjectCode`) REFERENCES `Subject` (`SubjectCode`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_timetable_time` CHECK ((`EndTime` > `StartTime`))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `TimetableSlot`
--

LOCK TABLES `TimetableSlot` WRITE;
/*!40000 ALTER TABLE `TimetableSlot` DISABLE KEYS */;
INSERT INTO `TimetableSlot` VALUES (1,'CS201','Monday','09:00:00','10:00:00','A-101','Lecture'),(2,'CS201','Wednesday','11:00:00','13:00:00','Lab-3','Lab'),(3,'CS201','Tuesday','10:00:00','11:00:00','A-102','Lecture'),(4,'EC201','Thursday','14:00:00','15:00:00','B-204','Tutorial');
/*!40000 ALTER TABLE `TimetableSlot` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'UNIVO_Phase3'
--
/*!50003 DROP FUNCTION IF EXISTS `p4_attendance_percentage` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `p4_attendance_percentage`(
    p_student_id INT,
    p_subject_code VARCHAR(10)
) RETURNS decimal(5,2)
    READS SQL DATA
BEGIN
    DECLARE v_percentage DECIMAL(5,2) DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        RETURN 0;

    SELECT COALESCE(
        MAX(
            CASE
                WHEN TotalClasses > 0
                THEN (AttendedClasses / TotalClasses) * 100
                ELSE 0
            END
        ), 0
    )
    INTO v_percentage
    FROM AttendanceRecord
    WHERE StudentID = p_student_id
      AND SubjectCode = p_subject_code;

    RETURN v_percentage;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `p4_submission_percentage` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `p4_submission_percentage`(
    p_submission_id INT
) RETURNS decimal(5,2)
    READS SQL DATA
BEGIN
    DECLARE v_percentage DECIMAL(5,2) DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        RETURN 0;

    SELECT COALESCE(
        MAX(
            CASE
                WHEN a.TotalMarks > 0 AND sb.Marks IS NOT NULL
                THEN (sb.Marks / a.TotalMarks) * 100
                ELSE 0
            END
        ), 0
    )
    INTO v_percentage
    FROM AssignmentSubmission sb
    JOIN Assignment a
      ON a.AssignmentID = sb.AssignmentID
    WHERE sb.SubmissionID = p_submission_id;

    RETURN v_percentage;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `p4_cursor_attendance_alerts` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `p4_cursor_attendance_alerts`()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_student_id INT;
    DECLARE v_first_name VARCHAR(50);
    DECLARE v_last_name VARCHAR(50);
    DECLARE v_subject_code VARCHAR(10);
    DECLARE v_attended INT;
    DECLARE v_total INT;
    DECLARE v_percentage DECIMAL(5,2);

    DECLARE attendance_cursor CURSOR FOR
        SELECT s.StudentID, s.FirstName, s.LastName,
               a.SubjectCode, a.AttendedClasses, a.TotalClasses
        FROM AttendanceRecord a
        JOIN Student s ON s.StudentID = a.StudentID
        WHERE a.TotalClasses > 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS P4_AttendanceAlerts;
        RESIGNAL;
    END;

    CREATE TEMPORARY TABLE IF NOT EXISTS P4_AttendanceAlerts (
        StudentID INT,
        StudentName VARCHAR(110),
        SubjectCode VARCHAR(10),
        AttendancePercentage DECIMAL(5,2),
        Alert VARCHAR(30)
    );

    TRUNCATE TABLE P4_AttendanceAlerts;

    OPEN attendance_cursor;

    attendance_loop: LOOP
        FETCH attendance_cursor
        INTO v_student_id, v_first_name, v_last_name,
             v_subject_code, v_attended, v_total;

        IF v_done = 1 THEN
            LEAVE attendance_loop;
        END IF;

        SET v_percentage = (v_attended / v_total) * 100;

        IF v_percentage < 75 THEN
            INSERT INTO P4_AttendanceAlerts
            VALUES (
                v_student_id,
                CONCAT(v_first_name, ' ', v_last_name),
                v_subject_code,
                v_percentage,
                'Attendance Below 75%'
            );
        END IF;
    END LOOP;

    CLOSE attendance_cursor;

    SELECT * FROM P4_AttendanceAlerts;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `p4_cursor_pending_submissions` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `p4_cursor_pending_submissions`()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_submission_id INT;
    DECLARE v_student_id INT;
    DECLARE v_assignment_id INT;
    DECLARE v_status VARCHAR(30);

    DECLARE submission_cursor CURSOR FOR
        SELECT SubmissionID, StudentID, AssignmentID, Status
        FROM AssignmentSubmission
        WHERE Status IN ('Pending', 'Submitted');

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS P4_PendingReport;
        RESIGNAL;
    END;

    CREATE TEMPORARY TABLE IF NOT EXISTS P4_PendingReport (
        SubmissionID INT,
        StudentID INT,
        AssignmentID INT,
        SubmissionStatus VARCHAR(30)
    );

    TRUNCATE TABLE P4_PendingReport;

    OPEN submission_cursor;

    submission_loop: LOOP
        FETCH submission_cursor
        INTO v_submission_id, v_student_id,
             v_assignment_id, v_status;

        IF v_done = 1 THEN
            LEAVE submission_loop;
        END IF;

        INSERT INTO P4_PendingReport
        VALUES (
            v_submission_id, v_student_id,
            v_assignment_id, v_status
        );
    END LOOP;

    CLOSE submission_cursor;

    SELECT * FROM P4_PendingReport;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `p4_department_student_count` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `p4_department_student_count`(
    IN p_department_id INT,
    OUT p_student_count INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_student_count = 0;
        RESIGNAL;
    END;

    SELECT COUNT(*)
    INTO p_student_count
    FROM Student
    WHERE DepartmentID = p_department_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `p4_student_enrollment_summary` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `p4_student_enrollment_summary`(
    IN p_student_id INT,
    OUT p_enrollment_count INT,
    OUT p_subject_count INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_enrollment_count = 0;
        SET p_subject_count = 0;
        RESIGNAL;
    END;

    SELECT COUNT(*), COUNT(DISTINCT SubjectCode)
    INTO p_enrollment_count, p_subject_count
    FROM Enrollment
    WHERE StudentID = p_student_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-15 18:14:04
