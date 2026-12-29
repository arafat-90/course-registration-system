const router = require('express').Router();
const ctrl = require('../controllers/facultyController');
const { requireRole } = require('../middleware/auth');

// Any authenticated user can browse the faculty directory (needed for
// course/class dropdowns), but only admins can manage faculty records.
router.get('/', ctrl.getAllFaculty);
router.get('/:id', ctrl.getFacultyById);
router.post('/', requireRole('admin'), ctrl.createFaculty);
router.put('/:id', requireRole('admin'), ctrl.updateFaculty);
router.delete('/:id', requireRole('admin'), ctrl.deleteFaculty);

module.exports = router;
