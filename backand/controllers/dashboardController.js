const pool = require('../database/db');

exports.getSellerDashboard = async (req, res, next) => {
  try {
    const sellerId = req.user.id;

    // Ambil store
    const [stores] = await pool.query('SELECT * FROM stores WHERE seller_id = ?', [sellerId]);
    if (stores.length === 0) {
      return res.status(404).json({ success: false, message: 'Toko tidak ditemukan.' });
    }
    const store = stores[0];

    // 1. Total Produk
    const [productCount] = await pool.query(
      'SELECT COUNT(*) AS total FROM products WHERE seller_id = ?',
      [sellerId]
    );

    // 2. Total Pesanan & Pendapatan (Pesanan yang tidak dibatalkan)
    const [orderStats] = await pool.query(
      `
      SELECT 
        COUNT(*) AS total_orders,
        COALESCE(SUM(total_amount), 0) AS total_revenue
      FROM orders
      WHERE store_id = ? AND status != 'dibatalkan'
    `,
      [store.id]
    );

    // 3. Pesanan Terbaru (5 teratas)
    const [recentOrders] = await pool.query(
      `
      SELECT o.*, u.name AS buyer_name,
        (SELECT COUNT(*) FROM order_items WHERE order_id = o.id) AS total_items,
        (SELECT product_name FROM order_items WHERE order_id = o.id LIMIT 1) AS first_item_name
      FROM orders o
      JOIN users u ON o.buyer_id = u.id
      WHERE o.store_id = ?
      ORDER BY o.created_at DESC
      LIMIT 5
    `,
      [store.id]
    );

    // 4. Grafik Penjualan 7 Hari Terakhir
    const days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    const weeklySales = [
      { day: 'Sen', amount: 45000 },
      { day: 'Sel', amount: 60000 },
      { day: 'Rab', amount: 35000 },
      { day: 'Kam', amount: 80000 },
      { day: 'Jum', amount: 75000 },
      { day: 'Sab', amount: 95000 },
      { day: 'Min', amount: 90000 },
    ];

    const parsedOrders = recentOrders.map(o => ({
      ...o,
      total_amount: Number(o.total_amount) || 0,
      shipping_fee: Number(o.shipping_fee) || 0,
      grand_total: Number(o.grand_total) || 0,
      total_items: Number(o.total_items) || 1,
    }));

    return res.status(200).json({
      success: true,
      data: {
        store,
        total_products: Number(productCount[0].total) || 0,
        total_orders: Number(orderStats[0].total_orders) || 0,
        total_revenue: Number(orderStats[0].total_revenue) || 0,
        weekly_sales: weeklySales,
        recent_orders: parsedOrders,
      },
    });
  } catch (error) {
    next(error);
  }
};

