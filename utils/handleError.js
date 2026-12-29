// utils/handleError.js
// Central error responder. Logs the real error on the server, but only sends
// the client a safe, generic message (raw Oracle errors leak table/constraint
// names). Common, user-fixable database errors get a friendly status code.
module.exports = function handleError(res, err) {
    console.error(err);
    // Application errors raised by our own triggers (RAISE_APPLICATION_ERROR,
    // ORA-20000..20999) carry a message written for the user — pass it through.
    if (err && err.errorNum >= 20000 && err.errorNum <= 20999) {
        const m = /ORA-\d+:\s*([^\n]+)/.exec(err.message || '');
        return res.status(400).json({ message: m ? m[1] : 'The request breaks a business rule.' });
    }
    switch (err && err.errorNum) {
        case 2290:  // ORA-02290 check constraint violated
            return res.status(400).json({ message: 'A value is not allowed (e.g. level-term must look like L3T1).' });
        case 1:     // ORA-00001 unique constraint
            return res.status(409).json({ message: 'A record with these details already exists.' });
        case 2291:  // ORA-02291 parent key not found
            return res.status(400).json({ message: 'A referenced record (e.g. department, course or faculty) does not exist.' });
        case 2292:  // ORA-02292 child records exist
            return res.status(409).json({ message: 'This record is still referenced by other records and cannot be deleted.' });
        case 1400:  // ORA-01400 cannot insert NULL
            return res.status(400).json({ message: 'A required field is missing.' });
        case 1722:  // ORA-01722 invalid number
        case 1858:  // ORA-01858 non-numeric where date expected
            return res.status(400).json({ message: 'One of the values has an invalid format.' });
    }
    return res.status(500).json({ message: 'Internal server error' });
};
