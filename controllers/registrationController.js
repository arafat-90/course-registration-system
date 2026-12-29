// controllers/registrationController.js
const { execute, executeTx, oracledb } = require('../config/db');
const handleError = require('../utils/handleError');

const SELECT_REGISTRATION = `
    SELECT r.registration_id, r.registration_date, r.grade, r.level_term,
           r.status, r.approved_by, r.decided_at,
           r.student_id, sp.name AS student_name, sd.dept_name AS student_dept_name,
           r.class_id, cc.course_code, co.title AS course_title,
           cd.dept_name AS course_dept_name,
           cc.academic_year, cc.offering_period
    FROM REGISTRATION r
    JOIN STUDENT s ON s.student_id = r.student_id
    JOIN PERSON sp ON sp.person_id = s.student_id
    JOIN DEPARTMENT sd ON sd.dept_id = s.dept_id
    JOIN COURSE_CLASS cc ON cc.class_id = r.class_id
    JOIN COURSE co ON co.course_code = cc.course_code
    JOIN DEPARTMENT cd ON cd.dept_id = co.dept_id
`;

// Does this faculty member teach the given class?
async function teachesClass(facultyId, classId) {
    const r = await execute(
        `SELECT 1 FROM COURSE_CLASS WHERE class_id = :cid AND faculty_id = :fid`,
        { cid: classId, fid: facultyId });
    return r.rows.length > 0;
}

// The current semester follows the calendar: Jan-Jun or Jul-Dec of this year.
function currentSemester(now = new Date()) {
    return { year: now.getFullYear(), period: now.getMonth() < 6 ? 'JAN-JUN' : 'JUL-DEC' };
}

const VALID_STATUSES = ['PENDING', 'APPROVED', 'REJECTED'];

