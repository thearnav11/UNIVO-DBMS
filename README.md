# UNIVO – University Operating System

## Project Overview

UNIVO is a university academic management system designed to manage student information, faculty details, attendance, subject enrollments, timetables, assignments and study notes in a centralized database. The project focuses on implementing DBMS concepts to ensure data consistency, reduce redundancy and simplify academic management.

## Objectives

- Centralize university academic information.
- Reduce data redundancy through normalization.
- Maintain data integrity using keys and constraints.
- Simplify data retrieval using SQL queries and joins.
- Automate academic operations using stored programs.

## Key Features

- Student and faculty management
- Department and subject management
- Subject enrollment
- Attendance tracking and attendance alerts
- Timetable management
- Assignment and submission management
- Assignment marks validation
- Study notes management

## DBMS Concepts Implemented

- Entity-Relationship modelling using Chen notation
- Primary, foreign, candidate and composite keys
- One-to-many and many-to-many relationships
- Functional dependencies and attribute closure
- Normalization up to BCNF
- Database integrity constraints
- SQL joins and aggregate functions
- Stored procedures and functions
- Cursors
- Triggers
- Exception handling

## Database Structure

The database consists of 10 interconnected tables:

1. Department
2. Student
3. Faculty
4. Subject
5. Enrollment
6. AttendanceRecord
7. TimetableSlot
8. Assignment
9. AssignmentSubmission
10. StudyNote

## Project Phases

- **Phase 1:** Case study, requirement analysis and business rules.
- **Phase 2:** ER diagrams and relational schema design.
- **Phase 3:** Functional dependencies, normalization and SQL implementation.
- **Phase 4:** Stored procedures, functions, cursors, triggers and exception handling.

## Technologies Used

- MySQL
- MySQL Workbench
- SQL
- GitHub

## Execution Instructions

1. Open MySQL Workbench and connect to a MySQL server.
2. Open the `UNIVO_Final.sql` file.
3. Execute the SQL script in a fresh test environment.
4. Refresh the schemas and select `UNIVO_Phase3`.
5. Verify the tables, sample records and stored programs.

Note: The SQL export contains DROP TABLE statements and should not be executed over an existing database containing important data. Stored program import may require appropriate MySQL permissions.

## Project Outcome

The project demonstrates the practical application of database design, normalization, relational modelling and SQL programming in a university academic management system.

## Developed By

**Arnav Sharma**

B.Tech CSE (Artificial Intelligence and Machine Learning)

Chitkara University

Academic DBMS Project
