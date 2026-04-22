# EduReg – Smart Course Registration Portal

A complete, production-ready web portal for smart academic course registration with clash detection, seat availability tracking, and separate student/admin interfaces.

---

## 📁 Project Structure

```
smart-course-portal/
├── index.html              ← Landing page (home)
├── student-login.html      ← Student login page
├── admin-login.html        ← Admin login page
├── register.html           ← Student registration/signup
├── courses.html            ← Course catalog (Coursera-style browse)
├── dashboard.html          ← Student dashboard + timetable
├── admin-dashboard.html    ← Admin panel (manage courses, stats)
├── database/
│   └── schema.sql          ← Full MySQL schema + sample data
└── backend/
    └── api.php             ← PHP REST API for MySQL connection
```

---

## 🚀 Setup Instructions

### Option A: Run Frontend Only (Demo Mode)
Just open `index.html` in a browser. All pages work with sample data stored in `sessionStorage`. No server needed.

**Demo Credentials:**
| Role    | Username / ID       | Password    |
|---------|---------------------|-------------|
| Student | `STU2024001`        | `student123`|
| Student | `john@college.edu`  | `student123`|
| Admin   | `admin`             | `admin123`  |
| Admin   | `registrar`         | `reg123`    |

---

### Option B: Full Stack with MySQL + PHP

#### Step 1 — Set Up MySQL Database
```sql
-- Open MySQL console or phpMyAdmin
mysql -u root -p
source /path/to/database/schema.sql
```
This creates:
- `edureg_db` database
- All tables (students, admins, courses, enrollments, schedules)
- Sample course data with schedules
- Stored procedure for clash detection
- Seat availability view

#### Step 2 — Configure PHP Backend
Edit `backend/api.php`, update lines 18–21:
```php
define('DB_HOST', 'localhost');
define('DB_NAME', 'edureg_db');
define('DB_USER', 'your_mysql_username');
define('DB_PASS', 'your_mysql_password');
```

#### Step 3 — Run with a PHP Server
```bash
# Option 1: PHP built-in server
cd smart-course-portal
php -S localhost:8000

# Option 2: XAMPP / WAMP
# Copy folder to htdocs/www and visit http://localhost/smart-course-portal

# Option 3: Apache with mod_rewrite
# Upload to public_html or virtual host
```

#### Step 4 — Connect Frontend to Backend
In each HTML file, update the API base URL at the top of the `<script>` section:
```javascript
const API_BASE = 'http://localhost:8000/backend/api.php';
```
Then replace the `setTimeout` mock calls with:
```javascript
// Example: Student login
const res = await fetch(`${API_BASE}/auth/student/login`, {
  method: 'POST',
  headers: {'Content-Type': 'application/json'},
  body: JSON.stringify({ identifier: studentId, password: pass })
});
const data = await res.json();
```

---

## ✨ Features

### 🎓 Student Portal
- Coursera-style course catalog with filters (department, day, credits, availability)
- Real-time seat availability with color-coded indicators (🟢 Available / 🟡 Limited / 🔴 Full)
- **Instant clash detection** — warns when two courses overlap in time
- Visual weekly timetable (populated from registered courses)
- Drop courses, view credits total, standing

### ⚙️ Admin Dashboard
- View all courses with enrollment stats in a sortable table
- Add / Edit / Delete courses with a modal form
- Overview stats: total courses, students, full courses, fill rate
- Sidebar with conflict reports, analytics navigation

### 🗄️ Database
- Normalized MySQL schema (courses, schedules, students, enrollments, departments)
- Stored procedure `enroll_student()` handles clash detection at DB level
- `course_seat_status` view for fast seat queries
- Foreign key constraints and ON DELETE CASCADE

---

## 🔌 API Endpoints (PHP)

| Method | Endpoint                        | Description                    |
|--------|---------------------------------|--------------------------------|
| POST   | `/auth/student/login`           | Student login                  |
| POST   | `/auth/admin/login`             | Admin login                    |
| POST   | `/auth/student/register`        | New student registration       |
| GET    | `/courses`                      | Get all courses (with seats)   |
| POST   | `/courses`                      | Add new course (admin)         |
| PUT    | `/courses`                      | Update course (admin)          |
| DELETE | `/courses?id=X`                 | Delete course (admin)          |
| POST   | `/enrollments/register`         | Register + clash detection     |
| POST   | `/enrollments/drop`             | Drop a course                  |
| GET    | `/enrollments/student?id=X`     | Get student's courses          |
| GET    | `/admin/stats`                  | Dashboard statistics           |
| GET    | `/admin/students`               | List all students              |

---

## 🛠️ Tech Stack

| Layer     | Technology              |
|-----------|-------------------------|
| Frontend  | HTML5, CSS3, JavaScript |
| Backend   | PHP 7.4+ (REST API)     |
| Database  | MySQL 5.7+              |
| Auth      | Session + bcrypt hashes |
| Fonts     | Google Fonts (Syne + DM Sans) |

---

## 📸 Pages Overview

1. **`index.html`** — Hero landing with role selection cards
2. **`student-login.html`** — Split-panel login with feature highlights
3. **`admin-login.html`** — Dark admin portal with live stats preview
4. **`register.html`** — Full student registration with auto-ID generation
5. **`courses.html`** — Coursera-style catalog with sidebar filters + clash detection on registration
6. **`dashboard.html`** — Sidebar layout with timetable grid + registered courses list
7. **`admin-dashboard.html`** — Full admin panel with course management table + add/edit modal
