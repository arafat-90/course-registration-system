
SET DEFINE OFF;


BEGIN
    FOR t IN (
        SELECT table_name FROM user_tables
        WHERE table_name IN (
            'GRADE_AUDIT_LOG',
            'DEPARTMENT_MANAGEMENT','ADVISOR_HISTORY','PAYMENT','STUDENT_SCHOLARSHIP',
            'SCHOLARSHIP','NOTICE','EXAM_RESULT','EXAM','REGISTRATION','COURSE_CLASS',
            'ROUTINE','ROOM','COURSE_PREREQUISITE','COURSE','TERM','ADMIN','FACULTY',
            'STUDENT','DEPARTMENT','USER_ACCOUNT','PERSONAL_INFO','PERSON'
        )
    ) LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS';
    END LOOP;
END;
/



-- ---------- PERSON (root of the isA hierarchy) ----------
CREATE TABLE PERSON (
    person_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        VARCHAR2(100) NOT NULL,
    email       VARCHAR2(150) NOT NULL UNIQUE
);

-- ---------- PERSONAL_INFO (1:1 HAS_INFO) ----------
CREATE TABLE PERSONAL_INFO (
    personal_info_id  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    contact           VARCHAR2(20),
    blood_group       VARCHAR2(10),
    permanent_address CLOB,
    emergency_contact VARCHAR2(50),
    photo_url         VARCHAR2(255),
    person_id         NUMBER NOT NULL UNIQUE,
    CONSTRAINT fk_info_person FOREIGN KEY (person_id) REFERENCES PERSON(person_id) ON DELETE CASCADE
);

-- ---------- USER_ACCOUNT (1:1 HAS_LOGIN) ----------
CREATE TABLE USER_ACCOUNT (
    user_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    password_hash VARCHAR2(255) NOT NULL,
    role          VARCHAR2(20) NOT NULL CHECK (role IN ('student','faculty','admin')),
    person_id     NUMBER NOT NULL UNIQUE,
    CONSTRAINT fk_account_person FOREIGN KEY (person_id) REFERENCES PERSON(person_id) ON DELETE CASCADE
);

-- ---------- DEPARTMENT ----------
CREATE TABLE DEPARTMENT (
    dept_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dept_name VARCHAR2(100) NOT NULL UNIQUE
);

-- ---------- STUDENT (isA PERSON) ----------
-- level_term is always stored as LiTj: L1T1 ... L4T2 (Level i, Semester j). Two
-- semesters per level (bi-semester system), so j is only ever 1 or 2.
CREATE TABLE STUDENT (
    student_id      NUMBER PRIMARY KEY,
    student_session VARCHAR2(50),
    level_term      VARCHAR2(10),
    dept_id         NUMBER NOT NULL,
    CONSTRAINT chk_student_lt CHECK (level_term IS NULL OR REGEXP_LIKE(level_term, '^L[1-4]T[1-2]$')),
    CONSTRAINT fk_student_person FOREIGN KEY (student_id) REFERENCES PERSON(person_id) ON DELETE CASCADE,
    CONSTRAINT fk_student_dept   FOREIGN KEY (dept_id) REFERENCES DEPARTMENT(dept_id)
);

-- ---------- FACULTY (isA PERSON) ----------
CREATE TABLE FACULTY (
    faculty_id  NUMBER PRIMARY KEY,
    designation VARCHAR2(100),
    dept_id     NUMBER NOT NULL,
    CONSTRAINT fk_faculty_person FOREIGN KEY (faculty_id) REFERENCES PERSON(person_id) ON DELETE CASCADE,
    CONSTRAINT fk_faculty_dept   FOREIGN KEY (dept_id) REFERENCES DEPARTMENT(dept_id)
);

-- ---------- ADMIN (isA PERSON) ----------
CREATE TABLE ADMIN (
    admin_id     NUMBER PRIMARY KEY,
    access_level VARCHAR2(50),
    joined_date  DATE,
    CONSTRAINT fk_admin_person FOREIGN KEY (admin_id) REFERENCES PERSON(person_id) ON DELETE CASCADE
);

