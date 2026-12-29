const router = require('express').Router();
const ctrl = require('../controllers/profileController');

// Always about the logged-in user (taken from the token, never from the URL).
router.get('/', ctrl.getMyProfile);
router.put('/', ctrl.updateMyProfile);

module.exports = router;
