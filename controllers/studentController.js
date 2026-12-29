// controllers/studentController.js
// Students now live across two tables: PERSON (name/email, shared with
// faculty/admin) and STUDENT (student-only fields). Reads join the two;
// writes touch both inside a transaction.
const { execute, executeTx, withTransaction } = require('../config/db');
const handleError = require('../utils/handleError');
const { normalizeLevelTerm, INVALID_MESSAGE } = require('../utils/levelTerm');
const { createUserAccount, passwordProblem } = require('../utils/accounts');

const SELECT_STUDENT = `
    SELECT s.student_id, p.name, p.email, s.student_session AS "SESSION", s.level_term,
           s.dept_id, d.dept_name
    FROM STUDENT s
    JOIN PERSON p ON p.person_id = s.student_id
    JOIN DEPARTMENT d ON d.dept_id = s.dept_id
`;

exports.getAllStudents = async (req, res) => {
    try {
        const result = await execute(`${SELECT_STUDENT} ORDER BY s.student_id`);
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

exports.getStudentById = async (req, res) => {
    try {
        const targetId = Number(req.params.id);
        const isOwner = req.user.role === 'student' && req.user.personId === targetId;
        const isStaff = req.user.role === 'admin' || req.user.role === 'faculty';
        if (!isOwner && !isStaff) {
            return res.status(403).json({ message: 'You can only view your own student record.' });
        }

        const result = await execute(
            `${SELECT_STUDENT} WHERE s.student_id = :id`,
            [req.params.id]
        );
        if (result.rows.length === 0) {
            return res.status(404).json({ message: 'Student not found' });
        }
        res.json(result.rows[0]);
    } catch (err) {
        handleError(res, err);
    }
};

// Admin adds a student. Creates PERSON + STUDENT + USER_ACCOUNT in one
// transaction, using the initial password the admin typed in, so the student
// can log in straight away (and can then change it via
// POST /api/auth/change-password).
exports.createStudent = async (req, res) => {
    try {
        const { name, email, session, dept_id, password } = req.body;
        if (!name || !email || !dept_id) {
            return res.status(400).json({ message: 'name, email and dept_id are required' });
        }
        const pwProblem = passwordProblem(password);
        if (pwProblem) return res.status(400).json({ message: pwProblem });
        const level_term = normalizeLevelTerm(req.body.level_term);
        if (level_term === undefined) return res.status(400).json({ message: INVALID_MESSAGE });

        const user = await withTransaction((conn) =>
            createUserAccount(conn, { name, email, password, role: 'student', details: { session, level_term, dept_id } })
        );

        res.status(201).json({ student_id: user.person_id, message: 'Student added — they can now log in with the password you set' });
    } catch (err) {
        if (err.errorNum === 1) {
            return res.status(409).json({ message: 'A person with this email already exists' });
        }
        handleError(res, err);
    }
};

exports.updateStudent = async (req, res) => {
    try {
        const targetId = Number(req.params.id);
        const isOwner = req.user.role === 'student' && req.user.personId === targetId;
        if (req.user.role !== 'admin' && !isOwner) {
            return res.status(403).json({ message: 'You can only update your own student record.' });
        }
        // A student updating their own record can change name/email only.
        // Department, session and level-term decide which courses the student
        // may register for, so those stay admin-only (otherwise a student could
        // simply edit their level-term to unlock any course).
        const { name, email } = req.body;
        const isAdmin = req.user.role === 'admin';
        const level_term = isAdmin ? normalizeLevelTerm(req.body.level_term) : null;
        if (level_term === undefined) return res.status(400).json({ message: INVALID_MESSAGE });

        await withTransaction(async (conn) => {
            await conn.execute(
                `UPDATE PERSON SET name = :name, email = :email WHERE person_id = :id`,
                { name, email, id: req.params.id }
            );
            if (isAdmin) {
                const { session, dept_id } = req.body;
                await conn.execute(
                    `UPDATE STUDENT SET student_session = :sess, level_term = :level_term, dept_id = :dept_id
                     WHERE student_id = :id`,
                    { sess: session || null, level_term: level_term || null, dept_id, id: req.params.id }
                );
            }
        });
        res.json({ message: 'Student updated successfully' });
    } catch (err) {
        handleError(res, err);
    }
};

// Deleting the PERSON row cascades to STUDENT (and USER_ACCOUNT / PERSONAL_INFO
// if present) via ON DELETE CASCADE.
exports.deleteStudent = async (req, res) => {
    try {
        const result = await executeTx(
            `DELETE FROM PERSON WHERE person_id = :id AND person_id IN (SELECT student_id FROM STUDENT)`,
            [req.params.id]
        );
        if (result.rowsAffected === 0) {
            return res.status(404).json({ message: 'Student not found' });
        }
        res.json({ message: 'Student deleted successfully' });
    } catch (err) {
        handleError(res, err);
    }
};

// GET /api/students/:id/cgpa
// Calls the fn_calculate_student_cgpa stored function (schema.sql section 5.3).
// Ownership-checked the same way as getStudentById: staff can check anyone,
// a student can only check their own CGPA.
exports.getStudentCgpa = async (req, res) => {
    try {
        const targetId = Number(req.params.id);
        const isOwner = req.user.role === 'student' && req.user.personId === targetId;
        const isStaff = req.user.role === 'admin' || req.user.role === 'faculty';
        if (!isOwner && !isStaff) {
            return res.status(403).json({ message: 'You can only view your own CGPA.' });
        }

        const result = await execute(
            `SELECT fn_calculate_student_cgpa(:id) AS cgpa FROM DUAL`,
            [req.params.id]
        );
        res.json({ student_id: targetId, cgpa: result.rows[0].CGPA });
    } catch (err) {
        handleError(res, err);
    }
};
