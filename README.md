# University Management System — Course Project (CSE 216)

A course/registration management system built with **Node.js + Express + Oracle 19c**,
using raw SQL (no ORM) and JWT-based authentication with role-based authorization.

## 1. Architecture

```
Browser (public/) → server.js (Express) → routes/*.js → controllers/*.js → config/db.js → Oracle DB
                                              ↑
                                   middleware/auth.js (JWT verify + role check)
```

- **`server.js`** — app entry point; mounts routes, starts the Oracle connection pool.
- **`config/db.js`** — connection pool + `execute()` / `withTransaction()` helpers. All
  queries use bind variables (`:name`) — never string concatenation.
- **`middleware/auth.js`** — `authenticateToken` (verifies the JWT, rejects revoked/expired
  tokens) and `requireRole(...roles)` (blocks a route unless the user's role matches).
- **`controllers/`** — one file per entity; raw SQL queries live here.
- **`routes/`** — maps HTTP method + path → controller function, with role guards applied.
- **`public/`** — plain HTML/CSS/JS frontend (`login.html` for auth, `index.html` for the
  authenticated dashboard).

## 2. Database

- `schema.sql` — DDL for all 20 tables (PERSON/STUDENT/FACULTY/ADMIN isA hierarchy,
  COURSE, COURSE_CLASS, REGISTRATION, EXAM, etc.), with PK/FK/UNIQUE/CHECK constraints
  and `ON DELETE CASCADE` / `SET NULL` applied per relationship semantics.
- `dummy_data.sql` — idempotent seed data (safe to re-run; looks up IDs by natural key
  instead of hardcoding them, so it never breaks from identity-sequence drift). It loads
  **7 departments, 2 admins, 22 faculty, 63 students, 90 courses, 225 classes and 330
  registrations** (plus exams, payments, scholarships, advisors and notices).
  The "current semester" in the seed data is **Jul–Dec 2026**: students hold approved (a few
  pending/rejected) registrations in their own level-term for that period, and their earlier
  level-terms sit in Jan–Jun 2026 / Jul–Dec 2025 classes with grades, so CGPA has real data.

### Login accounts (from `dummy_data.sql`)

Everyone with the same role shares the same demo password. **Every account is listed in
[`LOGIN_INFO.md`](LOGIN_INFO.md).** A few to start with:

| Email | Password | Role |
|---|---|---|
| admin@example.com | admin123 | admin (super) |
| registrar@example.com | admin123 | admin |
| kamrul.hasan@example.com | faculty123 | faculty · CSE |
| farzana.rahman@example.com | faculty123 | faculty · EEE |
| rafiul.student@example.com | student123 | student · CSE · L3T1 |
| nusrat.student@example.com | student123 | student · CSE · L3T1 |
| tanvir.student@example.com | student123 | student · EEE · L2T2 |
| ayesha.siddika@student.example.com | student123 | student · CSE · L1T1 |

Departments: CSE, EEE, Business & Information Systems, Civil, Mechanical, Chemical
Engineering, Mathematics.

## 3. Authentication

- **Register** (`POST /api/auth/register`) — creates a `PERSON` row, a role-specific row
  (`STUDENT`/`FACULTY`/`ADMIN`), and a `USER_ACCOUNT` row, all inside one transaction
  (`withTransaction`) so a failure rolls back everything instead of leaving a half-created
  user. The logic lives in `utils/accounts.js` (`createUserAccount`) and is shared with the
  admin's *Add Student* / *Add Faculty* forms, so nobody can be created without a login.
- **Login** (`POST /api/auth/login`) — looks up the user by email, compares the password
  with `bcrypt.compare()`, and returns a signed JWT. The role in the token comes from the
  database — it is never trusted from the client.
- **Logout** (`POST /api/auth/logout`, requires a valid token) — every token carries a
  unique `jti`; logout adds that `jti` to an in-memory revoked-token set, so the token
  cannot be reused afterwards even though it hasn't technically expired yet. (This set is
  in-memory, so it resets on server restart — acceptable for this project's scope; a
  production system would back it with a DB table or Redis.)
- **Change password** (`POST /api/auth/change-password`, any logged-in user) — needs the
  current password and a new one (min 6 characters, different from the old one). The token
  used for the request is revoked afterwards, so the person logs in again with the new password.
  The sidebar has a *Change password* button for it.
