// controllers/courseController.js
const { execute, executeTx } = require('../config/db');
const handleError = require('../utils/handleError');
const { normalizeLevelTerm, INVALID_MESSAGE } = require('../utils/levelTerm');

const SELECT_COURSE = `
    SELECT c.course_code, c.title, c.credit, c.level_term, c.dept_id, d.dept_name
    FROM COURSE c
    JOIN DEPARTMENT d ON d.dept_id = c.dept_id
`;

exports.getAllCourses = async (req, res) => {
    try {
        const result = await execute(`${SELECT_COURSE} ORDER BY c.course_code`);
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

exports.getCourseById = async (req, res) => {
    try {
        const result = await execute(
            `${SELECT_COURSE} WHERE c.course_code = :code`,
            [req.params.id]
        );
        if (result.rows.length === 0) {
            return res.status(404).json({ message: 'Course not found' });
        }
        res.json(result.rows[0]);
    } catch (err) {
        handleError(res, err);
    }
};

exports.createCourse = async (req, res) => {
    try {
        const { course_code, title, credit, dept_id } = req.body;
        if (!course_code || !title || !credit || !dept_id) {
            return res.status(400).json({ message: 'course_code, title, credit and dept_id are required' });
        }
        const level_term = normalizeLevelTerm(req.body.level_term);
        if (level_term === undefined) return res.status(400).json({ message: INVALID_MESSAGE });
        if (level_term === null) {
            return res.status(400).json({ message: 'level_term is required so students can be matched to the course (e.g. L3T1).' });
        }
        await executeTx(
            `INSERT INTO COURSE (course_code, title, credit, level_term, dept_id)
             VALUES (:course_code, :title, :credit, :level_term, :dept_id)`,
            { course_code: String(course_code).trim().toUpperCase(), title, credit, level_term, dept_id }
        );
        res.status(201).json({ course_code: String(course_code).trim().toUpperCase() });
    } catch (err) {
        if (err.errorNum === 1) {
            return res.status(409).json({ message: 'A course with this code already exists' });
        }
        handleError(res, err);
    }
};

exports.updateCourse = async (req, res) => {
    try {
        const { title, credit, dept_id } = req.body;
        const level_term = normalizeLevelTerm(req.body.level_term);
        if (level_term === undefined) return res.status(400).json({ message: INVALID_MESSAGE });

        // Moving a course to another department would leave existing classes
        // taught by faculty from the old department.
        if (dept_id !== undefined) {
            const clash = await execute(
                `SELECT COUNT(*) AS n
                 FROM COURSE_CLASS cc JOIN FACULTY f ON f.faculty_id = cc.faculty_id
                 WHERE cc.course_code = :code AND f.dept_id != :dept_id`,
                { code: req.params.id, dept_id }
            );
            if (clash.rows[0].N > 0) {
                return res.status(409).json({ message: 'This course has classes taught by faculty from its current department. Remove or reassign those classes before changing the department.' });
            }
        }
        const result = await executeTx(
            `UPDATE COURSE
             SET title = :title, credit = :credit, level_term = :level_term, dept_id = :dept_id
             WHERE course_code = :code`,
            { title, credit, level_term, dept_id, code: req.params.id }
        );
        if (result.rowsAffected === 0) {
            return res.status(404).json({ message: 'Course not found' });
        }
        res.json({ message: 'Course updated successfully' });
    } catch (err) {
        handleError(res, err);
    }
};

exports.deleteCourse = async (req, res) => {
    try {
        const result = await executeTx(
            `DELETE FROM COURSE WHERE course_code = :code`,
            [req.params.id]
        );
        if (result.rowsAffected === 0) {
            return res.status(404).json({ message: 'Course not found' });
        }
        res.json({ message: 'Course deleted successfully' });
    } catch (err) {
        handleError(res, err);
    }
};
