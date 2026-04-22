-- ============================================================
-- EduReg Smart Course Registration Portal
-- MySQL / MariaDB Schema  (works in phpMyAdmin, Workbench, CLI)
--
-- HOW TO RUN IN phpMyAdmin:
--   1. Open phpMyAdmin → click "New" → create database "edureg_db"
--   2. Click edureg_db → click the "SQL" tab
--   3. Paste this entire file → click "Go"
--
-- HOW TO RUN IN COMMAND LINE:
--   mysql -u root -p < schema.sql
-- ============================================================

-- Drop and recreate database (clean slate)
DROP DATABASE IF EXISTS edureg_db;
CREATE DATABASE edureg_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE edureg_db;

-- ============================================================
-- 1. DEPARTMENTS
-- ============================================================
CREATE TABLE departments (
  id         INT          NOT NULL AUTO_INCREMENT,
  name       VARCHAR(100) NOT NULL,
  code       VARCHAR(10)  NOT NULL,
  created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_dept_code (code)
);

INSERT INTO departments (name, code) VALUES
  ('Computer Science',        'CS'),
  ('Information Technology',  'IT'),
  ('Electronics Engineering', 'EC'),
  ('Mathematics',             'MA'),
  ('Physics',                 'PH'),
  ('Business Administration', 'BA'),
  ('Mechanical Engineering',  'ME'),
  ('Civil Engineering',       'CE');

-- ============================================================
-- 2. STUDENTS
-- ============================================================
CREATE TABLE students (
  id            INT          NOT NULL AUTO_INCREMENT,
  student_id    VARCHAR(20)  NOT NULL,
  first_name    VARCHAR(50)  NOT NULL,
  last_name     VARCHAR(50)  NOT NULL,
  email         VARCHAR(100) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  department_id INT          NOT NULL,
  year_of_study TINYINT      NOT NULL,
  semester      TINYINT      NOT NULL,
  date_of_birth DATE,
  phone         VARCHAR(20),
  is_active     TINYINT(1)   NOT NULL DEFAULT 1,
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_student_id (student_id),
  UNIQUE KEY uq_student_email (email),
  CONSTRAINT fk_student_dept FOREIGN KEY (department_id)
    REFERENCES departments(id)
);

-- Sample students (password = "student123")
INSERT INTO students
  (student_id, first_name, last_name, email, password_hash, department_id, year_of_study, semester)
