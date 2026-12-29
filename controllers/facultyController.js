// controllers/facultyController.js
const { execute, executeTx, withTransaction } = require('../config/db');
const handleError = require('../utils/handleError');
const { createUserAccount, passwordProblem } = require('../utils/accounts');

const SELECT_FACULTY = `
    SELECT f.faculty_id, p.name, p.email, f.designation, f.dept_id, d.dept_name
    FROM FACULTY f
    JOIN PERSON p ON p.person_id = f.faculty_id
    JOIN DEPARTMENT d ON d.dept_id = f.dept_id
`;

exports.getAllFaculty = async (req, res) => {
    try {
        const result = await execute(`${SELECT_FACULTY} ORDER BY f.faculty_id`);
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

exports.getFacultyById = async (req, res) => {
    try {
        const result = await execute(
            `${SELECT_FACULTY} WHERE f.faculty_id = :id`,
            [req.params.id]
        );
        if (result.rows.length === 0) {
            return res.status(404).json({ message: 'Faculty not found' });
        }
        res.json(result.rows[0]);
    } catch (err) {
        handleError(res, err);
    }
};

// Admin adds a faculty member. Creates PERSON + FACULTY + USER_ACCOUNT in one
// transaction with the initial password the admin typed in.
exports.createFaculty = async (req, res) => {
    try {
        const { name, email, designation, dept_id, password } = req.body;
        if (!name || !email || !dept_id) {
            return res.status(400).json({ message: 'name, email and dept_id are required' });
        }
        const pwProblem = passwordProblem(password);
        if (pwProblem) return res.status(400).json({ message: pwProblem });

        const user = await withTransaction((conn) =>
            createUserAccount(conn, { name, email, password, role: 'faculty', details: { designation, dept_id } })
        );

        res.status(201).json({ faculty_id: user.person_id, message: 'Faculty member added — they can now log in with the password you set' });
    } catch (err) {
        if (err.errorNum === 1) {
            return res.status(409).json({ message: 'A person with this email already exists' });
        }
        handleError(res, err);
    }
};

exports.updateFaculty = async (req, res) => {
    try {
        const { name, email, designation, dept_id } = req.body;

        // A faculty member may only teach courses of their own department, so
        // they cannot be moved while they still teach another department's courses.
        if (dept_id !== undefined) {
            const clash = await execute(
                `SELECT COUNT(*) AS n
                 FROM COURSE_CLASS cc JOIN COURSE co ON co.course_code = cc.course_code
                 WHERE cc.faculty_id = :id AND co.dept_id != :dept_id`,
                { id: req.params.id, dept_id }
            );
            if (clash.rows[0].N > 0) {
                return res.status(409).json({ message: 'This faculty member teaches classes in their current department. Remove or reassign those classes before changing the department.' });
            }
        }
        await withTransaction(async (conn) => {
            await conn.execute(
                `UPDATE PERSON SET name = :name, email = :email WHERE person_id = :id`,
                { name, email, id: req.params.id }
            );
            await conn.execute(
                `UPDATE FACULTY SET designation = :designation, dept_id = :dept_id
                 WHERE faculty_id = :id`,
                { designation: designation || null, dept_id, id: req.params.id }
            );
        });
        res.json({ message: 'Faculty updated successfully' });
    } catch (err) {
        handleError(res, err);
    }
};

exports.deleteFaculty = async (req, res) => {
    try {
        const result = await executeTx(
            `DELETE FROM PERSON WHERE person_id = :id AND person_id IN (SELECT faculty_id FROM FACULTY)`,
            [req.params.id]
        );
        if (result.rowsAffected === 0) {
            return res.status(404).json({ message: 'Faculty not found' });
        }
        res.json({ message: 'Faculty deleted successfully' });
    } catch (err) {
        handleError(res, err);
    }
};
