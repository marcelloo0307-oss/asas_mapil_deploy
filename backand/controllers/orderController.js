const pool = require('../database/db');

// --- PEMBELI FLOW ---
exports.createOrder = async (req, res, next) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const { items, shipping_address, payment_method, notes } = req.body;

    if (!items || !Array.isArray(items) || items.length === 0) {
      await connection.rollback();
      return res.status(400).json({
        success: false,
        message: 'Keranjang belanja kosong. Pilih minimal satu produk.',
      });
    }

    if (!shipping_address) {
      await connection.rollback();
      return res.status(400).json({
        success: false,
        message: 'Alamat pengiriman wajib diisi.',
      });
    }

    // Ambil info produk dan cek stok
    let storeId = null;
    let totalAmount = 0;
    const validatedItems = [];

    for (const item of items) {
      const [products] = await connection.query('SELECT * FROM products WHERE id = ? FOR UPDATE', [
        item.product_id,
      ]);

      if (products.length === 0) {
        await connection.rollback();
        return res.status(404).json({
          success: false,
          message: `Produk dengan ID ${item.product_id} tidak ditemukan.`,
        });
      }

      const product = products[0];

      if (product.stock < item.quantity) {
        await connection.rollback();
        return res.status(400).json({
          success: false,
          message: `Stok produk '${product.name}' tidak mencukupi (tersedia: ${product.stock}).`,
        });
      }

      // Pastikan semua produk berasal dari toko yang valid
      if (!storeId) {
        storeId = product.store_id;
      }

      const subtotal = Number(product.price) * item.quantity;
      totalAmount += subtotal;

      validatedItems.push({
        product_id: product.id,
        product_name: product.name,
        price: product.price,
        quantity: item.quantity,
        subtotal: subtotal,
      });

      // Kurangi stok produk secara langsung
      await connection.query('UPDATE products SET stock = stock - ? WHERE id = ?', [
        item.quantity,
        product.id,
      ]);
    }

    const shippingFee = 10000;
    const grandTotal = totalAmount + shippingFee;
    const orderNumber = `BK-${new Date().toISOString().slice(0, 10).replace(/-/g, '')}-${Math.floor(
      1000 + Math.random() * 9000
    )}`;

    // Buat pesanan di tabel orders
    const [orderResult] = await connection.query(
      `
      INSERT INTO orders (order_number, buyer_id, store_id, total_amount, shipping_fee, grand_total, status, shipping_address, notes)
      VALUES (?, ?, ?, ?, ?, ?, 'menunggu', ?, ?)
    `,
      [orderNumber, req.user.id, storeId, totalAmount, shippingFee, grandTotal, shipping_address, notes || null]
    );

    const orderId = orderResult.insertId;

    // Simpan order_items
    for (const item of validatedItems) {
      await connection.query(
        `
        INSERT INTO order_items (order_id, product_id, product_name, price, quantity, subtotal)
        VALUES (?, ?, ?, ?, ?, ?)
      `,
        [orderId, item.product_id, item.product_name, item.price, item.quantity, item.subtotal]
      );
    }

    // Buat pembayaran otomatis (simulasi QRIS)
    const qrPayload = `00020101021226680016ID.BAKPAOKU.WWW0118${orderNumber}5204581253033605802ID5914BAKPAOKU6005DEPOK62070703A016304`;
    await connection.query(
      `
      INSERT INTO payments (order_id, payment_method, amount, status, qr_payload)
      VALUES (?, ?, ?, 'success', ?)
    `,
      [orderId, payment_method || 'qris', grandTotal, qrPayload]
    );

    await connection.commit();

    return res.status(201).json({
      success: true,
      message: 'Pesanan berhasil dibuat!',
      data: {
        order_id: orderId,
        order_number: orderNumber,
        grand_total: grandTotal,
        status: 'menunggu',
        qr_payload: qrPayload,
      },
    });
  } catch (error) {
    await connection.rollback();
    next(error);
  } finally {
    connection.release();
  }
};

exports.getMyBuyerOrders = async (req, res, next) => {
  try {
    const { status } = req.query;

    let query = `
      SELECT o.*, s.name AS store_name,
        (SELECT COUNT(*) FROM order_items WHERE order_id = o.id) AS total_items,
        (SELECT product_name FROM order_items WHERE order_id = o.id LIMIT 1) AS first_item_name
      FROM orders o
      JOIN stores s ON o.store_id = s.id
      WHERE o.buyer_id = ?
    `;
    const params = [req.user.id];

    if (status && status !== 'semua') {
      query += ' AND o.status = ?';
      params.push(status);
    }

    query += ' ORDER BY o.created_at DESC';

    const [orders] = await pool.query(query, params);

    return res.status(200).json({
      success: true,
      count: orders.length,
      data: orders,
    });
  } catch (error) {
    next(error);
  }
};