-- ---------- COURSE (OFFERS) ----------
CREATE TABLE COURSE (
    course_code VARCHAR2(20) PRIMARY KEY,
    title       VARCHAR2(150) NOT NULL,
    credit      NUMBER(3,2) NOT NULL,
    level_term  VARCHAR2(10),
    dept_id     NUMBER NOT NULL,
    CONSTRAINT chk_course_lt CHECK (level_term IS NULL OR REGEXP_LIKE(level_term, '^L[1-4]T[1-2]$')),
    CONSTRAINT fk_course_dept FOREIGN KEY (dept_id) REFERENCES DEPARTMENT(dept_id)
);

-- ---------- COURSE_PREREQUISITE (REQUIRES) ----------
CREATE TABLE COURSE_PREREQUISITE (
    course_code        VARCHAR2(20) NOT NULL,
    prerequisite_code  VARCHAR2(20) NOT NULL,
    CONSTRAINT pk_course_prereq PRIMARY KEY (course_code, prerequisite_code),
    CONSTRAINT fk_prereq_course FOREIGN KEY (course_code) REFERENCES COURSE(course_code) ON DELETE CASCADE,
    CONSTRAINT fk_prereq_req    FOREIGN KEY (prerequisite_code) REFERENCES COURSE(course_code) ON DELETE CASCADE
);

-- ---------- ROOM ----------
CREATE TABLE ROOM (
    room_id  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    room_no  VARCHAR2(20) NOT NULL,
    building VARCHAR2(100),
    capacity NUMBER
);

-- ---------- ROUTINE (HOSTS) ----------
CREATE TABLE ROUTINE (
    routine_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    day        VARCHAR2(20) NOT NULL,
    time_slot  VARCHAR2(50) NOT NULL,
    room_id    NUMBER NOT NULL,
    CONSTRAINT fk_routine_room FOREIGN KEY (room_id) REFERENCES ROOM(room_id)
);

-- ---------- COURSE_CLASS (HAS_CLASS / TEACHES / SCHEDULED_AS) ----------
-- There is no separate TERM table. A course already belongs to one level-term
-- (COURSE.level_term, e.g. L3T1), so a class only needs to remember WHEN it ran:
--   academic_year   - e.g. 2026
--   offering_period - which half of that year: 'JAN-JUN' or 'JUL-DEC'
-- The year alone is NOT enough: one batch can take CSE301 in Jan-Jun 2026 and the
-- next batch takes the very same course in Jul-Dec 2026. Those are two different
-- classes (different class_id, different students, different grades).
-- The same course may also run as several sections in one period, but only once
-- per faculty member (uq_class_offering).
CREATE TABLE COURSE_CLASS (
    class_id        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_code     VARCHAR2(20) NOT NULL,
    faculty_id      NUMBER NOT NULL,
    academic_year   NUMBER(4) NOT NULL,
    offering_period VARCHAR2(10) NOT NULL,
    routine_id      NUMBER,
    CONSTRAINT chk_class_year    CHECK (academic_year BETWEEN 2000 AND 2100),
    CONSTRAINT chk_class_period  CHECK (offering_period IN ('JAN-JUN','JUL-DEC')),
    CONSTRAINT uq_class_offering UNIQUE (course_code, academic_year, offering_period, faculty_id),
    CONSTRAINT fk_class_course   FOREIGN KEY (course_code) REFERENCES COURSE(course_code) ON DELETE CASCADE,
    CONSTRAINT fk_class_faculty  FOREIGN KEY (faculty_id) REFERENCES FACULTY(faculty_id) ON DELETE CASCADE,
    CONSTRAINT fk_class_routine  FOREIGN KEY (routine_id) REFERENCES ROUTINE(routine_id)
);

