-- ============================================================
-- EduReg – Stored Procedures ONLY
-- Run this file AFTER schema.sql has been imported successfully
--
-- In phpMyAdmin:
--   1. Select database "edureg_db" on the left
--   2. Click the "SQL" tab
--   3. Paste THIS entire file → click "Go"
-- ============================================================

USE edureg_db;

DROP PROCEDURE IF EXISTS enroll_student;
DROP PROCEDURE IF EXISTS process_payment_and_enroll;

DELIMITER $$

-- Procedure 1: Clash-safe enrollment
CREATE PROCEDURE enroll_student(
  IN  p_student_id         INT,
  IN  p_course_id          INT,
  OUT p_result             VARCHAR(50),
  OUT p_clash_course_code  VARCHAR(10)
)
BEGIN
  DECLARE v_enrolled   INT         DEFAULT 0;
  DECLARE v_max_seats  INT         DEFAULT 0;
  DECLARE v_clash_id   INT         DEFAULT NULL;
  DECLARE v_clash_code VARCHAR(10) DEFAULT NULL;

  SELECT COUNT(*) INTO v_enrolled
  FROM enrollments WHERE course_id = p_course_id AND status = 'active';

  SELECT max_seats INTO v_max_seats FROM courses WHERE id = p_course_id;

  IF v_enrolled >= v_max_seats THEN
    SET p_result = 'SEATS_FULL';
    SET p_clash_course_code = NULL;
    LEAVE enroll_student;
  END IF;

  SELECT cs1.course_id INTO v_clash_id
  FROM   enrollments e
  JOIN   course_schedules cs1 ON cs1.course_id = e.course_id
  JOIN   course_schedules cs2 ON cs2.course_id = p_course_id
  WHERE  e.student_id      = p_student_id
    AND  e.status          = 'active'
    AND  cs1.day_of_week   = cs2.day_of_week
    AND  cs1.start_time    < cs2.end_time
    AND  cs1.end_time      > cs2.start_time
  LIMIT 1;

  IF v_clash_id IS NOT NULL THEN
    SELECT course_code INTO v_clash_code FROM courses WHERE id = v_clash_id;
    SET p_result            = 'CLASH_DETECTED';
    SET p_clash_course_code = v_clash_code;
    LEAVE enroll_student;
  END IF;

  INSERT INTO enrollments (student_id, course_id, status)
  VALUES (p_student_id, p_course_id, 'active')
  ON DUPLICATE KEY UPDATE status = 'active';

  SET p_result            = 'SUCCESS';
  SET p_clash_course_code = NULL;
END$$


-- Procedure 2: Payment + enrollment atomically
CREATE PROCEDURE process_payment_and_enroll(
  IN  p_student_id  INT,
  IN  p_course_id   INT,
  IN  p_txn_id      VARCHAR(30),
  IN  p_method      VARCHAR(20),
  IN  p_gateway_ref VARCHAR(100),
  OUT p_result      VARCHAR(50)
)
BEGIN
  DECLARE v_fee       DECIMAL(10,2) DEFAULT 0;
  DECLARE v_max_seats INT           DEFAULT 0;
  DECLARE v_enrolled  INT           DEFAULT 0;
  DECLARE v_pf        DECIMAL(10,2);
  DECLARE v_gst       DECIMAL(10,2);
  DECLARE v_total     DECIMAL(10,2);
  DECLARE v_eid       INT           DEFAULT 0;

  SELECT fee, max_seats INTO v_fee, v_max_seats FROM courses WHERE id = p_course_id;
  SELECT COUNT(*) INTO v_enrolled FROM enrollments WHERE course_id = p_course_id AND status = 'active';

  IF v_enrolled >= v_max_seats THEN
    SET p_result = 'SEATS_FULL';
    LEAVE process_payment_and_enroll;
  END IF;

  SET v_pf    = ROUND(v_fee * 0.02, 2);
  SET v_gst   = ROUND((v_fee + v_pf) * 0.18, 2);
  SET v_total = v_fee + v_pf + v_gst;

  INSERT INTO enrollments (student_id, course_id, status)
  VALUES (p_student_id, p_course_id, 'active')
  ON DUPLICATE KEY UPDATE status = 'active';

  SET v_eid = LAST_INSERT_ID();

  INSERT INTO payments
    (transaction_id, student_id, course_id, enrollment_id,
     amount_fee, platform_fee, gst_amount, total_amount,
     payment_method, payment_status, payment_gateway_ref)
  VALUES
    (p_txn_id, p_student_id, p_course_id, v_eid,
     v_fee, v_pf, v_gst, v_total,
     p_method, 'success', p_gateway_ref);

  SET p_result = 'SUCCESS';
END$$

DELIMITER ;

SELECT 'Stored procedures created successfully.' AS Status;