exports.getAllRegistrations = async (req, res) => {
    try {
        // Optional ?status=PENDING|APPROVED|REJECTED filter (used by the admin
        // approval queue).
        const status = req.query.status ? String(req.query.status).toUpperCase() : null;
        if (status && !VALID_STATUSES.includes(status)) {
            return res.status(400).json({ message: `status must be one of: ${VALID_STATUSES.join(', ')}` });
        }
        // Faculty only see registrations in the classes they teach.
        const conds = [];
        const binds = {};
        if (status) { conds.push('r.status = :status'); binds.status = status; }
        if (req.user.role === 'faculty') { conds.push('cc.faculty_id = :fid'); binds.fid = req.user.personId; }
        const where = conds.length ? `WHERE ${conds.join(' AND ')}` : '';
        const result = await execute(`${SELECT_REGISTRATION} ${where} ORDER BY r.registration_id`, binds);
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

exports.getRegistrationById = async (req, res) => {
    try {
        const result = await execute(
            `${SELECT_REGISTRATION} WHERE r.registration_id = :id`,
            [req.params.id]
        );
        if (result.rows.length === 0) {
            return res.status(404).json({ message: 'Registration not found' });
        }
        const reg = result.rows[0];
        const isOwner = req.user.role === 'student' && req.user.personId === reg.STUDENT_ID;
        const isStaff = req.user.role === 'admin' ||
            (req.user.role === 'faculty' && await teachesClass(req.user.personId, reg.CLASS_ID));
        if (!isOwner && !isStaff) {
            return res.status(403).json({ message: 'You can only view your own registrations.' });
        }
        res.json(reg);
    } catch (err) {
        handleError(res, err);
    }
};

exports.getRegistrationsByStudent = async (req, res) => {
    try {
        const targetId = Number(req.params.studentId);
        const isOwner = req.user.role === 'student' && req.user.personId === targetId;
        const isStaff = req.user.role === 'admin' || req.user.role === 'faculty';
        if (!isOwner && !isStaff) {
            return res.status(403).json({ message: 'You can only view your own registrations.' });
        }

        const result = await execute(
            `${SELECT_REGISTRATION} WHERE r.student_id = :studentId ORDER BY r.registration_id`,
            [req.params.studentId]
        );
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

// GET /api/registrations/available/:studentId
// The classes a student is ALLOWED to ask for: this semester's classes of any
// department, as long as the course is offered in the student's own level-term
// (a CSE student can take a Mathematics course of that level-term). Also reports
// seats left and any existing request, so the UI can mark classes already requested.
exports.getAvailableClasses = async (req, res) => {
    try {
        const targetId = Number(req.params.studentId);
        const isOwner = req.user.role === 'student' && req.user.personId === targetId;
        const isStaff = req.user.role === 'admin' || req.user.role === 'faculty';
        if (!isOwner && !isStaff) {
            return res.status(403).json({ message: 'You can only view your own available courses.' });
        }
        // Only the current semester's offerings are relevant for registering.
        const sem = currentSemester();
        const result = await execute(
            `SELECT cc.class_id, cc.course_code, co.title AS course_title, co.credit, co.level_term,
                    co.dept_id, d.dept_name, p.name AS faculty_name, cc.academic_year, cc.offering_period,
                    NVL(rm.capacity, 40) - (
                        SELECT COUNT(*) FROM REGISTRATION x
                        WHERE x.class_id = cc.class_id AND x.status IN ('PENDING','APPROVED')
                    ) AS seats_left,
                    mine.status AS my_status
             FROM STUDENT st
             JOIN COURSE co ON UPPER(TRIM(co.level_term)) = UPPER(TRIM(st.level_term))
             JOIN DEPARTMENT d ON d.dept_id = co.dept_id
             JOIN COURSE_CLASS cc ON cc.course_code = co.course_code
             JOIN FACULTY f ON f.faculty_id = cc.faculty_id
             JOIN PERSON p ON p.person_id = f.faculty_id
             LEFT JOIN ROUTINE rt ON rt.routine_id = cc.routine_id
             LEFT JOIN ROOM rm ON rm.room_id = rt.room_id
             LEFT JOIN REGISTRATION mine ON mine.class_id = cc.class_id AND mine.student_id = st.student_id
             WHERE st.student_id = :sid
               AND cc.academic_year = :yr AND cc.offering_period = :period
             ORDER BY CASE WHEN co.dept_id = st.dept_id THEN 0 ELSE 1 END, d.dept_name,
                      co.course_code, cc.class_id`,
            { sid: targetId, yr: sem.year, period: sem.period }
        );
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

// Maps the "ERROR: ..." text returned by the stored procedures to an HTTP status.
function statusFromProcedureError(msg) {
    if (/already|capacity|Maximum/i.test(msg)) return 409;
    if (/not offered/i.test(msg)) return 403;
    if (/not found/i.test(msg)) return 404;
    if (/Invalid/i.test(msg)) return 400;
    return 500;
}

// Registration REQUEST. Calls sp_register_student_course (schema.sql 5.4),
// which enforces level-term eligibility, duplicates, per-semester course limit and
// seat capacity inside the database.
//   * student  -> row is created as PENDING; an admin must approve it.
//   * admin    -> registering on a student's behalf; row is created APPROVED.
exports.createRegistration = async (req, res) => {
    try {
        const { student_id, class_id } = req.body;
        if (!student_id || !class_id) {
            return res.status(400).json({ message: 'student_id and class_id are required' });
        }
        // A student can only register themselves — not classmates.
        if (req.user.role === 'student' && req.user.personId !== Number(student_id)) {
            return res.status(403).json({ message: 'You can only register yourself for a class.' });
        }
        const adminId = req.user.role === 'admin' ? req.user.personId : null;

        const result = await executeTx(
            `BEGIN
                 sp_register_student_course(:student_id, :class_id, :admin_id, :status);
             END;`,
            {
                student_id, class_id, admin_id: adminId,
                status: { type: oracledb.STRING, dir: oracledb.BIND_OUT, maxSize: 200 }
            }
        );

        const status = result.outBinds.status;
        if (status.startsWith('ERROR')) {
            const msg = status.replace('ERROR: ', '');
            return res.status(statusFromProcedureError(msg)).json({ message: msg });
        }

        const approved = status === 'SUCCESS:APPROVED';
        res.status(201).json({
            status: approved ? 'APPROVED' : 'PENDING',
            message: approved
                ? 'Registered successfully'
                : 'Registration request submitted — waiting for admin approval'
        });
    } catch (err) {
        handleError(res, err);
    }
};

// PUT /api/registrations/:id/approve | /reject   (admin only)
function decide(decision) {
    return async (req, res) => {
        try {
            const result = await executeTx(
                `BEGIN
                     sp_decide_registration(:id, :decision, :admin_id, :status);
                 END;`,
                {
                    id: req.params.id, decision, admin_id: req.user.personId,
                    status: { type: oracledb.STRING, dir: oracledb.BIND_OUT, maxSize: 200 }
                }
            );
            const status = result.outBinds.status;
            if (status.startsWith('ERROR')) {
                const msg = status.replace('ERROR: ', '');
                return res.status(statusFromProcedureError(msg)).json({ message: msg });
            }
            res.json({ message: `Registration ${decision.toLowerCase()}` });
        } catch (err) {
            handleError(res, err);
        }
    };
}
exports.approveRegistration = decide('APPROVED');
exports.rejectRegistration = decide('REJECTED');

const VALID_GRADES = ['A+', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'D', 'F'];

exports.updateRegistrationGrade = async (req, res) => {
    try {
        let { grade } = req.body;
        // Empty string / null clears the grade; anything else must be a real grade.
        if (grade === undefined || grade === '') grade = null;
        if (grade !== null) {
            grade = String(grade).trim().toUpperCase();
            if (!VALID_GRADES.includes(grade)) {
                return res.status(400).json({ message: `grade must be one of: ${VALID_GRADES.join(', ')}` });
            }
        }

        const own = await execute(
            `SELECT cc.faculty_id, r.status
             FROM REGISTRATION r JOIN COURSE_CLASS cc ON cc.class_id = r.class_id
             WHERE r.registration_id = :id`,
            [req.params.id]
        );
        if (own.rows.length === 0) {
            return res.status(404).json({ message: 'Registration not found' });
        }
        // Faculty may only grade students in classes they teach.
        if (req.user.role === 'faculty' && own.rows[0].FACULTY_ID !== req.user.personId) {
            return res.status(403).json({ message: 'You can only grade classes you teach.' });
        }
        // Only an approved (enrolled) student can receive a grade.
        if (grade !== null && own.rows[0].STATUS !== 'APPROVED') {
            return res.status(409).json({ message: 'Only approved registrations can be graded.' });
        }

        const result = await executeTx(
            `UPDATE REGISTRATION SET grade = :grade WHERE registration_id = :id`,
            { grade, id: req.params.id }
        );
        if (result.rowsAffected === 0) {
            return res.status(404).json({ message: 'Registration not found' });
        }
        res.json({ message: 'Registration grade updated' });
    } catch (err) {
        handleError(res, err);
    }
};

exports.deleteRegistration = async (req, res) => {
    try {
        const existing = await execute(
            `SELECT student_id FROM REGISTRATION WHERE registration_id = :id`,
            [req.params.id]
        );
        if (existing.rows.length === 0) {
            return res.status(404).json({ message: 'Registration not found' });
        }
        const ownerId = existing.rows[0].STUDENT_ID;
        const isOwner = req.user.role === 'student' && req.user.personId === ownerId;
        if (req.user.role !== 'admin' && !isOwner) {
            return res.status(403).json({ message: 'You can only drop your own registrations.' });
        }

        await executeTx(`DELETE FROM REGISTRATION WHERE registration_id = :id`, [req.params.id]);
        res.json({ message: 'Registration deleted successfully' });
    } catch (err) {
        handleError(res, err);
    }
};