-- ---------- REGISTRATION (REGISTERS / REGISTERED_IN) ----------
-- A registration is only a REQUEST until an admin approves it:
--   PENDING  -> student asked for the class, not enrolled yet
--   APPROVED -> admin approved; the student is enrolled (counts for seats,
--               grades and CGPA)
--   REJECTED -> admin declined; the student is not enrolled
CREATE TABLE REGISTRATION (
    registration_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    registration_date DATE DEFAULT SYSDATE,
    grade             VARCHAR2(5),
    level_term        VARCHAR2(10),
    status            VARCHAR2(10) DEFAULT 'PENDING' NOT NULL,
    approved_by       NUMBER,
    decided_at        DATE,
    student_id        NUMBER NOT NULL,
    class_id          NUMBER NOT NULL,
    CONSTRAINT fk_reg_student  FOREIGN KEY (student_id) REFERENCES STUDENT(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_reg_class    FOREIGN KEY (class_id) REFERENCES COURSE_CLASS(class_id) ON DELETE CASCADE,
    CONSTRAINT fk_reg_approver FOREIGN KEY (approved_by) REFERENCES ADMIN(admin_id) ON DELETE SET NULL,
    CONSTRAINT uq_registration UNIQUE (student_id, class_id),
    CONSTRAINT chk_reg_status  CHECK (status IN ('PENDING','APPROVED','REJECTED')),
    -- a grade can only exist for an enrolled (approved) registration
    CONSTRAINT chk_reg_grade_status CHECK (grade IS NULL OR status = 'APPROVED')
);

-- ---------- EXAM (HAS_EXAM) ----------
CREATE TABLE EXAM (
    exam_id    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    exam_type  VARCHAR2(50),
    exam_date  TIMESTAMP,
    class_id   NUMBER NOT NULL,
    CONSTRAINT fk_exam_class FOREIGN KEY (class_id) REFERENCES COURSE_CLASS(class_id) ON DELETE CASCADE
);

-- ---------- EXAM_RESULT (APPEARS_IN) ----------
CREATE TABLE EXAM_RESULT (
    student_id     NUMBER NOT NULL,
    exam_id        NUMBER NOT NULL,
    marks_obtained NUMBER(5,2),
    CONSTRAINT pk_exam_result PRIMARY KEY (student_id, exam_id),
    CONSTRAINT fk_result_student FOREIGN KEY (student_id) REFERENCES STUDENT(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_result_exam    FOREIGN KEY (exam_id) REFERENCES EXAM(exam_id) ON DELETE CASCADE
);

-- ---------- NOTICE (POSTS) ----------
CREATE TABLE NOTICE (
    notice_id  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title      VARCHAR2(255) NOT NULL,
    post_date  TIMESTAMP DEFAULT SYSTIMESTAMP,
    admin_id   NUMBER NOT NULL,
    CONSTRAINT fk_notice_admin FOREIGN KEY (admin_id) REFERENCES ADMIN(admin_id)
);

-- ---------- SCHOLARSHIP ----------
CREATE TABLE SCHOLARSHIP (
    scholarship_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    scholarship_name VARCHAR2(150) NOT NULL,
    amount           NUMBER(10,2) NOT NULL
);

-- ---------- STUDENT_SCHOLARSHIP (RECEIVES / APPROVES) ----------
-- academic_year + level_term record which semester the award was for.
CREATE TABLE STUDENT_SCHOLARSHIP (
    student_id     NUMBER NOT NULL,
    scholarship_id NUMBER NOT NULL,
    academic_year  NUMBER(4) NOT NULL,
    level_term     VARCHAR2(10) NOT NULL,
    awarded_date   DATE,
    approved_by    NUMBER,
    CONSTRAINT pk_student_scholarship PRIMARY KEY (student_id, scholarship_id, academic_year, level_term),
    CONSTRAINT chk_ss_lt         CHECK (REGEXP_LIKE(level_term, '^L[1-4]T[1-2]$')),
    CONSTRAINT fk_ss_student     FOREIGN KEY (student_id) REFERENCES STUDENT(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_ss_scholarship FOREIGN KEY (scholarship_id) REFERENCES SCHOLARSHIP(scholarship_id),
    CONSTRAINT fk_ss_admin       FOREIGN KEY (approved_by) REFERENCES ADMIN(admin_id)
);

-- ---------- PAYMENT (MAKES) ----------
-- academic_year + level_term record which semester the payment was for.
CREATE TABLE PAYMENT (
    payment_id    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    amount        NUMBER(10,2) NOT NULL,
    paid_date     DATE DEFAULT SYSDATE,
    student_id    NUMBER NOT NULL,
    academic_year NUMBER(4) NOT NULL,
    level_term    VARCHAR2(10) NOT NULL,
    CONSTRAINT chk_payment_lt     CHECK (REGEXP_LIKE(level_term, '^L[1-4]T[1-2]$')),
    CONSTRAINT fk_payment_student FOREIGN KEY (student_id) REFERENCES STUDENT(student_id) ON DELETE CASCADE
);

-- ---------- ADVISOR_HISTORY (ADVISES / ADVISED_BY) ----------
CREATE TABLE ADVISOR_HISTORY (
    advisor_history_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    start_date         DATE,
    end_date           DATE,
    faculty_id         NUMBER NOT NULL,
    student_id         NUMBER NOT NULL,
    CONSTRAINT fk_advisor_faculty FOREIGN KEY (faculty_id) REFERENCES FACULTY(faculty_id) ON DELETE CASCADE,
    CONSTRAINT fk_advisor_student FOREIGN KEY (student_id) REFERENCES STUDENT(student_id) ON DELETE CASCADE
);

-- ---------- DEPARTMENT_MANAGEMENT (MANAGES) ----------
CREATE TABLE DEPARTMENT_MANAGEMENT (
    dept_id  NUMBER NOT NULL,
    admin_id NUMBER NOT NULL,
    CONSTRAINT pk_dept_mgmt PRIMARY KEY (dept_id, admin_id),
    CONSTRAINT fk_dm_dept  FOREIGN KEY (dept_id) REFERENCES DEPARTMENT(dept_id),
    CONSTRAINT fk_dm_admin FOREIGN KEY (admin_id) REFERENCES ADMIN(admin_id)
);

-- ----------------------------------------------------------
-- 3. INDEXES
-- ----------------------------------------------------------
CREATE INDEX idx_student_dept         ON STUDENT(dept_id);
CREATE INDEX idx_faculty_dept         ON FACULTY(dept_id);
CREATE INDEX idx_course_dept          ON COURSE(dept_id);
CREATE INDEX idx_class_course         ON COURSE_CLASS(course_code);
CREATE INDEX idx_class_faculty        ON COURSE_CLASS(faculty_id);
CREATE INDEX idx_class_year           ON COURSE_CLASS(academic_year, offering_period);
CREATE INDEX idx_registration_student ON REGISTRATION(student_id);
CREATE INDEX idx_registration_class   ON REGISTRATION(class_id);
CREATE INDEX idx_registration_status  ON REGISTRATION(status);
CREATE INDEX idx_exam_class           ON EXAM(class_id);
CREATE INDEX idx_result_exam          ON EXAM_RESULT(exam_id);
CREATE INDEX idx_notice_admin         ON NOTICE(admin_id);
CREATE INDEX idx_payment_student      ON PAYMENT(student_id);
CREATE INDEX idx_advisor_student      ON ADVISOR_HISTORY(student_id);
CREATE INDEX idx_advisor_faculty      ON ADVISOR_HISTORY(faculty_id);

-- ----------------------------------------------------------
-- 4. SEED DATA (minimal, so login + dropdowns work out of the box)
-- ----------------------------------------------------------
INSERT INTO DEPARTMENT (dept_name) VALUES ('Computer Science & Engineering');
INSERT INTO DEPARTMENT (dept_name) VALUES ('Electrical & Electronic Engineering');
INSERT INTO DEPARTMENT (dept_name) VALUES ('Business & Information Systems');

COMMIT;

-- ==========================================================
-- 5. PL/SQL EXTENSIONS (AUDIT LOG, TRIGGERS, FUNCTIONS, PROCEDURES)
-- ==========================================================

-- ----------------------------------------------------------
-- 5.0 TRIGGER: a class must be taught by faculty from the course's own department
-- (a CSE teacher cannot be assigned an EEE course). Also enforced in the API.
-- ----------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_class_dept_match
BEFORE INSERT OR UPDATE OF course_code, faculty_id ON COURSE_CLASS
FOR EACH ROW
DECLARE
    v_course_dept  NUMBER;
    v_faculty_dept NUMBER;
BEGIN
    SELECT dept_id INTO v_course_dept  FROM COURSE  WHERE course_code = :NEW.course_code;
    SELECT dept_id INTO v_faculty_dept FROM FACULTY WHERE faculty_id  = :NEW.faculty_id;
    IF v_course_dept != v_faculty_dept THEN
        RAISE_APPLICATION_ERROR(-20010,
            'Department mismatch: a faculty member can only teach courses of their own department.');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        NULL;   -- missing parent rows are reported by the foreign keys
END;
/

-- ----------------------------------------------------------
-- 5.1 AUDIT LOG TABLE
-- ----------------------------------------------------------
CREATE TABLE GRADE_AUDIT_LOG (
    log_id           NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    registration_id  NUMBER,
    student_id       NUMBER,
    class_id         NUMBER,
    old_grade        VARCHAR2(5),
    new_grade        VARCHAR2(5),
    action_type      VARCHAR2(10),
    modified_by      VARCHAR2(50),
    modified_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------
-- 5.2 DATABASE TRIGGER: Grade Audit & Drop Tracking
-- ----------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_grade_audit
AFTER UPDATE OR DELETE ON REGISTRATION
FOR EACH ROW
BEGIN
    IF UPDATING THEN
        IF (:OLD.grade IS NULL AND :NEW.grade IS NOT NULL) OR (:OLD.grade != :NEW.grade) THEN
            INSERT INTO GRADE_AUDIT_LOG (
                registration_id, student_id, class_id, 
                old_grade, new_grade, action_type, modified_by
            )
            VALUES (
                :OLD.registration_id, :OLD.student_id, :OLD.class_id,
                :OLD.grade, :NEW.grade, 'UPDATE', USER
            );
        END IF;
    ELSIF DELETING AND :OLD.status = 'APPROVED' THEN
        INSERT INTO GRADE_AUDIT_LOG (
            registration_id, student_id, class_id, 
            old_grade, new_grade, action_type, modified_by
        )
        VALUES (
            :OLD.registration_id, :OLD.student_id, :OLD.class_id,
            :OLD.grade, NULL, 'DROP', USER
        );
    END IF;
END;
/

-- ----------------------------------------------------------
-- 5.3 STORED FUNCTION: Student CGPA Calculation
-- ----------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_calculate_student_cgpa (
    p_student_id IN NUMBER
) RETURN NUMBER IS
    v_total_points  NUMBER := 0;
    v_total_credits NUMBER := 0;
    v_cgpa          NUMBER(3,2) := 0.00;

    CURSOR cur_grades IS
        SELECT r.grade, c.credit
        FROM REGISTRATION r
        JOIN COURSE_CLASS cc ON r.class_id = cc.class_id
        JOIN COURSE c        ON cc.course_code = c.course_code
        WHERE r.student_id = p_student_id AND r.status = 'APPROVED' AND r.grade IS NOT NULL;
BEGIN
    FOR rec IN cur_grades LOOP
        DECLARE
            v_point NUMBER(3,2) := 0.0;
        BEGIN
            CASE UPPER(TRIM(rec.grade))
                WHEN 'A+' THEN v_point := 4.00;
                WHEN 'A'  THEN v_point := 3.75;
                WHEN 'A-' THEN v_point := 3.50;
                WHEN 'B+' THEN v_point := 3.25;
                WHEN 'B'  THEN v_point := 3.00;
                WHEN 'B-' THEN v_point := 2.75;
                WHEN 'C+' THEN v_point := 2.50;
                WHEN 'C'  THEN v_point := 2.25;
                WHEN 'D'  THEN v_point := 2.00;
                ELSE           v_point := 0.00;
            END CASE;

            v_total_points  := v_total_points + (v_point * rec.credit);
            v_total_credits := v_total_credits + rec.credit;
        END;
    END LOOP;

    IF v_total_credits > 0 THEN
        v_cgpa := ROUND(v_total_points / v_total_credits, 2);
    ELSE
        v_cgpa := 0.00;
    END IF;

    RETURN v_cgpa;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0.00;
END;
/


CREATE OR REPLACE PROCEDURE sp_register_student_course (
    p_student_id IN NUMBER,
    p_class_id   IN NUMBER,
    p_admin_id   IN NUMBER,
    p_status     OUT VARCHAR2
) IS
    c_max_courses CONSTANT NUMBER := 6;   -- max active courses per student per semester

    v_locked_class     NUMBER;
    v_student_lt       STUDENT.level_term%TYPE;
    v_student_dept     STUDENT.dept_id%TYPE;
    v_course_lt        COURSE.level_term%TYPE;
    v_course_dept      COURSE.dept_id%TYPE;
    v_course_code      COURSE.course_code%TYPE;
    v_class_year       NUMBER;
    v_class_period     COURSE_CLASS.offering_period%TYPE;
    v_same_course      NUMBER := 0;
    v_room_capacity    NUMBER := 0;
    v_seats_used       NUMBER := 0;
    v_sem_courses      NUMBER := 0;
    v_existing_id      NUMBER;
    v_existing_status  REGISTRATION.status%TYPE;
    v_new_status       VARCHAR2(10);
BEGIN
    -- Serialise concurrent requests for the same class (seat check).
    SELECT class_id INTO v_locked_class
    FROM COURSE_CLASS
    WHERE class_id = p_class_id
    FOR UPDATE;

    SELECT s.level_term, s.dept_id INTO v_student_lt, v_student_dept
    FROM STUDENT s WHERE s.student_id = p_student_id;

    SELECT co.level_term, co.dept_id, co.course_code, cc.academic_year, cc.offering_period
    INTO v_course_lt, v_course_dept, v_course_code, v_class_year, v_class_period
    FROM COURSE_CLASS cc JOIN COURSE co ON co.course_code = cc.course_code
    WHERE cc.class_id = p_class_id;

    -- Level-term eligibility
    IF v_student_lt IS NULL
       OR v_course_lt IS NULL
       OR UPPER(TRIM(v_course_lt)) != UPPER(TRIM(v_student_lt)) THEN
        p_status := 'ERROR: This course is not offered for the student''s level-term';
        RETURN;
    END IF;

    
    BEGIN
        SELECT registration_id, status INTO v_existing_id, v_existing_status
        FROM REGISTRATION
        WHERE student_id = p_student_id AND class_id = p_class_id;

        IF v_existing_status = 'APPROVED' THEN
            p_status := 'ERROR: Student already registered in this class';
            RETURN;
        ELSIF v_existing_status = 'PENDING' THEN
            p_status := 'ERROR: Student already registered in this class (awaiting approval)';
            RETURN;
        END IF;
        -- REJECTED: fall through, the row is re-opened below
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_existing_id := NULL;
    END;

    -- Same course twice in one semester (e.g. two sections of it)?
    SELECT COUNT(*) INTO v_same_course
    FROM REGISTRATION r
    JOIN COURSE_CLASS cc ON cc.class_id = r.class_id
    WHERE r.student_id = p_student_id
      AND cc.course_code = v_course_code
      AND cc.academic_year = v_class_year
      AND cc.offering_period = v_class_period
      AND r.status IN ('PENDING','APPROVED')
      AND r.registration_id != NVL(v_existing_id, -1);

    IF v_same_course > 0 THEN
        p_status := 'ERROR: Student already registered in this course for this semester';
        RETURN;
    END IF;

    -- Per-semester course limit. A semester is the year AND the half of the
    -- year: Jan-Jun 2026 and Jul-Dec 2026 are different semesters.
    SELECT COUNT(*) INTO v_sem_courses
    FROM REGISTRATION r
    JOIN COURSE_CLASS cc ON cc.class_id = r.class_id
    WHERE r.student_id = p_student_id
      AND cc.academic_year = v_class_year
      AND cc.offering_period = v_class_period
      AND r.status IN ('PENDING','APPROVED');

    IF v_sem_courses >= c_max_courses THEN
        p_status := 'ERROR: Maximum number of courses for this semester reached';
        RETURN;
    END IF;

    -- Seat capacity (pending requests hold a seat too)
    SELECT NVL(r.capacity, 40) INTO v_room_capacity
    FROM COURSE_CLASS cc
    LEFT JOIN ROUTINE rt ON cc.routine_id = rt.routine_id
    LEFT JOIN ROOM r     ON rt.room_id = r.room_id
    WHERE cc.class_id = p_class_id;

    SELECT COUNT(*) INTO v_seats_used
    FROM REGISTRATION
    WHERE class_id = p_class_id AND status IN ('PENDING','APPROVED');

    IF v_seats_used >= v_room_capacity THEN
        p_status := 'ERROR: Class capacity is full';
        RETURN;
    END IF;

    v_new_status := CASE WHEN p_admin_id IS NULL THEN 'PENDING' ELSE 'APPROVED' END;

    IF v_existing_id IS NOT NULL THEN
        UPDATE REGISTRATION
        SET status = v_new_status, level_term = v_student_lt, registration_date = SYSDATE,
            approved_by = p_admin_id,
            decided_at = CASE WHEN p_admin_id IS NULL THEN NULL ELSE SYSDATE END
        WHERE registration_id = v_existing_id;
    ELSE
        INSERT INTO REGISTRATION (student_id, class_id, level_term, registration_date,
                                  status, approved_by, decided_at)
        VALUES (p_student_id, p_class_id, v_student_lt, SYSDATE, v_new_status, p_admin_id,
                CASE WHEN p_admin_id IS NULL THEN NULL ELSE SYSDATE END);
    END IF;

    p_status := 'SUCCESS:' || v_new_status;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_status := 'ERROR: Class or student not found';
    WHEN OTHERS THEN
        p_status := 'ERROR: ' || SQLERRM;
END;
/


CREATE OR REPLACE PROCEDURE sp_decide_registration (
    p_registration_id IN NUMBER,
    p_decision        IN VARCHAR2,   -- 'APPROVED' or 'REJECTED'
    p_admin_id        IN NUMBER,
    p_status          OUT VARCHAR2
) IS
    v_class_id        NUMBER;
    v_current_status  REGISTRATION.status%TYPE;
    v_room_capacity   NUMBER := 0;
    v_enrolled        NUMBER := 0;
    v_locked_class    NUMBER;
BEGIN
    IF p_decision NOT IN ('APPROVED','REJECTED') THEN
        p_status := 'ERROR: Invalid decision';
        RETURN;
    END IF;

    SELECT class_id, status INTO v_class_id, v_current_status
    FROM REGISTRATION WHERE registration_id = p_registration_id;

    IF v_current_status != 'PENDING' THEN
        p_status := 'ERROR: Registration has already been ' || LOWER(v_current_status);
        RETURN;
    END IF;

    IF p_decision = 'APPROVED' THEN
        SELECT class_id INTO v_locked_class
        FROM COURSE_CLASS WHERE class_id = v_class_id FOR UPDATE;

        SELECT NVL(r.capacity, 40) INTO v_room_capacity
        FROM COURSE_CLASS cc
        LEFT JOIN ROUTINE rt ON cc.routine_id = rt.routine_id
        LEFT JOIN ROOM r     ON rt.room_id = r.room_id
        WHERE cc.class_id = v_class_id;

        SELECT COUNT(*) INTO v_enrolled
        FROM REGISTRATION WHERE class_id = v_class_id AND status = 'APPROVED';

        IF v_enrolled >= v_room_capacity THEN
            p_status := 'ERROR: Class capacity is full';
            RETURN;
        END IF;
    END IF;

    UPDATE REGISTRATION
    SET status = p_decision, approved_by = p_admin_id, decided_at = SYSDATE
    WHERE registration_id = p_registration_id;

    p_status := 'SUCCESS:' || p_decision;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_status := 'ERROR: Registration not found';
    WHEN OTHERS THEN
        p_status := 'ERROR: ' || SQLERRM;
END;
/

SELECT p.person_id, p.name, p.email, u.role, u.password_hash
FROM PERSON p
JOIN USER_ACCOUNT u ON u.person_id = p.person_id
ORDER BY p.person_id;