const router = require('express').Router();
const ctrl = require('../controllers/courseController');
const { requireRole } = require('../middleware/auth');

// Everyone authenticated can browse the course catalog; only admins
// manage the curriculum (create/edit/remove courses).
router.get('/', ctrl.getAllCourses);
router.get('/:id', ctrl.getCourseById);
router.post('/', requireRole('admin'), ctrl.createCourse);
router.put('/:id', requireRole('admin'), ctrl.updateCourse);
router.delete('/:id', requireRole('admin'), ctrl.deleteCourse);

module.exports = router;
