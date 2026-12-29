// utils/accounts.js
// One place that knows how to create a person WITH a working login.
//
// Every route that adds a student, faculty member or admin goes through
// createUserAccount(), so nobody can be created without a USER_ACCOUNT row
// (a person with no account row can never log in).
const bcrypt = require('bcryptjs');
const { oracledb } = require('../config/db');

const MIN_PASSWORD_LENGTH = 6;
const BCRYPT_ROUNDS = 10;

// Returns an error message, or null when the password is acceptable.
function passwordProblem(password) {
    if (typeof password !== 'string' || password.length < MIN_PASSWORD_LENGTH) {
        return `Password must be at least ${MIN_PASSWORD_LENGTH} characters`;
    }
    if (password.length > 72) {
        // bcrypt silently ignores everything after 72 bytes
        return 'Password must be 72 characters or fewer';
    }
    return null;
}

// Emails are stored lower-case + trimmed so "Ali@x.com" and "ali@x.com" can't
// become two different people (login compares case-insensitively).
function cleanEmail(email) {
    return String(email || '').trim().toLowerCase();
}

// Creates PERSON + role row + USER_ACCOUNT on the given transaction connection
// (call it inside withTransaction). Returns { person_id, name, email, role }.
//   role === 'student' -> details: { session, level_term, dept_id }
//   role === 'faculty' -> details: { designation, dept_id }
//   role === 'admin'   -> details: {}
async function createUserAccount(conn, { name, email, password, role, details = {} }) {
    const passwordHash = await bcrypt.hash(password, BCRYPT_ROUNDS);
    const cleanName = String(name).trim();
    const mail = cleanEmail(email);

    const person = await conn.execute(
        `INSERT INTO PERSON (name, email) VALUES (:name, :email)
         RETURNING person_id INTO :id`,
        { name: cleanName, email: mail, id: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT } }
    );
    const personId = person.outBinds.id[0];

    if (role === 'student') {
        await conn.execute(
            `INSERT INTO STUDENT (student_id, student_session, level_term, dept_id)
             VALUES (:id, :sess, :level_term, :dept_id)`,
            { id: personId, sess: details.session || null, level_term: details.level_term || null, dept_id: details.dept_id }
        );
    } else if (role === 'faculty') {
        await conn.execute(
            `INSERT INTO FACULTY (faculty_id, designation, dept_id)
             VALUES (:id, :designation, :dept_id)`,
            { id: personId, designation: details.designation || null, dept_id: details.dept_id }
        );
    } else {
        await conn.execute(
            `INSERT INTO ADMIN (admin_id, access_level, joined_date)
             VALUES (:id, 'standard', SYSDATE)`,
            { id: personId }
        );
    }

    await conn.execute(
        `INSERT INTO USER_ACCOUNT (password_hash, role, person_id)
         VALUES (:hash, :role, :id)`,
        { hash: passwordHash, role, id: personId }
    );

    return { person_id: personId, name: cleanName, email: mail, role };
}

module.exports = { createUserAccount, passwordProblem, cleanEmail, MIN_PASSWORD_LENGTH };
