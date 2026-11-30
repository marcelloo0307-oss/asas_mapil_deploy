const express = require('express');
const router = express.Router();
const dashboardController = require('../controllers/dashboardController');
const { protect, authorize } = require('../middleware/auth');

router.get('/seller', protect, authorize('penjual'), dashboardController.getSellerDashboard);

module.exports = router;

