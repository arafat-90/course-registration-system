// routes/authRoutes.js
const router = require('express').Router();
const ctrl = require('../controllers/authController');
const { authenticateToken } = require('../middleware/auth');

router.post('/login', ctrl.login);
router.post('/register', ctrl.register);
router.post('/logout', authenticateToken, ctrl.logout);
router.post('/change-password', authenticateToken, ctrl.changePassword);

module.exports = router;
