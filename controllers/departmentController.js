// controllers/departmentController.js
const { execute, executeTx, oracledb } = require('../config/db');
const handleError = require('../utils/handleError');

// Public (sign-up form needs the list), so this stays minimal: id + name only.
exports.getAllDepartments = async (req, res) => {
    try {
        const result = await execute(`SELECT dept_id, dept_name FROM DEPARTMENT ORDER BY dept_name`);
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

exports.createDepartment = async (req, res) => {
    try {
        const dept_name = String(req.body.dept_name || '').trim();
        if (!dept_name) return res.status(400).json({ message: 'dept_name is required' });
        if (dept_name.length > 100) return res.status(400).json({ message: 'dept_name must be 100 characters or fewer' });
        const result = await executeTx(
            `INSERT INTO DEPARTMENT (dept_name) VALUES (:dept_name)
             RETURNING dept_id INTO :id`,
            { dept_name, id: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT } }
        );
        res.status(201).json({ dept_id: result.outBinds.id[0] });
    } catch (err) {
        if (err.errorNum === 1) {
            return res.status(409).json({ message: 'A department with this name already exists' });
        }
        handleError(res, err);
    }
};

exports.updateDepartment = async (req, res) => {
    try {
        const dept_name = String(req.body.dept_name || '').trim();
        if (!dept_name) return res.status(400).json({ message: 'dept_name is required' });
        const result = await executeTx(
            `UPDATE DEPARTMENT SET dept_name = :dept_name WHERE dept_id = :id`,
            { dept_name, id: req.params.id }
        );
        if (result.rowsAffected === 0) return res.status(404).json({ message: 'Department not found' });
        res.json({ message: 'Department updated successfully' });
    } catch (err) {
        if (err.errorNum === 1) {
            return res.status(409).json({ message: 'A department with this name already exists' });
        }
        handleError(res, err);
    }
};

// A department is NOT cascade-deleted: removing it would wipe out its students,
// faculty and courses. It can only be deleted once it is empty.
exports.deleteDepartment = async (req, res) => {
    try {
        const usage = await execute(
            `SELECT (SELECT COUNT(*) FROM STUDENT WHERE dept_id = :id) AS students,
                    (SELECT COUNT(*) FROM FACULTY WHERE dept_id = :id) AS faculty,
                    (SELECT COUNT(*) FROM COURSE  WHERE dept_id = :id) AS courses
             FROM DUAL`,
            { id: req.params.id }
        );
        const u = usage.rows[0];
        if (u.STUDENTS + u.FACULTY + u.COURSES > 0) {
            return res.status(409).json({
                message: `This department still has ${u.STUDENTS} student(s), ${u.FACULTY} faculty and ` +
                         `${u.COURSES} course(s). Move or delete them first.`
            });
        }
        const result = await executeTx(`DELETE FROM DEPARTMENT WHERE dept_id = :id`, { id: req.params.id });
        if (result.rowsAffected === 0) return res.status(404).json({ message: 'Department not found' });
        res.json({ message: 'Department deleted successfully' });
    } catch (err) {
        handleError(res, err);
    }
};
