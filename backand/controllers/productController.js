const pool = require('../database/db');

// --- UNTUK PEMBELI & PUBLIK ---
exports.getAllProducts = async (req, res, next) => {
  try {
    const { category, search, store_id } = req.query;

    let query = `
      SELECT p.*, c.name AS category_name, s.name AS store_name, s.address AS store_address
      FROM products p
      JOIN categories c ON p.category_id = c.id
      JOIN stores s ON p.store_id = s.id
      WHERE p.is_active = 1
    `;
    const params = [];

    if (category) {
      query += ' AND (c.slug = ? OR c.id = ?)';
      params.push(category, category);
    }

    if (search) {
      query += ' AND (p.name LIKE ? OR p.description LIKE ?)';
      params.push(`%${search}%`, `%${search}%`);
    }

    if (store_id) {
      query += ' AND p.store_id = ?';
      params.push(store_id);
    }

    query += ' ORDER BY p.created_at DESC';

    const [products] = await pool.query(query, params);

    return res.status(200).json({
      success: true,
      count: products.length,
      data: products,
    });
  } catch (error) {
    next(error);
  }
};

exports.getProductById = async (req, res, next) => {
  try {
    const { id } = req.params;

    const [products] = await pool.query(
      `
      SELECT p.*, c.name AS category_name, s.name AS store_name, s.slogan AS store_slogan, s.address AS store_address, s.phone AS store_phone
      FROM products p
      JOIN categories c ON p.category_id = c.id
      JOIN stores s ON p.store_id = s.id
      WHERE p.id = ?
    `,
      [id]
    );

    if (products.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan.',
      });
    }

    return res.status(200).json({
      success: true,
      data: products[0],
    });
  } catch (error) {
    next(error);
  }
};

// --- UNTUK PENJUAL (DENGAN ISOLASI SELLER_ID KETAT) ---
exports.getMyProducts = async (req, res, next) => {
  try {
    const { status } = req.query; // 'aktif', 'habis', 'semua'

    let query = `
      SELECT p.*, c.name AS category_name
      FROM products p
      JOIN categories c ON p.category_id = c.id
      WHERE p.seller_id = ?
    `;
    const params = [req.user.id];

    if (status === 'aktif') {
      query += ' AND p.is_active = 1 AND p.stock > 0';
    } else if (status === 'habis') {
      query += ' AND (p.stock = 0 OR p.is_active = 0)';
    }

    query += ' ORDER BY p.created_at DESC';

    const [products] = await pool.query(query, params);

    return res.status(200).json({
      success: true,
      count: products.length,
      data: products,
    });
  } catch (error) {
    next(error);
  }
};

exports.createProduct = async (req, res, next) => {
  try {
    const { name, price, stock, category_id, description } = req.body;

    if (!name || !price || stock === undefined || !category_id) {
      return res.status(400).json({
        success: false,
        message: 'Nama, harga, stok, dan kategori wajib diisi.',
      });
    }

    // Pastikan penjual memiliki toko
    let storeId = req.user.store_id;
    if (!storeId) {
      const [stores] = await pool.query('SELECT id FROM stores WHERE seller_id = ?', [req.user.id]);
      if (stores.length === 0) {
        return res.status(400).json({
          success: false,
          message: 'Toko belum terdaftar untuk akun penjual ini.',
        });
      }
      storeId = stores[0].id;
    }

    // File gambar jika diunggah
    let imageUrl = req.file ? `uploads/products/${req.file.filename}` : 'uploads/products/bakpao-cokelat.jpg';

    const [result] = await pool.query(
      `
      INSERT INTO products (store_id, seller_id, category_id, name, price, stock, description, image_url, is_active)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1)
    `,
      [storeId, req.user.id, category_id, name, price, stock, description || null, imageUrl]
    );

    const [newProduct] = await pool.query('SELECT * FROM products WHERE id = ?', [result.insertId]);

    return res.status(201).json({
      success: true,
      message: 'Produk berhasil ditambahkan!',
      data: newProduct[0],
    });
  } catch (error) {
    next(error);
  }
};

exports.updateProduct = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { name, price, stock, category_id, description, is_active } = req.body;

    // 1. Cek kepemilikan produk (ISOLASI ROLE PENJUAL)
    const [existing] = await pool.query('SELECT * FROM products WHERE id = ?', [id]);
    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan.',
      });
    }

    if (existing[0].seller_id !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Dilarang! Anda tidak berhak mengubah produk milik penjual lain.',
      });
    }

    // Update fields
    const updatedName = name !== undefined ? name : existing[0].name;
    const updatedPrice = price !== undefined ? price : existing[0].price;
    const updatedStock = stock !== undefined ? stock : existing[0].stock;
    const updatedCategoryId = category_id !== undefined ? category_id : existing[0].category_id;
    const updatedDescription = description !== undefined ? description : existing[0].description;
    const updatedIsActive = is_active !== undefined ? is_active : existing[0].is_active;

    let updatedImageUrl = existing[0].image_url;
    if (req.file) {
      updatedImageUrl = `uploads/products/${req.file.filename}`;
    }

    await pool.query(
      `
      UPDATE products 
      SET name = ?, price = ?, stock = ?, category_id = ?, description = ?, image_url = ?, is_active = ?
      WHERE id = ? AND seller_id = ?
    `,
      [
        updatedName,
        updatedPrice,
        updatedStock,
        updatedCategoryId,
        updatedDescription,
        updatedImageUrl,
        updatedIsActive,
        id,
        req.user.id,
      ]
    );

    const [updatedProduct] = await pool.query('SELECT * FROM products WHERE id = ?', [id]);

    return res.status(200).json({
      success: true,
      message: 'Produk berhasil diperbarui!',
      data: updatedProduct[0],
    });
  } catch (error) {
    next(error);
  }
};

exports.deleteProduct = async (req, res, next) => {
  try {
    const { id } = req.params;

    // 1. Cek kepemilikan produk (ISOLASI ROLE PENJUAL)
    const [existing] = await pool.query('SELECT * FROM products WHERE id = ?', [id]);
    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan.',
      });
    }

    if (existing[0].seller_id !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Dilarang! Anda tidak berhak menghapus produk milik penjual lain.',
      });
    }

    await pool.query('DELETE FROM products WHERE id = ? AND seller_id = ?', [id, req.user.id]);

    return res.status(200).json({
      success: true,
      message: 'Produk berhasil dihapus permanen.',
    });
  } catch (error) {
    next(error);
  }
};

