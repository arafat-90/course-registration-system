// utils/levelTerm.js
// Level-term is stored everywhere in the "LiTj" format, e.g. L3T1 = Level 3,
// Term 1. Levels are 1-4 and terms are 1-2. This helper accepts the common
// ways people type it ("3-1", "l3t1", "L3-T1", "3T1") and returns the
// canonical form, so the database never ends up with mixed formats.
const PATTERN = /^L?\s*([1-4])\s*[-\s]?\s*T?\s*([1-2])$/;

const LEVEL_TERMS = [];
for (let l = 1; l <= 4; l++) for (let t = 1; t <= 2; t++) LEVEL_TERMS.push(`L${l}T${t}`);

// Returns:
//   null       -> nothing supplied (empty / undefined / null)
//   'L3T1'     -> valid, canonical
//   undefined  -> supplied but not a valid level-term
function normalizeLevelTerm(value) {
    if (value === undefined || value === null || String(value).trim() === '') return null;
    const m = PATTERN.exec(String(value).trim().toUpperCase());
    return m ? `L${m[1]}T${m[2]}` : undefined;
}

const INVALID_MESSAGE = 'Level-term must look like L3T1 (level 1-4, term 1-2).';

module.exports = { normalizeLevelTerm, LEVEL_TERMS, INVALID_MESSAGE };
