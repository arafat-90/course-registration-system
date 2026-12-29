// controllers/profileController.js
// "My profile" for the logged-in student / faculty / admin: name, email, role
// details (department, level-term, designation ...) and the PERSONAL_INFO row.
const { execute, withTransaction } = require('../config/db');
const handleError = require('../utils/handleError');

const CONTACT_RE = /^[0-9+\-\s()]{5,20}$/;

async function loadProfile(personId, role) {
    let base;
    if (role === 'student') {
        base = await execute(
            `SELECT p.person_id, p.name, p.email, s.student_session AS "SESSION", s.level_term,
                    s.dept_id, d.dept_name
             FROM PERSON p
             JOIN STUDENT s ON s.student_id = p.person_id
             JOIN DEPARTMENT d ON d.dept_id = s.dept_id
             WHERE p.person_id = :id`, [personId]);
    } else if (role === 'faculty') {
        base = await execute(
            `SELECT p.person_id, p.name, p.email, f.designation, f.dept_id, d.dept_name
             FROM PERSON p
             JOIN FACULTY f ON f.faculty_id = p.person_id
             JOIN DEPARTMENT d ON d.dept_id = f.dept_id
             WHERE p.person_id = :id`, [personId]);
    } else {
        base = await execute(
            `SELECT p.person_id, p.name, p.email FROM PERSON p WHERE p.person_id = :id`, [personId]);
    }
    if (base.rows.length === 0) return null;

    // permanent_address is a CLOB: read it as a plain string
    const info = await execute(
        `SELECT contact, blood_group, DBMS_LOB.SUBSTR(permanent_address, 1000, 1) AS permanent_address,
                emergency_contact
         FROM PERSONAL_INFO WHERE person_id = :id`, [personId]);

    return { role, ...base.rows[0], ...(info.rows[0] || { CONTACT: null, BLOOD_GROUP: null, PERMANENT_ADDRESS: null, EMERGENCY_CONTACT: null }) };
}

// GET /api/profile
exports.getMyProfile = async (req, res) => {
    try {
        const profile = await loadProfile(req.user.personId, req.user.role);
        if (!profile) return res.status(404).json({ message: 'Profile not found' });
        res.json(profile);
    } catch (err) {
        handleError(res, err);
    }
};

// PUT /api/profile  -- editable personal details only. Name, email, department
// and level-term stay admin-managed (level-term/department decide eligibility).
exports.updateMyProfile = async (req, res) => {
    try {
        const clean = v => (v === undefined || v === null || String(v).trim() === '') ? null : String(v).trim();
        const contact = clean(req.body.contact);
        const emergency = clean(req.body.emergency_contact);
        const blood = clean(req.body.blood_group);
        const address = clean(req.body.permanent_address);

        if (contact && !CONTACT_RE.test(contact)) {
            return res.status(400).json({ message: 'Contact number looks invalid.' });
        }
        if (emergency && !CONTACT_RE.test(emergency)) {
            return res.status(400).json({ message: 'Emergency contact looks invalid.' });
        }
        if (blood && blood.length > 10) {
            return res.status(400).json({ message: 'Blood group is too long.' });
        }
        if (address && address.length > 1000) {
            return res.status(400).json({ message: 'Address must be 1000 characters or fewer.' });
        }

        await withTransaction(async (conn) => {
            const upd = await conn.execute(
                `UPDATE PERSONAL_INFO
                 SET contact = :contact, blood_group = :blood, permanent_address = :address,
                     emergency_contact = :emergency
                 WHERE person_id = :id`,
                { contact, blood, address, emergency, id: req.user.personId }
            );
            if (upd.rowsAffected === 0) {
                await conn.execute(
                    `INSERT INTO PERSONAL_INFO (contact, blood_group, permanent_address, emergency_contact, person_id)
                     VALUES (:contact, :blood, :address, :emergency, :id)`,
                    { contact, blood, address, emergency, id: req.user.personId }
                );
            }
        });
        res.json({ message: 'Personal info saved' });
    } catch (err) {
        handleError(res, err);
    }
};