exports.getOrderDetail = async (req, res, next) => {
  try {
    const { id } = req.params;

    const [orders] = await pool.query(
      `
      SELECT o.*, s.name AS store_name, s.phone AS store_phone, s.address AS store_address,
             u.name AS buyer_name, u.phone AS buyer_phone, u.email AS buyer_email
      FROM orders o
      JOIN stores s ON o.store_id = s.id
      JOIN users u ON o.buyer_id = u.id
      WHERE o.id = ?
    `,
      [id]
    );

    if (orders.length === 0) {
      return res.status(404).json({ success: false, message: 'Pesanan tidak ditemukan.' });
    }

    const order = orders[0];

    // Cek izin akses: Hanya pembeli pesanan tersebut atau pemilik toko yang boleh melihat
    const isBuyer = order.buyer_id === req.user.id;
    let isSeller = false;
    if (req.user.role === 'penjual') {
      const [stores] = await pool.query('SELECT id FROM stores WHERE seller_id = ?', [req.user.id]);
      if (stores.length > 0 && stores[0].id === order.store_id) {
        isSeller = true;
      }
    }

    if (!isBuyer && !isSeller) {
      return res.status(403).json({
        success: false,
        message: 'Akses ditolak. Anda tidak berhak melihat pesanan ini.',
      });
    }

    // Ambil order_items
    const [items] = await pool.query(
      `
      SELECT oi.*, p.image_url 
      FROM order_items oi
      LEFT JOIN products p ON oi.product_id = p.id
      WHERE oi.order_id = ?
    `,
      [id]
    );

    // Ambil data pembayaran
    const [payments] = await pool.query('SELECT * FROM payments WHERE order_id = ?', [id]);

    return res.status(200).json({
      success: true,
      data: {
        ...order,
        items,
        payment: payments.length > 0 ? payments[0] : null,
      },
    });
  } catch (error) {
    next(error);
  }
};

// --- PENJUAL FLOW ---
exports.getStoreOrders = async (req, res, next) => {
  try {
    // Ambil store_id milik penjual
    const [stores] = await pool.query('SELECT id FROM stores WHERE seller_id = ?', [req.user.id]);
    if (stores.length === 0) {
      return res.status(400).json({ success: false, message: 'Toko tidak ditemukan.' });
    }
    const storeId = stores[0].id;

    const { status } = req.query;
    let query = `
      SELECT o.*, u.name AS buyer_name, u.phone AS buyer_phone,
        (SELECT COUNT(*) FROM order_items WHERE order_id = o.id) AS total_items,
        (SELECT product_name FROM order_items WHERE order_id = o.id LIMIT 1) AS first_item_name
      FROM orders o
      JOIN users u ON o.buyer_id = u.id
      WHERE o.store_id = ?
    `;
    const params = [storeId];

    if (status && status !== 'semua') {
      query += ' AND o.status = ?';
      params.push(status);
    }

    query += ' ORDER BY o.created_at DESC';

    const [orders] = await pool.query(query, params);

    return res.status(200).json({
      success: true,
      count: orders.length,
      data: orders,
    });
  } catch (error) {
    next(error);
  }
};

exports.updateOrderStatus = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const allowedStatuses = ['menunggu', 'diproses', 'dikirim', 'selesai', 'dibatalkan'];
    if (!allowedStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: `Status tidak valid. Status yang diizinkan: ${allowedStatuses.join(', ')}`,
      });
    }

    // Pastikan pesanan milik toko si penjual
    const [stores] = await pool.query('SELECT id FROM stores WHERE seller_id = ?', [req.user.id]);
    if (stores.length === 0) {
      return res.status(403).json({ success: false, message: 'Anda belum memiliki toko.' });
    }
    const storeId = stores[0].id;

    const [orders] = await pool.query('SELECT * FROM orders WHERE id = ?', [id]);
    if (orders.length === 0) {
      return res.status(404).json({ success: false, message: 'Pesanan tidak ditemukan.' });
    }

    if (orders[0].store_id !== storeId) {
      return res.status(403).json({
        success: false,
        message: 'Dilarang! Pesanan ini bukan ditujukan ke toko Anda.',
      });
    }

    await pool.query('UPDATE orders SET status = ? WHERE id = ?', [status, id]);

    return res.status(200).json({
      success: true,
      message: `Status pesanan berhasil diubah menjadi '${status}'.`,
      data: { id, status },
    });
  } catch (error) {
    next(error);
  }
};

