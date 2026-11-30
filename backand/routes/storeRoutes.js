const express = require('express');
const router = express.Router();
const storeController = require('../controllers/storeController');
const { protect, authorize } = require('../middleware/auth');
const upload = require('../middleware/upload');

router.get('/my-store', protect, authorize('penjual'), storeController.getMyStore);
router.put(
  '/my-store',
  protect,
  authorize('penjual'),
  upload.single('logo'),
  storeController.updateMyStore
);
router.get('/:id', storeController.getStoreById);

module.exports = router;