- Passwords are hashed with **bcrypt** (10 salt rounds) — never stored in plain text.

### Adding people (admin) and passwords

When an admin adds a **student** or **faculty member** (Students / Faculty tab → *Add New*), the
form has an **Initial password** field. The admin types it; the server hashes it and creates the
`PERSON`, role row and `USER_ACCOUNT` together, so the person can log in immediately with their
email and that password, then choose their own with *Change password*. The initial password is
required (min 6 characters). Emails are stored lower-case, so `Ali@x.com` and `ali@x.com` cannot
become two people.

Students can also sign themselves up on the login page and choose their own password there.
Admin accounts are created with `POST /api/auth/register` + an admin Bearer token (there is no
admin form for it).

## 4. Authorization (role + ownership)

Two layers of enforcement:

1. **Role-based** (`requireRole` middleware, applied per route) — e.g. only `admin` can
   create/edit/delete students, faculty, courses, and classes.
2. **Object-level ownership** (checked inside the controller, since it depends on the
   specific record being accessed) — e.g. a student can view/update only their *own*
   student record and their *own* registrations; changing the `:id` in the URL to someone
   else's is rejected with `403`, even though the student is legitimately logged in.

Both layers are enforced **server-side**. The frontend also hides menu items and buttons
the current role can't use, but that's presentation only — every protected endpoint was
verified directly with `curl`/PowerShell (bypassing the UI) to confirm it still rejects
disallowed requests.

## 5. API Reference

All endpoints except `/api/auth/*`, `GET /api/departments`, and `GET /api/health` require
an `Authorization: Bearer <token>` header.

| Method | Path | Who can call it | Notes |
|---|---|---|---|
| POST | /api/auth/register | anyone | creates account + returns token |
| POST | /api/auth/login | anyone | returns token |
| POST | /api/auth/logout | any logged-in user | revokes the current token |
| POST | /api/auth/change-password | any logged-in user | `{current_password, new_password}`; changes your own password and revokes the token |
| GET | /api/departments | anyone | public — needed by the sign-up form |
| POST | /api/departments | admin | |
| GET | /api/students | admin, faculty | full directory |
| GET | /api/students/:id | admin, faculty, or the student themself | ownership-checked |
| POST | /api/students | admin | body includes `password` (initial password); creates the login too |
| PUT | /api/students/:id | admin, or the student themself | ownership-checked |
| DELETE | /api/students/:id | admin | |
| GET | /api/faculty | any logged-in user | |
| GET | /api/faculty/:id | any logged-in user | |
| POST /PUT /DELETE | /api/faculty(/:id) | admin | `POST` body includes `password`; creates the login too |
| GET | /api/courses(/:id) | any logged-in user | |
| POST /PUT /DELETE | /api/courses(/:id) | admin | |
| GET | /api/classes(/:id) | any logged-in user | |
| POST /PUT /DELETE | /api/classes(/:id) | admin | body needs `academic_year` **and** `offering_period` (`JAN-JUN` or `JUL-DEC`) |
| GET | /api/registrations | admin, faculty | every registration; optional `?status=PENDING\|APPROVED\|REJECTED` (admin approval queue) |
| GET | /api/registrations/:id | admin, faculty, or the owning student | ownership-checked |
| GET | /api/registrations/student/:studentId | admin, faculty, or that student | ownership-checked |
| GET | /api/registrations/available/:studentId | admin, faculty, or that student | this semester's classes of **any department** that are offered in the student's own level-term, each with its department, seats left and the student's existing request status |
| POST | /api/registrations | student (self only), admin (anyone) | calls `sp_register_student_course`. A **student's** request is created `PENDING`; an admin registering someone creates it `APPROVED` |
| PUT | /api/registrations/:id/approve | admin | calls `sp_decide_registration`; re-checks seats |
| PUT | /api/registrations/:id/reject | admin | calls `sp_decide_registration` |
| PUT | /api/registrations/:id | faculty, admin | assigns a grade (approved registrations only); fires `trg_grade_audit` |
| DELETE | /api/registrations/:id | admin, or the owning student | cancel a pending request / drop a class; ownership-checked |
| GET | /api/students/:id/cgpa | admin, faculty, or that student | ownership-checked; calls `fn_calculate_student_cgpa` |
| GET | /api/reports/course-enrollment | admin, faculty | complex query (JOIN + aggregation) |
| GET | /api/reports/faculty-load | admin, faculty | complex query (JOIN + aggregation) |
| GET | /api/reports/department-students | admin, faculty | complex query (JOIN + aggregation) |
| GET | /api/reports/grade-audit-log | admin | shows rows written by `trg_grade_audit` |
| GET | /api/health | anyone | DB connectivity check |

