// controllers/courseClassController.js
// A COURSE_CLASS is one offering of a COURSE in a given academic year AND half
// of the year (offering_period: JAN-JUN or JUL-DEC) -- the course itself fixes
// the level-term. It is taught by one FACULTY member and optionally scheduled
// via a ROUTINE. The year alone can't tell two offerings apart: one batch can
// take a course in Jan-Jun 2026 and the next batch takes the same course in
// Jul-Dec 2026. Students register for a class_id, not a course_code directly.
const { execute, executeTx, oracledb } = require('../config/db');
const handleError = require('../utils/handleError');

const SELECT_CLASS = `
    SELECT cc.class_id, cc.course_code, co.title AS course_title,
           co.level_term, co.dept_id, d.dept_name,
           cc.faculty_id, p.name AS faculty_name,
           cc.academic_year, cc.offering_period,
           cc.routine_id
    FROM COURSE_CLASS cc
    JOIN COURSE co ON co.course_code = cc.course_code
    JOIN DEPARTMENT d ON d.dept_id = co.dept_id
    JOIN FACULTY f ON f.faculty_id = cc.faculty_id
    JOIN PERSON p ON p.person_id = f.faculty_id
`;

// academic_year must be a 4-digit year. Returns the number, or null if invalid.
function parseYear(v) {
    const y = Number(v);
    return Number.isInteger(y) && y >= 2000 && y <= 2100 ? y : null;
}

const PERIODS = ['JAN-JUN', 'JUL-DEC'];
const PERIOD_MESSAGE = 'offering_period must be JAN-JUN or JUL-DEC';

// Accepts "jan-jun", "Jan–Jun", "JUL_DEC" ... and returns the canonical value,
// or null when it isn't one of the two halves of the year.
function parsePeriod(v) {
    const p = String(v || '').trim().toUpperCase().replace(/[\u2013\u2014_\s]+/g, '-');
    return PERIODS.includes(p) ? p : null;
}

// A faculty member may only teach courses of their own department
// (a CSE teacher cannot be assigned an EEE course). Returns an error message,
// or null when the pairing is fine. The database has a matching trigger
// (trg_class_dept_match) as a second line of defence.
async function departmentMismatch(courseCode, facultyId) {
    const r = await execute(
        `SELECT co.dept_id AS course_dept, dc.dept_name AS course_dept_name,
                f.dept_id  AS faculty_dept, df.dept_name AS faculty_dept_name
         FROM COURSE co
         JOIN DEPARTMENT dc ON dc.dept_id = co.dept_id
         CROSS JOIN FACULTY f
         JOIN DEPARTMENT df ON df.dept_id = f.dept_id
         WHERE co.course_code = :code AND f.faculty_id = :fid`,
        { code: courseCode, fid: facultyId }
    );
    if (r.rows.length === 0) return { notFound: true };
    const row = r.rows[0];
    if (row.COURSE_DEPT !== row.FACULTY_DEPT) {
        return {
            message: `Department mismatch: ${courseCode} belongs to ${row.COURSE_DEPT_NAME}, ` +
                     `but this faculty member is in ${row.FACULTY_DEPT_NAME}. ` +
                     `Choose a faculty member from ${row.COURSE_DEPT_NAME}.`
        };
    }
    return null;
}

exports.getAllClasses = async (req, res) => {
    try {
        // A faculty member's Classes tab lists only the classes they teach.
        const mine = req.user.role === 'faculty';
        const result = await execute(`${SELECT_CLASS} ${mine ? 'WHERE cc.faculty_id = :fid' : ''} ORDER BY cc.academic_year DESC, CASE cc.offering_period WHEN 'JUL-DEC' THEN 0 ELSE 1 END,
                                  d.dept_name, co.level_term, cc.course_code, cc.class_id`, mine ? { fid: req.user.personId } : {});
        res.json(result.rows);
    } catch (err) {
        handleError(res, err);
    }
};

