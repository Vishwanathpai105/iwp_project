-- ============================================================
-- EduReg – TABLES ONLY (no stored procedures)
-- This file works in ALL versions of phpMyAdmin without errors.
--
-- Import this first. Then optionally import procedures_only.sql
-- ============================================================

DROP DATABASE IF EXISTS edureg_db;
CREATE DATABASE edureg_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE edureg_db;

-- 1. departments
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

-- 2. students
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
  UNIQUE KEY uq_student_id    (student_id),
  UNIQUE KEY uq_student_email (email),
  CONSTRAINT fk_student_dept FOREIGN KEY (department_id) REFERENCES departments(id)
);

INSERT INTO students (student_id, first_name, last_name, email, password_hash, department_id, year_of_study, semester) VALUES
  ('STU2024001', 'John', 'Doe',   'john@college.edu',
   '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 1, 3, 5),
  ('STU2024002', 'Jane', 'Smith', 'jane@college.edu',
   '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 2, 2, 3);

-- 3. admins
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

INSERT INTO admins (username, email, password_hash, full_name, role) VALUES
  ('admin',     'admin@college.edu',     '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrator',    'super_admin'),
  ('registrar', 'registrar@college.edu', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Registrar Office', 'registrar');

-- 4. courses
CREATE TABLE courses (
  id              INT           NOT NULL AUTO_INCREMENT,
  course_code     VARCHAR(10)   NOT NULL,
  title           VARCHAR(150)  NOT NULL,
  description     TEXT,
  instructor_name VARCHAR(100)  NOT NULL,
  department_id   INT           NOT NULL,
  credits         TINYINT       NOT NULL,
  max_seats       INT           NOT NULL DEFAULT 60,
  fee             DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  semester        TINYINT       NOT NULL,
  academic_year   VARCHAR(9)    NOT NULL DEFAULT '2024-2025',
  emoji           VARCHAR(10),
  is_active       TINYINT(1)    NOT NULL DEFAULT 1,
  created_at      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_course_code (course_code),
  CONSTRAINT fk_course_dept FOREIGN KEY (department_id) REFERENCES departments(id)
);

INSERT INTO courses (course_code, title, instructor_name, department_id, credits, max_seats, fee, semester, academic_year) VALUES
  ('CS401', 'Data Structures & Algorithms',  'Dr. Ramesh Kumar',   1, 4, 60,  8500.00, 5, '2024-2025'),
  ('CS402', 'Database Management Systems',   'Prof. Meena Sharma', 1, 4, 55,  9000.00, 5, '2024-2025'),
  ('CS403', 'Operating Systems',             'Dr. Vikram Nair',    1, 3, 50,  7500.00, 5, '2024-2025'),
  ('CS404', 'Computer Networks',             'Prof. Anjali Rao',   1, 3, 45,  7000.00, 5, '2024-2025'),
  ('IT301', 'Web Technologies',              'Dr. Suresh Patel',   2, 4, 60, 10000.00, 5, '2024-2025'),
  ('IT302', 'Cloud Computing',               'Prof. Kavita Singh', 2, 3, 40, 11500.00, 5, '2024-2025'),
  ('EC201', 'Digital Electronics',           'Dr. Mohan Das',      3, 4, 55,  8000.00, 3, '2024-2025'),
  ('EC202', 'Signal Processing',             'Prof. Priya Menon',  3, 3, 45,  8500.00, 5, '2024-2025'),
  ('MA301', 'Advanced Calculus',             'Dr. Deepak Joshi',   4, 4, 70,  4500.00, 3, '2024-2025'),
  ('MA302', 'Linear Algebra',                'Prof. Sunita Verma', 4, 3, 60,  4000.00, 3, '2024-2025'),
  ('PH201', 'Quantum Mechanics',             'Dr. Arjun Krishnan', 5, 4, 40,  9500.00, 5, '2024-2025'),
  ('BA401', 'Business Analytics',            'Prof. Rekha Gupta',  6, 3, 50, 12000.00, 5, '2024-2025');

-- 5. course_schedules
CREATE TABLE course_schedules (
  id          INT        NOT NULL AUTO_INCREMENT,
  course_id   INT        NOT NULL,
  day_of_week VARCHAR(3) NOT NULL,
  start_time  TIME       NOT NULL,
  end_time    TIME       NOT NULL,
  room        VARCHAR(20),
  PRIMARY KEY (id),
  CONSTRAINT fk_sched_course FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

INSERT INTO course_schedules (course_id, day_of_week, start_time, end_time, room) VALUES
  (1,  'Mon', '09:00:00', '10:30:00', 'LH-101'),
  (1,  'Wed', '09:00:00', '10:30:00', 'LH-101'),
  (2,  'Tue', '10:30:00', '12:00:00', 'LH-102'),
  (2,  'Thu', '10:30:00', '12:00:00', 'LH-102'),
  (3,  'Mon', '14:00:00', '15:00:00', 'LH-201'),
  (3,  'Wed', '14:00:00', '15:00:00', 'LH-201'),
  (3,  'Fri', '14:00:00', '15:00:00', 'LH-201'),
  (4,  'Tue', '14:00:00', '15:30:00', 'LH-103'),
  (4,  'Thu', '14:00:00', '15:30:00', 'LH-103'),
  (5,  'Mon', '11:00:00', '12:00:00', 'LH-301'),
  (5,  'Wed', '11:00:00', '12:00:00', 'LH-301'),
  (5,  'Fri', '11:00:00', '12:00:00', 'LH-301'),
  (6,  'Tue', '09:00:00', '10:30:00', 'LH-202'),
  (6,  'Thu', '09:00:00', '10:30:00', 'LH-202'),
  (7,  'Mon', '08:00:00', '09:30:00', 'EC-101'),
  (7,  'Thu', '08:00:00', '09:30:00', 'EC-101'),
  (8,  'Wed', '10:00:00', '11:30:00', 'EC-102'),
  (8,  'Fri', '10:00:00', '11:30:00', 'EC-102'),
  (9,  'Mon', '07:30:00', '08:30:00', 'MA-101'),
  (9,  'Tue', '07:30:00', '08:30:00', 'MA-101'),
  (9,  'Thu', '07:30:00', '08:30:00', 'MA-101'),
  (10, 'Wed', '15:00:00', '16:30:00', 'MA-102'),
  (10, 'Fri', '15:00:00', '16:30:00', 'MA-102'),
  (11, 'Tue', '11:00:00', '12:30:00', 'PH-101'),
  (11, 'Thu', '11:00:00', '12:30:00', 'PH-101'),
  (12, 'Mon', '16:00:00', '17:30:00', 'BA-101'),
  (12, 'Wed', '16:00:00', '17:30:00', 'BA-101');

-- 6. enrollments
CREATE TABLE enrollments (
  id          INT        NOT NULL AUTO_INCREMENT,
  student_id  INT        NOT NULL,
  course_id   INT        NOT NULL,
  enrolled_at TIMESTAMP  NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status      VARCHAR(10) NOT NULL DEFAULT 'active',
  PRIMARY KEY (id),
  UNIQUE KEY uq_enrollment (student_id, course_id),
  CONSTRAINT fk_enroll_student FOREIGN KEY (student_id) REFERENCES students(id),
  CONSTRAINT fk_enroll_course  FOREIGN KEY (course_id)  REFERENCES courses(id)
);

-- 7. payments
CREATE TABLE payments (
  id                  INT           NOT NULL AUTO_INCREMENT,
  transaction_id      VARCHAR(30)   NOT NULL,
  student_id          INT           NOT NULL,
  course_id           INT           NOT NULL,
  enrollment_id       INT,
  amount_fee          DECIMAL(10,2) NOT NULL,
  platform_fee        DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  gst_amount          DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  total_amount        DECIMAL(10,2) NOT NULL,
  payment_method      VARCHAR(20)   NOT NULL,
  payment_status      VARCHAR(20)   NOT NULL DEFAULT 'success',
  payment_gateway_ref VARCHAR(100),
  paid_at             TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_txn (transaction_id),
  CONSTRAINT fk_pay_student FOREIGN KEY (student_id) REFERENCES students(id),
  CONSTRAINT fk_pay_course  FOREIGN KEY (course_id)  REFERENCES courses(id)
);

-- 8. View: course_seat_status
CREATE VIEW course_seat_status AS
SELECT
  c.id,
  c.course_code,
  c.title,
  c.instructor_name,
  d.name                                     AS department,
  c.credits,
  c.fee,
  c.max_seats,
  COUNT(e.id)                                AS enrolled_count,
  (c.max_seats - COUNT(e.id))                AS available_seats,
  ROUND(COUNT(e.id) / c.max_seats * 100, 1)  AS fill_percentage,
  CASE
    WHEN COUNT(e.id) >= c.max_seats          THEN 'full'
    WHEN COUNT(e.id) >= (c.max_seats * 0.80) THEN 'limited'
    ELSE                                          'available'
  END                                        AS seat_status
FROM courses c
LEFT JOIN departments d ON c.department_id = d.id
LEFT JOIN enrollments e ON c.id = e.course_id AND e.status = 'active'
WHERE c.is_active = 1
GROUP BY c.id, c.course_code, c.title, c.instructor_name,
         d.name, c.credits, c.fee, c.max_seats;

-- Done!
SELECT 'EduReg tables created successfully!' AS Result;
