<?php
// ============================================================
//  EduReg – api.php
//  Place this file exactly at:
//  C:\xampp\htdocs\smart-course-portal\backend\api.php
//
//  Test it by opening in your browser:
//  http://localhost/smart-course-portal/backend/api.php?action=test
// ============================================================

// Show ALL errors so you can debug easily
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Headers
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(204); exit; }

// ============================================================
//  ★ DATABASE SETTINGS — change only if needed
//  Default XAMPP settings work without any changes
// ============================================================
define('DB_HOST', 'localhost');
define('DB_NAME', 'edureg_db');
define('DB_USER', 'root');
define('DB_PASS', '');          // XAMPP default is empty — leave as is

// ============================================================
//  Helpers
// ============================================================
function db() {
    static $pdo = null;
    if ($pdo !== null) return $pdo;

    try {
        $pdo = new PDO(
            'mysql:host=' . DB_HOST . ';dbname=' . DB_NAME . ';charset=utf8mb4',
            DB_USER,
            DB_PASS,
            [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES   => false,
            ]
        );
    } catch (PDOException $e) {
        out([
            'success' => false,
            'error'   => 'Database connection failed',
            'detail'  => $e->getMessage(),
            'fix'     => [
                'step1' => 'Open XAMPP Control Panel and make sure MySQL is STARTED (green)',
                'step2' => 'Make sure you imported edureg_complete.sql in phpMyAdmin',
                'step3' => 'If you set a MySQL password, update DB_PASS in this file',
            ]
        ], 500);
    }
    return $pdo;
}

function out($data, $code = 200) {
    http_response_code($code);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit;
}

function body() {
    $raw = file_get_contents('php://input');
    return $raw ? (json_decode($raw, true) ?? []) : [];
}

function req($fields) {
    $b = body();
    foreach ($fields as $f) {
        if (empty($b[$f])) out(['success' => false, 'error' => "Missing required field: $f"], 400);
    }
    return $b;
}

// ============================================================
//  Router  —  uses ?action=xxx  (works in all XAMPP setups)
// ============================================================
$action = trim($_GET['action'] ?? '');

