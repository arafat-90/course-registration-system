const router = require('express').Router();
const ctrl = require('../controllers/registrationController');
const { requireRole } = require('../middleware/auth');

// Seeing every registration in the system is a staff-only capability.
router.get('/', requireRole('admin', 'faculty'), ctrl.getAllRegistrations);
// Single record / by-student views: ownership is checked inside the
// controller (a student may only see their own registrations).
router.get('/available/:studentId', ctrl.getAvailableClasses);
router.get('/:id', ctrl.getRegistrationById);
router.get('/student/:studentId', ctrl.getRegistrationsByStudent);
// Registering: students register themselves; admins can register anyone
// (checked inside the controller, since it depends on req.body.student_id).
router.post('/', requireRole('student', 'admin'), ctrl.createRegistration);
// Approving / rejecting a registration request is an admin-only decision.
router.put('/:id/approve', requireRole('admin'), ctrl.approveRegistration);
router.put('/:id/reject', requireRole('admin'), ctrl.rejectRegistration);
// Only staff can assign grades — a student cannot grade themselves.
router.put('/:id', requireRole('faculty', 'admin'), ctrl.updateRegistrationGrade);
// Dropping a class: a student may drop their own registration; admin may
// drop anyone's (ownership checked inside the controller).
router.delete('/:id', requireRole('student', 'admin'), ctrl.deleteRegistration);

module.exports = router;
