const router = require('express').Router();
const ctrl = require('../controllers/courseClassController');
const { requireRole } = require('../middleware/auth');

// Everyone authenticated can see which classes are offered; only admins
// schedule/cancel a class (assigning a faculty, room and routine).
router.get('/', ctrl.getAllClasses);
router.get('/:id', ctrl.getClassById);
router.post('/', requireRole('admin'), ctrl.createClass);
router.put('/:id', requireRole('admin'), ctrl.updateClass);
router.delete('/:id', requireRole('admin'), ctrl.deleteClass);

module.exports = router;