exports.getClassById = async (req, res) => {
    try {
        const result = await execute(`${SELECT_CLASS} WHERE cc.class_id = :id`, [req.params.id]);
        if (result.rows.length === 0) {
            return res.status(404).json({ message: 'Class not found' });
        }
        res.json(result.rows[0]);
    } catch (err) {
        handleError(res, err);
    }
};

exports.createClass = async (req, res) => {
    try {
        const { course_code, faculty_id, routine_id } = req.body;
        if (!course_code || !faculty_id || !req.body.academic_year || !req.body.offering_period) {
            return res.status(400).json({ message: 'course_code, faculty_id, academic_year and offering_period are required' });
        }
        const academic_year = parseYear(req.body.academic_year);
        if (academic_year === null) {
            return res.status(400).json({ message: 'academic_year must be a 4-digit year (2000-2100)' });
        }
        const offering_period = parsePeriod(req.body.offering_period);
        if (offering_period === null) {
            return res.status(400).json({ message: PERIOD_MESSAGE });
        }
        const mismatch = await departmentMismatch(course_code, faculty_id);
        if (mismatch && mismatch.notFound) {
            return res.status(400).json({ message: 'Course or faculty member does not exist.' });
        }
        if (mismatch) return res.status(400).json({ message: mismatch.message });

        const result = await executeTx(
            `INSERT INTO COURSE_CLASS (course_code, faculty_id, academic_year, offering_period, routine_id)
             VALUES (:course_code, :faculty_id, :academic_year, :offering_period, :routine_id)
             RETURNING class_id INTO :id`,
            {
                course_code, faculty_id, academic_year, offering_period, routine_id: routine_id || null,
                id: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT }
            }
        );
        res.status(201).json({ class_id: result.outBinds.id[0] });
    } catch (err) {
        if (err.errorNum === 1) {
            return res.status(409).json({ message: 'This faculty member already teaches this course in that year and period.' });
        }
        handleError(res, err);
    }
};

exports.updateClass = async (req, res) => {
    try {
        const { faculty_id, routine_id } = req.body;
        const academic_year = parseYear(req.body.academic_year);
        if (academic_year === null) {
            return res.status(400).json({ message: 'academic_year must be a 4-digit year (2000-2100)' });
        }
        const offering_period = parsePeriod(req.body.offering_period);
        if (offering_period === null) {
            return res.status(400).json({ message: PERIOD_MESSAGE });
        }
        const current = await execute(`SELECT course_code FROM COURSE_CLASS WHERE class_id = :id`, [req.params.id]);
        if (current.rows.length === 0) {
            return res.status(404).json({ message: 'Class not found' });
        }
        const mismatch = await departmentMismatch(current.rows[0].COURSE_CODE, faculty_id);
        if (mismatch && mismatch.notFound) {
            return res.status(400).json({ message: 'Faculty member does not exist.' });
        }
        if (mismatch) return res.status(400).json({ message: mismatch.message });

        const result = await executeTx(
            `UPDATE COURSE_CLASS
             SET faculty_id = :faculty_id, academic_year = :academic_year,
                 offering_period = :offering_period, routine_id = :routine_id
             WHERE class_id = :id`,
            { faculty_id, academic_year, offering_period, routine_id: routine_id || null, id: req.params.id }
        );
        if (result.rowsAffected === 0) {
            return res.status(404).json({ message: 'Class not found' });
        }
        res.json({ message: 'Class updated successfully' });
    } catch (err) {
        if (err.errorNum === 1) {
            return res.status(409).json({ message: 'This faculty member already teaches this course in that year and period.' });
        }
        handleError(res, err);
    }
};

exports.deleteClass = async (req, res) => {
    try {
        const result = await executeTx(`DELETE FROM COURSE_CLASS WHERE class_id = :id`, [req.params.id]);
        if (result.rowsAffected === 0) {
            return res.status(404).json({ message: 'Class not found' });
        }
        res.json({ message: 'Class deleted successfully' });
    } catch (err) {
        handleError(res, err);
    }
};
