// config/db.js
require('dotenv').config();
const oracledb = require('oracledb');

oracledb.outFormat = oracledb.OUT_FORMAT_OBJECT;
oracledb.autoCommit = true;

let pool;

async function initPool() {
    pool = await oracledb.createPool({
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
        connectString: process.env.DB_CONNECT_STRING, // e.g. localhost:1521/XEPDB1
        poolMin: 2,
        poolMax: 10,
        poolIncrement: 1
    });
    console.log('Oracle connection pool created');
}

async function closePool() {
    if (pool) {
        await pool.close(10);
        console.log('Oracle connection pool closed');
    }
}

// Generic query executor - returns { rows, outBinds, ... }
async function execute(sql, binds = [], opts = {}) {
    let connection;
    try {
        connection = await pool.getConnection();
        const result = await connection.execute(sql, binds, { autoCommit: true, ...opts });
        return result;
    } finally {
        if (connection) {
            try {
                await connection.close();
            } catch (err) {
                console.error('Error closing connection:', err.message);
            }
        }
    }
}

// Runs a callback with a single connection + manual commit/rollback.
// Use this whenever an operation needs to write to more than one table
// atomically (e.g. creating a PERSON row, then a STUDENT row, then a
// USER_ACCOUNT row for login).
//
// Usage:
//   const result = await withTransaction(async (conn) => {
//       const r1 = await conn.execute(`INSERT INTO PERSON ... RETURNING person_id INTO :id`, {...});
//       const personId = r1.outBinds.id[0];
//       await conn.execute(`INSERT INTO STUDENT ...`, { student_id: personId, ... });
//       return personId;
//   });
async function withTransaction(callback) {
    const connection = await pool.getConnection();
    // Wrap execute so statements inside a transaction never auto-commit
    // individually (the global oracledb.autoCommit = true default would
    // otherwise commit each INSERT before we know the whole transaction
    // succeeded).
    const rawExecute = connection.execute.bind(connection);
    connection.execute = (sql, binds = [], opts = {}) =>
        rawExecute(sql, binds, { ...opts, autoCommit: false });
    try {
        const result = await callback(connection);
        await connection.commit();
        return result;
    } catch (err) {
        try {
            await connection.rollback();
        } catch (rollbackErr) {
            console.error('Rollback failed:', rollbackErr.message);
        }
        throw err;
    } finally {
        try {
            await connection.close();
        } catch (err) {
            console.error('Error closing connection:', err.message);
        }
    }
}

// Runs ONE data-changing statement (INSERT / UPDATE / DELETE, or a PL/SQL block
// that does DML) as an explicit transaction: COMMIT if it succeeds, ROLLBACK if it
// throws. Use this instead of execute() for every write; execute() is for reads.
async function executeTx(sql, binds = [], opts = {}) {
    return withTransaction((conn) => conn.execute(sql, binds, opts));
}

module.exports = { initPool, closePool, execute, executeTx, withTransaction, oracledb };
