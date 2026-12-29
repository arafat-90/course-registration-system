-- Migration 001: allow students to register for courses of OTHER departments.
-- Eligibility is now: the course is offered in the student's own level-term.
-- Run this once on an existing database (no data changes; it only replaces the procedure).
-- New installs already get this from schema.sql.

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

    -- NOTE: there is deliberately NO department check. A student may take courses
    -- of other departments (e.g. a CSE student taking a Mathematics course), as
    -- long as the course is offered in the student's own level-term (above).

    -- Duplicate check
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
