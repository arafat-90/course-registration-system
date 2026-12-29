// controllers/reportController.js
// Analytics/reporting endpoints. These exist specifically to demonstrate
// complex queries (multi-table JOIN + aggregation) as required by the
// project checklist, and to give a visible way to see the audit trigger's
// output without going into SQL*Plus.
const { execute } = require('../config/db');
const handleError = require('../utils/handleError');

// GET /api/reports/course-enrollment
// Complex query #1: JOIN across COURSE -> COURSE_CLASS -> REGISTRATION,
// with COUNT() + GROUP BY, to show how many students are enrolled in each
// course OFFERING. A course that ran in Jan-Jun and again in Jul-Dec of the
// same year gets one row per offering, not one merged row.
exports.courseEnrollment = async (req, res) => {
    try {
        const result = await execute(`
            SELECT c.course_code, c.title, c.credit, d.dept_name,
                   cc.academic_year, cc.offering_period,
                   COUNT(r.registration_id) AS enrolled_count
            FROM COURSE c
            JOIN DEPARTMENT d ON d.dept_id = c.dept_id
            JOIN COURSE_CLASS cc ON cc.course_code = c.course_code
            LEFT JOIN REGISTRATION r ON r.class_id = cc.class_id AND r.status = 'APPROVED'
            GROUP BY c.course_code, c.title, c.credit, d.dept_name, cc.academic_year, cc.offering_period
            ORDER BY cc.academic_year DESC,
                     CASE cc.offering_period WHEN 'JUL-DEC' THEN 0 ELSE 1 END,
                     enrolled_count DESC, c.course_code
        `);
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

// GET /api/reports/faculty-load
// Complex query #2: JOIN across FACULTY -> PERSON (for the name) ->
// COURSE_CLASS, with COUNT() + GROUP BY, to show each faculty member's
// current teaching load.
exports.facultyLoad = async (req, res) => {
    try {
        const result = await execute(`
            SELECT p.name AS faculty_name, d.dept_name, COUNT(cc.class_id) AS classes_taught
            FROM FACULTY f
            JOIN PERSON p ON p.person_id = f.faculty_id
            JOIN DEPARTMENT d ON d.dept_id = f.dept_id
            LEFT JOIN COURSE_CLASS cc ON cc.faculty_id = f.faculty_id
            GROUP BY p.name, d.dept_name
            ORDER BY classes_taught DESC, p.name
        `);
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

// GET /api/reports/department-students
// Complex query #3: JOIN DEPARTMENT -> STUDENT, with COUNT() + GROUP BY,
// to show how many students are enrolled per department.
exports.departmentStudentCounts = async (req, res) => {
    try {
        const result = await execute(`
            SELECT d.dept_name, COUNT(s.student_id) AS student_count
            FROM DEPARTMENT d
            LEFT JOIN STUDENT s ON s.dept_id = d.dept_id
            GROUP BY d.dept_name
            ORDER BY student_count DESC
        `);
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

// GET /api/reports/grade-audit-log
// Not itself a "complex query" for the checklist, but this is how you SEE
// that trg_grade_audit actually fired: every grade UPDATE or REGISTRATION
// DELETE writes a row here automatically, with no application code involved.
exports.gradeAuditLog = async (req, res) => {
    try {
        const result = await execute(`
            SELECT log_id, registration_id, student_id, class_id,
                   old_grade, new_grade, action_type, modified_by, modified_at
            FROM GRADE_AUDIT_LOG
            ORDER BY modified_at DESC
            FETCH FIRST 50 ROWS ONLY
        `);
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};