Status codes used: `200` (ok), `201` (created), `400` (validation), `401` (not logged in /
invalid session), `403` (logged in but not permitted), `404` (not found), `409` (conflict,
e.g. duplicate email or double registration), `500` (server error).

## 6. PL/SQL extensions (triggers, functions, procedures)

Defined in `schema.sql`, section 5:

- **`trg_grade_audit`** (trigger) — fires automatically on `UPDATE` or `DELETE` of `REGISTRATION`. Logs the old/new grade to `GRADE_AUDIT_LOG` whenever a grade changes, and logs a `DROP` entry whenever a registration is deleted. Fires from the app with no extra code needed, since `updateRegistrationGrade`/`deleteRegistration` do plain `UPDATE`/`DELETE` on the table. View the results at `GET /api/reports/grade-audit-log` (admin only).
- **`fn_calculate_student_cgpa`** (function) — computes a student's CGPA from their graded registrations. Called from `GET /api/students/:id/cgpa` (`studentController.js`), and shown on a student's own dashboard.
- **`sp_register_student_course`** (procedure) — handles a registration *request*. Rejects the request unless the course is offered in the student's own `level_term` (any department is fine — a CSE student can take a Mathematics course of that level-term), the student has not already requested the class or held the same course twice in one semester, they are under the per-semester course limit (`c_max_courses`, default 6 — edit the constant in `schema.sql`; a semester = one `academic_year` + one `offering_period`), and seats remain (pending + approved requests hold a seat). Inserts the row as `PENDING` (or `APPROVED` when an admin registers someone directly). A previously `REJECTED` request can be re-requested.
- **`sp_decide_registration`** (procedure) — admin approve/reject of a `PENDING` registration. Approving re-checks capacity against `APPROVED` enrollments, and stamps `approved_by` / `decided_at`.

### Registration workflow

1. Admin defines which courses belong to each level-term (`COURSE.level_term`) and schedules them as classes.
2. A student sees, and can request, only classes whose course `level_term` equals their own `STUDENT.level_term` **and** whose course belongs to their own department. This is enforced in the database procedure, not just the UI.
3. The request is `PENDING` — the student is **not** enrolled yet, cannot be graded, and it does not count toward CGPA or the enrollment report.
4. An admin approves or rejects it from the Registrations tab. Only `APPROVED` registrations are enrollments.
5. A student's level-term/department/session can only be changed by an admin (otherwise a student could edit their level-term to unlock other courses).

## 7. Complex queries (multi-table JOIN + aggregation)

Exposed under `GET /api/reports/*` (`reportController.js`), visible in the frontend's "Reports" tab (admin/faculty only):

- `course-enrollment` — approved enrollment count per course (`COURSE` ⋈ `COURSE_CLASS` ⋈ `REGISTRATION`, `COUNT`/`GROUP BY`)
- `faculty-load` — classes taught per faculty member (`FACULTY` ⋈ `PERSON` ⋈ `COURSE_CLASS`, `COUNT`/`GROUP BY`)
- `department-students` — student count per department (`DEPARTMENT` ⋈ `STUDENT`, `COUNT`/`GROUP BY`)

### Departments, level-terms and class rules