switch ($action) {

    // ----------------------------------------------------------
    //  HEALTH CHECKS
    // ----------------------------------------------------------

    case '':
    case 'test':
        // Just checks PHP is running — no DB needed
        out([
            'success' => true,
            'message' => 'EduReg API is running!',
            'php_version' => PHP_VERSION,
            'time'    => date('Y-m-d H:i:s'),
            'next'    => 'Try ?action=test_db to check database connection',
        ]);

    case 'test_db':
        // Checks DB connection and counts rows
        $db = db();
        $courses  = $db->query('SELECT COUNT(*) FROM courses')->fetchColumn();
        $students = $db->query('SELECT COUNT(*) FROM students')->fetchColumn();
        $depts    = $db->query('SELECT COUNT(*) FROM departments')->fetchColumn();
        out([
            'success'       => true,
            'message'       => 'Database connected successfully!',
            'db_name'       => DB_NAME,
            'courses'       => (int)$courses,
            'students'      => (int)$students,
            'departments'   => (int)$depts,
            'next'          => 'Database is ready. Set USE_API=true in your HTML files.',
        ]);

    // ----------------------------------------------------------
    //  STUDENT AUTH
    // ----------------------------------------------------------

    case 'student_login':
        $b    = body();
        $id   = trim($b['identifier'] ?? '');
        $pass = trim($b['password']   ?? '');

        if (!$id || !$pass) out(['success' => false, 'error' => 'identifier and password are required'], 400);

        $stmt = db()->prepare('
            SELECT s.*, d.name AS dept_name
            FROM   students s
            JOIN   departments d ON d.id = s.department_id
            WHERE  (s.student_id = ? OR s.email = ?)
              AND  s.is_active = 1
            LIMIT  1
        ');
        $stmt->execute([$id, $id]);
        $student = $stmt->fetch();

        if (!$student || !password_verify($pass, $student['password_hash'])) {
            out(['success' => false, 'error' => 'Wrong student ID or password'], 401);
        }

        unset($student['password_hash']);
        out(['success' => true, 'student' => $student]);

    // ----------------------------------------------------------
    //  ADMIN AUTH
    // ----------------------------------------------------------

    case 'admin_login':
        $b    = body();
        $id   = trim($b['username'] ?? $b['identifier'] ?? '');
        $pass = trim($b['password'] ?? '');

        if (!$id || !$pass) out(['success' => false, 'error' => 'username and password are required'], 400);

        $stmt = db()->prepare('
            SELECT * FROM admins
            WHERE  (username = ? OR email = ?)
              AND  is_active = 1
            LIMIT 1
        ');
        $stmt->execute([$id, $id]);
        $admin = $stmt->fetch();

        if (!$admin || !password_verify($pass, $admin['password_hash'])) {
            out(['success' => false, 'error' => 'Wrong admin username or password'], 401);
        }

        unset($admin['password_hash']);
        out(['success' => true, 'admin' => $admin]);

    // ----------------------------------------------------------
    //  STUDENT REGISTER
    // ----------------------------------------------------------

    case 'student_register':
        $b = req(['first_name','last_name','email','password','department_id','year_of_study','semester']);

        // Check duplicate email
        $chk = db()->prepare('SELECT id FROM students WHERE email = ? LIMIT 1');
        $chk->execute([$b['email']]);
        if ($chk->fetch()) out(['success' => false, 'error' => 'This email is already registered'], 409);

        // Build student ID e.g. STU240001CS1234
        $dept = db()->prepare('SELECT code FROM departments WHERE id = ? LIMIT 1');
        $dept->execute([$b['department_id']]);
        $dRow     = $dept->fetch();
        $code     = $dRow ? $dRow['code'] : 'XX';
        $sid      = 'STU' . date('y') . $b['year_of_study'] . $code . str_pad(rand(1,9999), 4, '0', STR_PAD_LEFT);

        $ins = db()->prepare('
            INSERT INTO students
              (student_id, first_name, last_name, email, password_hash,
               department_id, year_of_study, semester, date_of_birth, phone)
            VALUES (?,?,?,?,?,?,?,?,?,?)
        ');
        $ins->execute([
            $sid,
            $b['first_name'],
            $b['last_name'],
            $b['email'],
            password_hash($b['password'], PASSWORD_BCRYPT),
            $b['department_id'],
            $b['year_of_study'],
            $b['semester'],
            $b['date_of_birth'] ?? null,
            $b['phone']         ?? null,
        ]);

        out(['success' => true, 'student_id' => $sid, 'message' => 'Account created successfully']);

    // ----------------------------------------------------------
    //  GET ALL COURSES  (with seat status and schedule)
    // ----------------------------------------------------------

    case 'get_courses':
        $params = [];
        $where  = ['c.is_active = 1'];

        if (!empty($_GET['semester'])) { $where[] = 'c.semester = ?';       $params[] = $_GET['semester']; }
        if (!empty($_GET['dept_id']))  { $where[] = 'c.department_id = ?';  $params[] = $_GET['dept_id'];  }

        $sql = '
            SELECT
                c.id, c.course_code, c.title, c.instructor_name,
                c.credits, c.max_seats, c.fee, c.semester, c.academic_year,
                d.name AS dept_name,
                COUNT(e.id) AS enrolled_count,
                (c.max_seats - COUNT(e.id)) AS available_seats,
                ROUND(COUNT(e.id) / c.max_seats * 100, 1) AS fill_pct,
                CASE
                    WHEN COUNT(e.id) >= c.max_seats          THEN "full"
                    WHEN COUNT(e.id) >= c.max_seats * 0.80   THEN "limited"
                    ELSE "available"
                END AS seat_status,
                GROUP_CONCAT(
                    CONCAT(cs.day_of_week, ":",
                           TIME_FORMAT(cs.start_time, "%H:%i"), "-",
                           TIME_FORMAT(cs.end_time,   "%H:%i"))
                    ORDER BY cs.day_of_week SEPARATOR "|"
                ) AS schedule_raw
            FROM      courses c
            JOIN      departments d      ON d.id  = c.department_id
            LEFT JOIN enrollments e      ON e.course_id = c.id AND e.status = "active"
            LEFT JOIN course_schedules cs ON cs.course_id = c.id
            WHERE ' . implode(' AND ', $where) . '
            GROUP BY c.id, c.course_code, c.title, c.instructor_name,
                     c.credits, c.max_seats, c.fee, c.semester, c.academic_year, d.name
            ORDER BY c.course_code
        ';

        $stmt = db()->prepare($sql);
        $stmt->execute($params);
        $rows = $stmt->fetchAll();

        // Parse schedule string into array
        foreach ($rows as &$r) {
            $r['enrolled_count']  = (int)$r['enrolled_count'];
            $r['available_seats'] = (int)$r['available_seats'];
            $r['credits']         = (int)$r['credits'];
            $r['max_seats']       = (int)$r['max_seats'];
            $r['fee']             = (float)$r['fee'];
            $r['schedules']       = [];
            if (!empty($r['schedule_raw'])) {
                foreach (explode('|', $r['schedule_raw']) as $slot) {
                    [$day, $time] = explode(':', $slot, 2);
                    $r['schedules'][] = ['day' => $day, 'time' => $time];
                }
            }
            unset($r['schedule_raw']);
        }

        out(['success' => true, 'courses' => $rows]);

    // ----------------------------------------------------------
    //  ADD COURSE  (admin)
    // ----------------------------------------------------------

    case 'add_course':
        $b = req(['course_code','title','instructor_name','department_id','credits','max_seats','fee','semester']);

        $ins = db()->prepare('
            INSERT INTO courses
              (course_code, title, description, instructor_name, department_id,
               credits, max_seats, fee, semester, academic_year)
            VALUES (?,?,?,?,?,?,?,?,?,?)
        ');
        $ins->execute([
            strtoupper($b['course_code']),
            $b['title'],
            $b['description']   ?? '',
            $b['instructor_name'],
            $b['department_id'],
            $b['credits'],
            $b['max_seats'],
            $b['fee'],
            $b['semester'],
            $b['academic_year'] ?? date('Y') . '-' . (date('Y') + 1),
        ]);
        $cid = (int)db()->lastInsertId();

        // Insert schedules if provided
        if (!empty($b['schedules'])) {
            $si = db()->prepare('
                INSERT INTO course_schedules (course_id, day_of_week, start_time, end_time, room)
                VALUES (?,?,?,?,?)
            ');
            foreach ($b['schedules'] as $s) {
                $si->execute([$cid, $s['day'], $s['start_time'], $s['end_time'], $s['room'] ?? 'TBD']);
            }
        }

        out(['success' => true, 'course_id' => $cid, 'message' => 'Course added']);

    // ----------------------------------------------------------
    //  UPDATE COURSE  (admin)
    // ----------------------------------------------------------

    case 'update_course':
        $b  = body();
        $id = $b['id'] ?? $_GET['id'] ?? null;
        if (!$id) out(['success' => false, 'error' => 'id is required'], 400);

        $allowed = ['title','instructor_name','credits','max_seats','fee','semester','is_active'];
        $sets = []; $vals = [];
        foreach ($allowed as $f) {
            if (isset($b[$f])) { $sets[] = "$f = ?"; $vals[] = $b[$f]; }
        }
        if (empty($sets)) out(['success' => false, 'error' => 'No fields to update'], 400);

        $vals[] = $id;
        db()->prepare('UPDATE courses SET ' . implode(', ', $sets) . ' WHERE id = ?')->execute($vals);
        out(['success' => true, 'message' => 'Course updated']);

    // ----------------------------------------------------------
    //  DELETE COURSE  (admin — soft delete)
    // ----------------------------------------------------------

    case 'delete_course':
        $id = $_GET['id'] ?? body()['id'] ?? null;
        if (!$id) out(['success' => false, 'error' => 'id is required'], 400);
        db()->prepare('UPDATE courses SET is_active = 0 WHERE id = ?')->execute([$id]);
        out(['success' => true, 'message' => 'Course deleted']);

    // ----------------------------------------------------------
    //  CHECK CLASH  (before paying)
    // ----------------------------------------------------------

    case 'check_clash':
        $b   = body();
        $sid = $b['student_id'] ?? null;
        $cid = $b['course_id']  ?? null;
        if (!$sid || !$cid) out(['success' => false, 'error' => 'student_id and course_id required'], 400);

        $clash = db()->prepare('
            SELECT c2.course_code, c2.title
            FROM   enrollments e
            JOIN   course_schedules cs1 ON cs1.course_id = e.course_id
            JOIN   course_schedules cs2 ON cs2.course_id = ?
            JOIN   courses c2           ON c2.id         = e.course_id
            WHERE  e.student_id    = ?
              AND  e.status        = "active"
              AND  cs1.day_of_week = cs2.day_of_week
              AND  cs1.start_time  < cs2.end_time
              AND  cs1.end_time    > cs2.start_time
            LIMIT 1
        ');
        $clash->execute([$cid, $sid]);
        $row = $clash->fetch();

        if ($row) {
            out(['success' => true, 'clash' => true,  'clash_with' => $row]);
        } else {
            out(['success' => true, 'clash' => false]);
        }

    // ----------------------------------------------------------
    //  PAY AND ENROLL  (main enrollment action)
    // ----------------------------------------------------------

    case 'pay_and_enroll':
        $b   = body();
        $sid = $b['student_id']  ?? null;
        $cid = $b['course_id']   ?? null;
        $txn = $b['txn_id']      ?? null;
        $mth = $b['method']      ?? 'card';
        $ref = $b['gateway_ref'] ?? '';

        if (!$sid || !$cid || !$txn) {
            out(['success' => false, 'error' => 'student_id, course_id and txn_id are required'], 400);
        }

        // Get course fee + seats
        $cRow = db()->prepare('SELECT fee, max_seats, title FROM courses WHERE id = ? AND is_active = 1 LIMIT 1');
        $cRow->execute([$cid]);
        $course = $cRow->fetch();
        if (!$course) out(['success' => false, 'error' => 'Course not found'], 404);

        // Check seats
        $cnt = db()->prepare('SELECT COUNT(*) FROM enrollments WHERE course_id = ? AND status = "active"');
        $cnt->execute([$cid]);
        if ((int)$cnt->fetchColumn() >= (int)$course['max_seats']) {
            out(['success' => false, 'error' => 'Sorry, this course is now full']);
        }

        // Calculate charges
        $fee   = (float)$course['fee'];
        $pf    = round($fee * 0.02, 2);
        $gst   = round(($fee + $pf) * 0.18, 2);
        $total = round($fee + $pf + $gst, 2);

        // Save enrollment
        db()->prepare('
            INSERT INTO enrollments (student_id, course_id, status)
            VALUES (?, ?, "active")
            ON DUPLICATE KEY UPDATE status = "active"
        ')->execute([$sid, $cid]);

        $eid = (int)db()->lastInsertId();

        // Save payment record
        db()->prepare('
            INSERT INTO payments
              (transaction_id, student_id, course_id, enrollment_id,
               amount_fee, platform_fee, gst_amount, total_amount,
               payment_method, payment_status, payment_gateway_ref)
            VALUES (?,?,?,?,?,?,?,?,?,"success",?)
        ')->execute([$txn, $sid, $cid, $eid, $fee, $pf, $gst, $total, $mth, $ref]);

        out([
            'success' => true,
            'message' => 'Payment recorded and enrolled successfully',
            'receipt' => [
                'txn_id'       => $txn,
                'course'       => $course['title'],
                'method'       => $mth,
                'fee'          => $fee,
                'platform_fee' => $pf,
                'gst'          => $gst,
                'total'        => $total,
                'paid_at'      => date('Y-m-d H:i:s'),
            ],
        ]);

    // ----------------------------------------------------------
    //  DROP COURSE
    // ----------------------------------------------------------

    case 'drop_course':
        $b = req(['student_id','course_id']);
        db()->prepare('
            UPDATE enrollments SET status = "dropped"
            WHERE  student_id = ? AND course_id = ?
        ')->execute([$b['student_id'], $b['course_id']]);
        out(['success' => true, 'message' => 'Course dropped successfully']);

    // ----------------------------------------------------------
    //  MY COURSES  (student's enrolled courses)
    // ----------------------------------------------------------

    case 'my_courses':
        $sid = $_GET['student_id'] ?? null;
        if (!$sid) out(['success' => false, 'error' => 'student_id is required'], 400);

        $stmt = db()->prepare('
            SELECT c.id, c.course_code, c.title, c.instructor_name, c.credits, c.fee,
                   d.name AS dept_name, e.enrolled_at, e.status,
                   GROUP_CONCAT(
                       CONCAT(cs.day_of_week, " ",
                              TIME_FORMAT(cs.start_time, "%H:%i"), "-",
                              TIME_FORMAT(cs.end_time,   "%H:%i"))
                       SEPARATOR ", "
                   ) AS schedule
            FROM   enrollments e
            JOIN   courses c              ON c.id = e.course_id
            JOIN   departments d          ON d.id = c.department_id
            LEFT JOIN course_schedules cs ON cs.course_id = c.id
            WHERE  e.student_id = ? AND e.status = "active"
            GROUP  BY c.id, d.name, e.enrolled_at, e.status
        ');
        $stmt->execute([$sid]);
        out(['success' => true, 'courses' => $stmt->fetchAll()]);

    // ----------------------------------------------------------
    //  MY PAYMENTS  (student's payment history)
    // ----------------------------------------------------------

    case 'my_payments':
        $sid = $_GET['student_id'] ?? null;
        if (!$sid) out(['success' => false, 'error' => 'student_id is required'], 400);

        $stmt = db()->prepare('
            SELECT p.transaction_id, p.amount_fee, p.platform_fee,
                   p.gst_amount, p.total_amount, p.payment_method,
                   p.payment_status, p.paid_at,
                   c.course_code, c.title AS course_title
            FROM   payments p
            JOIN   courses c ON c.id = p.course_id
            WHERE  p.student_id = ?
            ORDER  BY p.paid_at DESC
        ');
        $stmt->execute([$sid]);
        out(['success' => true, 'payments' => $stmt->fetchAll()]);

    // ----------------------------------------------------------
    //  ADMIN STATS
    // ----------------------------------------------------------

    case 'admin_stats':
        $db = db();
        out([
            'success'           => true,
            'total_courses'     => (int)$db->query('SELECT COUNT(*) FROM courses    WHERE is_active = 1')->fetchColumn(),
            'total_students'    => (int)$db->query('SELECT COUNT(*) FROM students   WHERE is_active = 1')->fetchColumn(),
            'total_enrollments' => (int)$db->query('SELECT COUNT(*) FROM enrollments WHERE status = "active"')->fetchColumn(),
            'total_payments'    => (int)$db->query('SELECT COUNT(*) FROM payments   WHERE payment_status = "success"')->fetchColumn(),
            'total_revenue'     => (float)$db->query('SELECT COALESCE(SUM(total_amount),0) FROM payments WHERE payment_status = "success"')->fetchColumn(),
            'full_courses'      => (int)$db->query('SELECT COUNT(*) FROM course_seat_status WHERE seat_status = "full"')->fetchColumn(),
            'avg_fill_rate'     => (float)$db->query('SELECT ROUND(AVG(fill_percentage),1) FROM course_seat_status')->fetchColumn(),
        ]);

    // ----------------------------------------------------------
    //  ALL STUDENTS  (admin)
    // ----------------------------------------------------------

    case 'all_students':
        $rows = db()->query('
            SELECT s.student_id, s.first_name, s.last_name, s.email,
                   d.name AS department, s.year_of_study, s.semester, s.created_at,
                   (SELECT COUNT(*) FROM enrollments e
                    WHERE e.student_id = s.id AND e.status = "active") AS enrolled_courses,
                   (SELECT COALESCE(SUM(total_amount),0) FROM payments p
                    WHERE p.student_id = s.id AND p.payment_status = "success") AS total_paid
            FROM  students s
            JOIN  departments d ON d.id = s.department_id
            WHERE s.is_active = 1
            ORDER BY s.created_at DESC
            LIMIT 200
        ')->fetchAll();
        out(['success' => true, 'students' => $rows]);

    // ----------------------------------------------------------
    //  ALL ENROLLMENTS  (admin)
    // ----------------------------------------------------------

    case 'all_enrollments':
        $rows = db()->query('
            SELECT e.id, e.enrolled_at, e.status,
                   s.student_id, s.first_name, s.last_name,
                   c.course_code, c.title AS course_title,
                   p.transaction_id, p.total_amount, p.payment_method
            FROM   enrollments e
            JOIN   students s ON s.id = e.student_id
            JOIN   courses  c ON c.id = e.course_id
            LEFT JOIN payments p ON p.enrollment_id = e.id
            ORDER  BY e.enrolled_at DESC
            LIMIT  500
        ')->fetchAll();
        out(['success' => true, 'enrollments' => $rows]);

    // ----------------------------------------------------------
    //  ALL DEPARTMENTS  (for dropdowns)
    // ----------------------------------------------------------

    case 'get_departments':
        $rows = db()->query('SELECT * FROM departments ORDER BY name')->fetchAll();
        out(['success' => true, 'departments' => $rows]);

    // ----------------------------------------------------------
    //  DEFAULT — unknown action
    // ----------------------------------------------------------

    default:
        out([
            'success' => false,
            'error'   => "Unknown action: \"$action\"",
            'tip'     => 'Start with ?action=test then ?action=test_db',
            'all_actions' => [
                'test', 'test_db',
                'student_login', 'admin_login', 'student_register',
                'get_courses', 'add_course', 'update_course', 'delete_course',
                'check_clash', 'pay_and_enroll', 'drop_course',
                'my_courses', 'my_payments',
                'admin_stats', 'all_students', 'all_enrollments', 'get_departments',
            ],
        ], 404);
}
?>
