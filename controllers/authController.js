// controllers/authController.js
const crypto = require('crypto');
const { normalizeLevelTerm, INVALID_MESSAGE } = require('../utils/levelTerm');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { execute, executeTx, withTransaction } = require('../config/db');
const handleError = require('../utils/handleError');
const { revokeToken, getOptionalUser, JWT_SECRET } = require('../middleware/auth');
const { createUserAccount, passwordProblem } = require('../utils/accounts');

const JWT_EXPIRES_IN = '2h';
const VALID_ROLES = ['student', 'faculty', 'admin'];

function signToken(user) {
    return jwt.sign(
        { personId: user.person_id, role: user.role, email: user.email, name: user.name, jti: crypto.randomUUID() },
        JWT_SECRET,
        { expiresIn: JWT_EXPIRES_IN }
    );
}

// POST /api/auth/register
// body: { name, email, password, role, dept_id?, session?, level_term? }
// SECURITY: public sign-up can only ever create STUDENT accounts. Creating a
// faculty or admin account requires the caller to be a logged-in admin
// (Authorization: Bearer <admin token>). Without this, anyone could register
// themselves as an admin.
// dept_id is required for student/faculty, ignored for admin.
// session/level_term are only used for role === 'student'.
exports.register = async (req, res) => {
    try {
        const { name, email, password, role, dept_id, session } = req.body;

        if (!name || !email || !password || !role) {
            return res.status(400).json({ message: 'name, email, password and role are required' });
        }
        if (!VALID_ROLES.includes(role)) {
            return res.status(400).json({ message: `role must be one of: ${VALID_ROLES.join(', ')}` });
        }
        const level_term = normalizeLevelTerm(req.body.level_term);
        if (level_term === undefined) {
            return res.status(400).json({ message: INVALID_MESSAGE });
        }
        if (role !== 'student') {
            const caller = getOptionalUser(req);
            if (!caller || caller.role !== 'admin') {
                return res.status(403).json({ message: 'Only an administrator can create faculty or admin accounts.' });
            }
        }
        const pwProblem = passwordProblem(password);
        if (pwProblem) {
            return res.status(400).json({ message: pwProblem });
        }
        if (role !== 'admin' && !dept_id) {
            return res.status(400).json({ message: 'dept_id is required for student and faculty accounts' });
        }

        // PERSON + role row + USER_ACCOUNT in one transaction (see utils/accounts.js)
        const newUser = await withTransaction((conn) =>
            createUserAccount(conn, { name, email, password, role, details: { session, level_term, dept_id, designation: req.body.designation } })
        );

        if (role !== 'student') {
            // Admin created this account for someone else: don't issue a token.
            return res.status(201).json({ user: newUser });
        }
        const token = signToken(newUser);
        res.status(201).json({ token, user: newUser });
    } catch (err) {
        if (err.errorNum === 1) { // ORA-00001: unique constraint (email already used)
            return res.status(409).json({ message: 'An account with this email already exists' });
        }
        handleError(res, err);
    }
};

// POST /api/auth/login
// body: { email, password }
exports.login = async (req, res) => {
    try {
        const { email, password } = req.body;

        if (!email || !password) {
            return res.status(400).json({ message: 'Email and password are required' });
        }

        // Join PERSON + USER_ACCOUNT to get the stored hash + role for this email
        const result = await execute(
            `SELECT p.person_id, p.name, p.email, u.password_hash, u.role
             FROM PERSON p
             JOIN USER_ACCOUNT u ON u.person_id = p.person_id
             WHERE LOWER(p.email) = LOWER(:email)`,
            [email]
        );

        if (result.rows.length === 0) {
            // Same generic message whether the email doesn't exist or the
            // password is wrong — don't reveal which one, for security.
            return res.status(401).json({ message: 'Invalid email or password' });
        }

        const user = result.rows[0];
        const passwordMatches = await bcrypt.compare(password, user.PASSWORD_HASH);

        if (!passwordMatches) {
            return res.status(401).json({ message: 'Invalid email or password' });
        }

        const userInfo = {
            person_id: user.PERSON_ID,
            name: user.NAME,
            email: user.EMAIL,
            role: user.ROLE
        };
        const token = signToken(userInfo);

        res.json({ token, user: userInfo });
    } catch (err) {
        handleError(res, err);
    }
};


exports.logout = (req, res) => {
    revokeToken(req.user.jti);
    res.json({ message: 'Logged out successfully' });
};


exports.changePassword = async (req, res) => {
    try {
        const { current_password, new_password } = req.body;
        if (!current_password || !new_password) {
            return res.status(400).json({ message: 'current_password and new_password are required' });
        }
        const problem = passwordProblem(new_password);
        if (problem) return res.status(400).json({ message: problem });
        if (current_password === new_password) {
            return res.status(400).json({ message: 'The new password must be different from the current one' });
        }

        const result = await execute(
            `SELECT password_hash FROM USER_ACCOUNT WHERE person_id = :id`,
            [req.user.personId]
        );
        if (result.rows.length === 0) {
            return res.status(404).json({ message: 'Account not found' });
        }
        const ok = await bcrypt.compare(current_password, result.rows[0].PASSWORD_HASH);
        if (!ok) {
            // 400, not 401: the frontend treats every 401 as "session expired" and logs the user out.
            return res.status(400).json({ message: 'Current password is incorrect' });
        }

        const hash = await bcrypt.hash(new_password, 10);
        await executeTx(
            `UPDATE USER_ACCOUNT SET password_hash = :hash WHERE person_id = :id`,
            { hash, id: req.user.personId }
        );
        revokeToken(req.user.jti);
        res.json({ message: 'Password changed. Please log in again with your new password.' });
    } catch (err) {
        handleError(res, err);
    }
};
