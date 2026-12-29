// routes/reportRoutes.js
const router = require('express').Router();
const ctrl = require('../controllers/reportController');
const { requireRole } = require('../middleware/auth');

// Analytics are a staff capability — students don't need aggregate views
// across everyone's data.
router.get('/course-enrollment', requireRole('admin', 'faculty'), ctrl.courseEnrollment);
router.get('/faculty-load', requireRole('admin', 'faculty'), ctrl.facultyLoad);
router.get('/department-students', requireRole('admin', 'faculty'), ctrl.departmentStudentCounts);
router.get('/grade-audit-log', requireRole('admin'), ctrl.gradeAuditLog);

module.exports = router;
