const express = require('express');
const router = express.Router();
const orderController = require('../controllers/orderController');
const { protect, authorize } = require('../middleware/auth');

// Pembeli
router.post('/', protect, authorize('pembeli'), orderController.createOrder);
router.get('/my-orders', protect, authorize('pembeli'), orderController.getMyBuyerOrders);

// Penjual
router.get('/store-orders', protect, authorize('penjual'), orderController.getStoreOrders);
router.put('/:id/status', protect, authorize('penjual'), orderController.updateOrderStatus);

// Detail (Bisa diakses Pembeli pembuat atau Penjual pemilik toko)
router.get('/:id', protect, orderController.getOrderDetail);

module.exports = router;