- **Departments** — admins add, rename and delete them from the *Departments* tab (`POST/PUT/DELETE /api/departments`). A department can only be deleted once it has no students, faculty or courses.
- **Semesters / when a class ran** — the system is **bi-semester**: every level has two semesters, so the only "term" concept for students and courses is the level-term (`COURSE.level_term`, `STUDENT.level_term`). There is no separate `TERM` table. A class records *when it ran* with two columns: `COURSE_CLASS.academic_year` (e.g. `2026`) **and** `COURSE_CLASS.offering_period` (`JAN-JUN` or `JUL-DEC`). The year alone is not enough: one batch can take CSE301 in Jan–Jun 2026 and the next batch takes the very same course in Jul–Dec 2026. Those are two different classes (different `class_id`, rosters and grades). A semester therefore means *year + period*, and that is what the per-semester course limit, the enrollment report and every class/registration dropdown use. The same course can also run as several sections in one period, but only once per faculty member (`uq_class_offering`). The class form asks for both the year and the period. Payments and scholarships record `academic_year` + `level_term`.
- **Level-term format** — always `LiTj` (Level i, Semester j): `L1T1` … `L4T2`. The API accepts `3-1`, `l3t1`, etc. and stores `L3T1` (`utils/levelTerm.js`); the database has CHECK constraints; the UI uses dropdowns.
- **Courses view** — filter by department / level-term, search by code or title, and sort by department (grouped), level-term (grouped), course code or credit.
- **Faculty ↔ course department** — a class can only be created with a faculty member from the course's own department (`courseClassController.js` + trigger `trg_class_dept_match`). The class form picks the course first, then lists only that department's faculty. A course or faculty member also can't be moved to another department while it would break this rule.

### Deleting records

Deleting a parent removes its dependents (`ON DELETE CASCADE`): a **course** removes its classes (and their registrations/exams) and prerequisite links; a **faculty** member removes the classes they teach and advisor history; a **student** removes their login and registrations; a **class** removes its registrations and exams. The UI's confirm dialog says what will go with it.

## 8. Setup

```powershell
npm install
# create the schema (drops & recreates all tables) and load sample data
sqlplus <db_user>@//localhost:1521/ORCLPDB "@schema.sql"
sqlplus <db_user>@//localhost:1521/ORCLPDB "@dummy_data.sql"
npm start
```

Then open `http://localhost:3000/login.html` and sign in with one of the accounts above.

> `schema.sql` drops and recreates every table, so re-run it (then `dummy_data.sql`) after pulling these changes: `COURSE_CLASS` gained the `offering_period` column.

Environment variables (`.env`, **never commit this file** — see `.gitignore`):

```
PORT=3000
DB_USER=...
DB_PASSWORD=...
DB_CONNECT_STRING=localhost:1521/ORCLPDB
JWT_SECRET=...
```

## 9. Known limitations / possible future work

- The logout token-revocation list is in-memory only (resets on server restart).
- No refresh-token flow — a token simply expires after 2 hours and the user must log in
  again.
- Admin-created accounts do not currently get an email/notification, and the person is not forced to change the initial password on first login (they can, via *Change password*).
- There is no "forgot password" / admin password-reset flow yet.
- The system does not decide which offering is the "current" one: a student can request any class of their level-term (any department), including one from a past period (the dropdown shows year + period so it is clear which one is picked).

## Security notes
- **Public sign-up only creates student accounts.** Faculty/admin accounts can only be created by a logged-in admin (`POST /api/auth/register` with an admin Bearer token) or via `dummy_data.sql`.
- `JWT_SECRET` is **required** (min 16 chars) — the server refuses to start without it. Copy `.env.example` to `.env` and fill it in.
- Grades are validated (`A+ … D, F`); faculty can only grade classes they teach.
- All database values are HTML-escaped in the frontend (`esc()`), and raw database errors are logged server-side, not sent to clients.
- Demo accounts in `dummy_data.sql` are for development only.


## Grades — who assigns them and how

- **Faculty** grade the students of the classes *they teach*: Registrations tab → the **Grade**
  dropdown on an *approved* registration (`PUT /api/registrations/:id`). The server rejects grading
  a class taught by someone else.
- **Admins** can grade any approved registration the same way.
- **Students** cannot grade; they only see the result. Pending/rejected registrations cannot be graded.
- Grades: A+, A, A-, B+, B, B-, C+, C, D, F. They feed `fn_calculate_student_cgpa` (the student's CGPA on the dashboard), and every change is written to the grade audit log by a trigger.

## Upgrading an existing database

`migrations/001_cross_department_registration.sql` — run once. It replaces `sp_register_student_course`
so students can register for other departments' courses in their own level-term.


## Transaction control

Every write goes through an explicit transaction that COMMITs on success and ROLLBACKs on any error:
- `withTransaction(fn)` in `config/db.js` — for workflows that touch several tables (create account, update profile, update student/faculty).
- `executeTx(sql, binds)` in `config/db.js` — a single INSERT / UPDATE / DELETE (or a PL/SQL call that does DML), wrapped the same way.
- `execute(sql, binds)` is used for read-only SELECTs only.
