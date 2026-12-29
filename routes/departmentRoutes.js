const router = require('express').Router();
const ctrl = require('../controllers/departmentController');
const { authenticateToken, requireRole } = require('../middleware/auth');

// GET is intentionally public — the sign-up form needs the department
// list before the user has a token. Creating, renaming and deleting a
// department are admin actions, so they require login + the admin role.
router.get('/', ctrl.getAllDepartments);
router.post('/', authenticateToken, requireRole('admin'), ctrl.createDepartment);
router.put('/:id', authenticateToken, requireRole('admin'), ctrl.updateDepartment);
router.delete('/:id', authenticateToken, requireRole('admin'), ctrl.deleteDepartment);

module.exports = router;
