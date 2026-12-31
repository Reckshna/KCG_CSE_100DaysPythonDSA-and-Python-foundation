-- MySQL 8.4 classroom database. All records are synthetic.
-- Run once on a fresh py_mysql_lab schema using a local administrative account.
CREATE DATABASE IF NOT EXISTS py_mysql_lab CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE py_mysql_lab;
CREATE TABLE departments (department_id INT PRIMARY KEY, department_name VARCHAR(60) NOT NULL UNIQUE) ENGINE=InnoDB;
CREATE TABLE students (
 student_id INT PRIMARY KEY, student_name VARCHAR(80) NOT NULL,
 email VARCHAR(120) NOT NULL UNIQUE, department_id INT NOT NULL,
 city VARCHAR(60) NOT NULL, joined_on DATE NOT NULL,
 cgpa DECIMAL(4,2) NOT NULL CHECK (cgpa BETWEEN 0 AND 10),
 phone VARCHAR(20) NULL, active BOOLEAN NOT NULL DEFAULT TRUE,
 CONSTRAINT fk_student_department FOREIGN KEY (department_id) REFERENCES departments(department_id)
) ENGINE=InnoDB;
CREATE TABLE courses (course_id INT PRIMARY KEY, course_name VARCHAR(100) NOT NULL UNIQUE, fee DECIMAL(10,2) NOT NULL CHECK(fee>=0),duration_hours INT NOT NULL CHECK(duration_hours>0)) ENGINE=InnoDB;
CREATE TABLE enrollments (
 enrollment_id INT PRIMARY KEY,student_id INT NOT NULL,course_id INT NOT NULL,
 enrolled_on DATE NOT NULL,status VARCHAR(15) NOT NULL CHECK(status IN ('active','completed','cancelled')),
 UNIQUE(student_id,course_id),
 FOREIGN KEY(student_id) REFERENCES students(student_id),FOREIGN KEY(course_id) REFERENCES courses(course_id)
) ENGINE=InnoDB;
CREATE TABLE assessments (
 assessment_id INT PRIMARY KEY,student_id INT NOT NULL,course_id INT NOT NULL,
 attempt_no INT NOT NULL CHECK(attempt_no>0),score DECIMAL(5,2) NULL CHECK(score BETWEEN 0 AND 100),assessed_on DATE NOT NULL,
 UNIQUE(student_id,course_id,attempt_no),
 FOREIGN KEY(student_id,course_id) REFERENCES enrollments(student_id,course_id)
) ENGINE=InnoDB;
CREATE TABLE payments (
 payment_id INT PRIMARY KEY,student_id INT NOT NULL,amount DECIMAL(10,2) NOT NULL CHECK(amount>=0),
 paid_on DATE NOT NULL,payment_status VARCHAR(15) NOT NULL CHECK(payment_status IN ('success','failed','pending')),
 payment_method VARCHAR(10) NOT NULL,FOREIGN KEY(student_id) REFERENCES students(student_id)
) ENGINE=InnoDB;
CREATE TABLE companies (company_id INT PRIMARY KEY,company_name VARCHAR(100) NOT NULL UNIQUE,city VARCHAR(60) NOT NULL) ENGINE=InnoDB;
CREATE TABLE placements (
 placement_id INT PRIMARY KEY,student_id INT NOT NULL,company_id INT NOT NULL,
 offered_on DATE NOT NULL,package_lpa DECIMAL(5,2) NOT NULL CHECK(package_lpa>0),
 offer_status VARCHAR(15) NOT NULL CHECK(offer_status IN ('accepted','pending','declined')),
 FOREIGN KEY(student_id) REFERENCES students(student_id),FOREIGN KEY(company_id) REFERENCES companies(company_id)
) ENGINE=InnoDB;
-- Separate scratch table for write exercises. Core teaching rows remain unchanged.
CREATE TABLE practice_notes (note_id INT PRIMARY KEY,note_text VARCHAR(200) NOT NULL,priority INT NOT NULL DEFAULT 1 CHECK(priority BETWEEN 1 AND 5)) ENGINE=InnoDB;
