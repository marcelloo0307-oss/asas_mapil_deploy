const express = require('express');
const router = express.Router();
const productController = require('../controllers/productController');
const { protect, authorize } = require('../middleware/auth');
const upload = require('../middleware/upload');

// Publik & Pembeli
router.get('/', productController.getAllProducts);
router.get('/detail/:id', productController.getProductById);

// Khusus Penjual
router.get('/my-products', protect, authorize('penjual'), productController.getMyProducts);
router.post(
  '/',
  protect,
  authorize('penjual'),
  upload.single('image'),
  productController.createProduct
);
router.put(
  '/:id',
  protect,
  authorize('penjual'),
  upload.single('image'),
  productController.updateProduct
);
router.delete('/:id', protect, authorize('penjual'), productController.deleteProduct);

module.exports = router;

