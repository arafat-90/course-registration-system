const router = require('express').Router();
const ctrl = require('../controllers/studentController');
const { requireRole } = require('../middleware/auth');

// Listing/browsing the student directory is for staff only.
router.get('/', requireRole('admin', 'faculty'), ctrl.getAllStudents);
// A single student record: staff can view anyone; a student can view
// only their own record (ownership check happens inside the controller,
// since it needs to compare :id against req.user.personId).
router.get('/:id', ctrl.getStudentById);
router.get('/:id/cgpa', ctrl.getStudentCgpa);
router.post('/', requireRole('admin'), ctrl.createStudent);
router.put('/:id', ctrl.updateStudent); // admin, or the student themself (checked in controller)
router.delete('/:id', requireRole('admin'), ctrl.deleteStudent);

module.exports = router;