VALUES
  ('STU2024001', 'John',  'Doe',   'john@college.edu',
   '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 1, 3, 5),
  ('STU2024002', 'Jane',  'Smith', 'jane@college.edu',
   '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 2, 2, 3);

-- ============================================================
-- 3. ADMINS
-- ============================================================
CREATE TABLE admins (
  id            INT          NOT NULL AUTO_INCREMENT,
  username      VARCHAR(50)  NOT NULL,
  email         VARCHAR(100) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  full_name     VARCHAR(100) NOT NULL,
  role          VARCHAR(30)  NOT NULL DEFAULT 'registrar',
  is_active     TINYINT(1)   NOT NULL DEFAULT 1,
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_admin_username (username),
  UNIQUE KEY uq_admin_email    (email)
);

-- Sample admins (password = "admin123")
INSERT INTO admins (username, email, password_hash, full_name, role) VALUES
  ('admin',     'admin@college.edu',     '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrator',    'super_admin'),
  ('registrar', 'registrar@college.edu', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Registrar Office', 'registrar');

-- ============================================================
-- 4. COURSES
-- ============================================================
CREATE TABLE courses (
  id              INT            NOT NULL AUTO_INCREMENT,
  course_code     VARCHAR(10)    NOT NULL,
  title           VARCHAR(150)   NOT NULL,
  description     TEXT,
  instructor_name VARCHAR(100)   NOT NULL,
  department_id   INT            NOT NULL,
  credits         TINYINT        NOT NULL,
  max_seats       INT            NOT NULL DEFAULT 60,
  fee             DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
  semester        TINYINT        NOT NULL,
  academic_year   VARCHAR(9)     NOT NULL DEFAULT '2024-2025',
  emoji           VARCHAR(10)             DEFAULT NULL,
  is_active       TINYINT(1)     NOT NULL DEFAULT 1,
  created_at      TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_course_code (course_code),
  CONSTRAINT fk_course_dept FOREIGN KEY (department_id)
    REFERENCES departments(id)
);

INSERT INTO courses
  (course_code, title, instructor_name, department_id, credits, max_seats, fee, semester, academic_year, emoji)
VALUES
  ('CS401', 'Data Structures & Algorithms',  'Dr. Ramesh Kumar',   1, 4, 60,  8500.00, 5, '2024-2025', NULL),
  ('CS402', 'Database Management Systems',   'Prof. Meena Sharma', 1, 4, 55,  9000.00, 5, '2024-2025', NULL),
  ('CS403', 'Operating Systems',             'Dr. Vikram Nair',    1, 3, 50,  7500.00, 5, '2024-2025', NULL),
  ('CS404', 'Computer Networks',             'Prof. Anjali Rao',   1, 3, 45,  7000.00, 5, '2024-2025', NULL),
  ('IT301', 'Web Technologies',              'Dr. Suresh Patel',   2, 4, 60, 10000.00, 5, '2024-2025', NULL),
  ('IT302', 'Cloud Computing',               'Prof. Kavita Singh', 2, 3, 40, 11500.00, 5, '2024-2025', NULL),
  ('EC201', 'Digital Electronics',           'Dr. Mohan Das',      3, 4, 55,  8000.00, 3, '2024-2025', NULL),
  ('EC202', 'Signal Processing',             'Prof. Priya Menon',  3, 3, 45,  8500.00, 5, '2024-2025', NULL),
  ('MA301', 'Advanced Calculus',             'Dr. Deepak Joshi',   4, 4, 70,  4500.00, 3, '2024-2025', NULL),
  ('MA302', 'Linear Algebra',                'Prof. Sunita Verma', 4, 3, 60,  4000.00, 3, '2024-2025', NULL),
  ('PH201', 'Quantum Mechanics',             'Dr. Arjun Krishnan', 5, 4, 40,  9500.00, 5, '2024-2025', NULL),
  ('BA401', 'Business Analytics',            'Prof. Rekha Gupta',  6, 3, 50, 12000.00, 5, '2024-2025', NULL);

-- ============================================================
-- 5. COURSE SCHEDULES
-- ============================================================
CREATE TABLE course_schedules (
  id          INT     NOT NULL AUTO_INCREMENT,
  course_id   INT     NOT NULL,
  day_of_week VARCHAR(3) NOT NULL,
  start_time  TIME    NOT NULL,
  end_time    TIME    NOT NULL,
  room        VARCHAR(20),
  PRIMARY KEY (id),
  CONSTRAINT fk_sched_course FOREIGN KEY (course_id)
    REFERENCES courses(id) ON DELETE CASCADE
);

INSERT INTO course_schedules (course_id, day_of_week, start_time, end_time, room) VALUES
  (1,  'Mon', '09:00', '10:30', 'LH-101'),
  (1,  'Wed', '09:00', '10:30', 'LH-101'),
  (2,  'Tue', '10:30', '12:00', 'LH-102'),
  (2,  'Thu', '10:30', '12:00', 'LH-102'),
  (3,  'Mon', '14:00', '15:00', 'LH-201'),
  (3,  'Wed', '14:00', '15:00', 'LH-201'),
  (3,  'Fri', '14:00', '15:00', 'LH-201'),
  (4,  'Tue', '14:00', '15:30', 'LH-103'),
  (4,  'Thu', '14:00', '15:30', 'LH-103'),
  (5,  'Mon', '11:00', '12:00', 'LH-301'),
  (5,  'Wed', '11:00', '12:00', 'LH-301'),
  (5,  'Fri', '11:00', '12:00', 'LH-301'),
  (6,  'Tue', '09:00', '10:30', 'LH-202'),
  (6,  'Thu', '09:00', '10:30', 'LH-202'),
  (7,  'Mon', '08:00', '09:30', 'EC-101'),
  (7,  'Thu', '08:00', '09:30', 'EC-101'),
  (8,  'Wed', '10:00', '11:30', 'EC-102'),
  (8,  'Fri', '10:00', '11:30', 'EC-102'),
  (9,  'Mon', '07:30', '08:30', 'MA-101'),
  (9,  'Tue', '07:30', '08:30', 'MA-101'),
  (9,  'Thu', '07:30', '08:30', 'MA-101'),
  (10, 'Wed', '15:00', '16:30', 'MA-102'),
  (10, 'Fri', '15:00', '16:30', 'MA-102'),
  (11, 'Tue', '11:00', '12:30', 'PH-101'),
  (11, 'Thu', '11:00', '12:30', 'PH-101'),
  (12, 'Mon', '16:00', '17:30', 'BA-101'),
  (12, 'Wed', '16:00', '17:30', 'BA-101');

-- ============================================================
-- 6. ENROLLMENTS
-- ============================================================
CREATE TABLE enrollments (
  id          INT       NOT NULL AUTO_INCREMENT,
  student_id  INT       NOT NULL,
  course_id   INT       NOT NULL,
  enrolled_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status      VARCHAR(10) NOT NULL DEFAULT 'active',
  PRIMARY KEY (id),
  UNIQUE KEY uq_enrollment (student_id, course_id),
  CONSTRAINT fk_enroll_student FOREIGN KEY (student_id) REFERENCES students(id),
  CONSTRAINT fk_enroll_course  FOREIGN KEY (course_id)  REFERENCES courses(id)
);

-- ============================================================
-- 7. PAYMENTS
-- ============================================================
CREATE TABLE payments (
  id                  INT            NOT NULL AUTO_INCREMENT,
  transaction_id      VARCHAR(30)    NOT NULL,
  student_id          INT            NOT NULL,
  course_id           INT            NOT NULL,
  enrollment_id       INT,
  amount_fee          DECIMAL(10,2)  NOT NULL,
  platform_fee        DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
  gst_amount          DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
  total_amount        DECIMAL(10,2)  NOT NULL,
  payment_method      VARCHAR(20)    NOT NULL,
  payment_status      VARCHAR(20)    NOT NULL DEFAULT 'success',
  payment_gateway_ref VARCHAR(100),
  paid_at             TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_txn (transaction_id),
  CONSTRAINT fk_pay_student FOREIGN KEY (student_id) REFERENCES students(id),
  CONSTRAINT fk_pay_course  FOREIGN KEY (course_id)  REFERENCES courses(id)
);

-- ============================================================
-- 8. VIEW: course_seat_status
-- ============================================================
CREATE VIEW course_seat_status AS
SELECT
  c.id,
  c.course_code,
  c.title,
  c.instructor_name,
  d.name                                        AS department,
  c.credits,
  c.fee,
  c.max_seats,
  COUNT(e.id)                                   AS enrolled_count,
  (c.max_seats - COUNT(e.id))                   AS available_seats,
  ROUND(COUNT(e.id) / c.max_seats * 100, 1)     AS fill_percentage,
  CASE
    WHEN COUNT(e.id) >= c.max_seats             THEN 'full'
    WHEN COUNT(e.id) >= (c.max_seats * 0.8)     THEN 'limited'
    ELSE                                              'available'
  END                                           AS seat_status
FROM courses c
LEFT JOIN departments d  ON c.department_id = d.id
LEFT JOIN enrollments e  ON c.id = e.course_id AND e.status = 'active'
WHERE c.is_active = 1
GROUP BY c.id, c.course_code, c.title, c.instructor_name,
         d.name, c.credits, c.fee, c.max_seats;

-- ============================================================
-- 9. STORED PROCEDURE: enroll_student  (clash detection)
--    NOTE: In phpMyAdmin, run this block SEPARATELY after
--          setting the delimiter to $$ in the interface,
--          OR just skip it — the PHP API handles clash
--          detection without needing this procedure.
-- ============================================================

DROP PROCEDURE IF EXISTS enroll_student;

DELIMITER $$

CREATE PROCEDURE enroll_student(
  IN  p_student_id         INT,
  IN  p_course_id          INT,
  OUT p_result             VARCHAR(50),
  OUT p_clash_course_code  VARCHAR(10)
)
BEGIN
  DECLARE v_enrolled      INT      DEFAULT 0;
  DECLARE v_max_seats     INT      DEFAULT 0;
  DECLARE v_clash_id      INT      DEFAULT NULL;
  DECLARE v_clash_code    VARCHAR(10) DEFAULT NULL;

  -- 1. Check seat count
  SELECT COUNT(*) INTO v_enrolled
  FROM   enrollments
  WHERE  course_id = p_course_id AND status = 'active';

  SELECT max_seats INTO v_max_seats
  FROM   courses WHERE id = p_course_id;

  IF v_enrolled >= v_max_seats THEN
    SET p_result            = 'SEATS_FULL';
    SET p_clash_course_code = NULL;
    LEAVE enroll_student;
  END IF;

  -- 2. Clash check
  SELECT cs_existing.course_id INTO v_clash_id
  FROM   enrollments e_existing
  JOIN   course_schedules cs_existing ON cs_existing.course_id = e_existing.course_id
  JOIN   course_schedules cs_new      ON cs_new.course_id      = p_course_id
  WHERE  e_existing.student_id  = p_student_id
    AND  e_existing.status      = 'active'
    AND  cs_existing.day_of_week = cs_new.day_of_week
    AND  cs_existing.start_time  < cs_new.end_time
    AND  cs_existing.end_time    > cs_new.start_time
  LIMIT 1;

  IF v_clash_id IS NOT NULL THEN
    SELECT course_code INTO v_clash_code
    FROM   courses WHERE id = v_clash_id;
    SET p_result            = 'CLASH_DETECTED';
    SET p_clash_course_code = v_clash_code;
    LEAVE enroll_student;
  END IF;

  -- 3. Enroll
  INSERT INTO enrollments (student_id, course_id, status)
  VALUES (p_student_id, p_course_id, 'active')
  ON DUPLICATE KEY UPDATE status = 'active';

  SET p_result            = 'SUCCESS';
  SET p_clash_course_code = NULL;

END$$

DELIMITER ;

-- ============================================================
-- 10. STORED PROCEDURE: process_payment_and_enroll
-- ============================================================

DROP PROCEDURE IF EXISTS process_payment_and_enroll;

DELIMITER $$

CREATE PROCEDURE process_payment_and_enroll(
  IN  p_student_id   INT,
  IN  p_course_id    INT,
  IN  p_txn_id       VARCHAR(30),
  IN  p_method       VARCHAR(20),
  IN  p_gateway_ref  VARCHAR(100),
  OUT p_result       VARCHAR(50)
)
BEGIN
  DECLARE v_fee        DECIMAL(10,2) DEFAULT 0;
  DECLARE v_max_seats  INT           DEFAULT 0;
  DECLARE v_enrolled   INT           DEFAULT 0;
  DECLARE v_pf         DECIMAL(10,2);
  DECLARE v_gst        DECIMAL(10,2);
  DECLARE v_total      DECIMAL(10,2);
  DECLARE v_enroll_id  INT           DEFAULT 0;

  -- Get fee and max seats
  SELECT fee, max_seats INTO v_fee, v_max_seats
  FROM   courses WHERE id = p_course_id;

  -- Seat check
  SELECT COUNT(*) INTO v_enrolled
  FROM   enrollments
  WHERE  course_id = p_course_id AND status = 'active';

  IF v_enrolled >= v_max_seats THEN
    SET p_result = 'SEATS_FULL';
    LEAVE process_payment_and_enroll;
  END IF;

  -- Fee breakdown
  SET v_pf    = ROUND(v_fee * 0.02, 2);
  SET v_gst   = ROUND((v_fee + v_pf) * 0.18, 2);
  SET v_total = v_fee + v_pf + v_gst;

  -- Enroll
  INSERT INTO enrollments (student_id, course_id, status)
  VALUES (p_student_id, p_course_id, 'active')
  ON DUPLICATE KEY UPDATE status = 'active';

  SET v_enroll_id = LAST_INSERT_ID();

  -- Record payment
  INSERT INTO payments
    (transaction_id, student_id, course_id, enrollment_id,
     amount_fee, platform_fee, gst_amount, total_amount,
     payment_method, payment_status, payment_gateway_ref)
  VALUES
    (p_txn_id, p_student_id, p_course_id, v_enroll_id,
     v_fee, v_pf, v_gst, v_total,
     p_method, 'success', p_gateway_ref);

  SET p_result = 'SUCCESS';

END$$

DELIMITER ;

-- ============================================================
-- Done! Tables created:
--   departments, students, admins, courses,
--   course_schedules, enrollments, payments
-- Views: course_seat_status
-- Procedures: enroll_student, process_payment_and_enroll
-- ============================================================
