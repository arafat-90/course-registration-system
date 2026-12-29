// middleware/auth.js
const jwt = require('jsonwebtoken');

// No fallback secret: a hardcoded default would let anyone forge tokens if
// .env were ever missing. Fail loudly at startup instead.
const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET || JWT_SECRET.length < 16) {
    throw new Error('JWT_SECRET is missing or too short (min 16 chars). Set it in your .env file.');
}

// Tracks tokens that have been explicitly logged out, by their unique jti
// (JWT ID). A token is only ever added here by /api/auth/logout. This is
// an in-memory set, so it resets if the server restarts — fine for this
// project's scope; a production system would back this with a DB table
// or Redis so revocations survive a restart / work across multiple servers.
const revokedTokenIds = new Set();

function revokeToken(jti) {
    if (jti) revokedTokenIds.add(jti);
}

// Verifies the "Authorization: Bearer <token>" header and attaches
// { personId, role, name, email, jti } to req.user. Rejects the request
// with 401 if the token is missing/invalid, or if it was logged out.
function authenticateToken(req, res, next) {
    const header = req.headers['authorization'] || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;

    if (!token) {
        return res.status(401).json({ message: 'Authentication required. Please log in.' });
    }

    jwt.verify(token, JWT_SECRET, (err, payload) => {
        if (err) {
            return res.status(401).json({ message: 'Session expired or invalid. Please log in again.' });
        }
        if (payload.jti && revokedTokenIds.has(payload.jti)) {
            return res.status(401).json({ message: 'You have been logged out. Please log in again.' });
        }
        req.user = payload;
        next();
    });
}

// Restricts a route to one or more roles, e.g. requireRole('admin')
// or requireRole('admin', 'faculty'). Must run after authenticateToken.
function requireRole(...roles) {
    return (req, res, next) => {
        if (!req.user || !roles.includes(req.user.role)) {
            return res.status(403).json({ message: 'You do not have permission to perform this action.' });
        }
        next();
    };
}

// Like authenticateToken, but never rejects: returns the token payload if a
// valid, non-revoked Bearer token is present, otherwise null. Used by routes
// that are public but behave differently for logged-in admins (register).
function getOptionalUser(req) {
    const header = req.headers['authorization'] || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;
    if (!token) return null;
    try {
        const payload = jwt.verify(token, JWT_SECRET);
        if (payload.jti && revokedTokenIds.has(payload.jti)) return null;
        return payload;
    } catch {
        return null;
    }
}

module.exports = { authenticateToken, getOptionalUser, requireRole, revokeToken, JWT_SECRET };
