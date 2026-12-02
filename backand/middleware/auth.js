const jwt = require('jsonwebtoken');
const pool = require('../database/db');

exports.protect = async (req, res, next) => {
  let token;
  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
    token = req.headers.authorization.split(' ')[1];
  }

  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'Akses ditolak. Token autentikasi tidak ditemukan.',
    });
  }

  const jwtSecret = process.env.JWT_SECRET;
  if (!jwtSecret || !jwtSecret.trim()) {
    return res.status(500).json({
      success: false,
      message: 'Konfigurasi server error: JWT_SECRET belum diatur pada environment variables.',
    });
  }

  try {
    const decoded = jwt.verify(token, jwtSecret);
    const [rows] = await pool.query(
      'SELECT id, name, email, phone, role, avatar_url FROM users WHERE id = ?',
      [decoded.id]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Pengguna yang terkait dengan token ini sudah tidak ada.',
      });
    }

    req.user = rows[0];

    // Jika penjual, ambil juga store_id jika ada
    if (req.user.role === 'penjual') {
      const [storeRows] = await pool.query(
        'SELECT id AS store_id, name AS store_name FROM stores WHERE seller_id = ?',
        [req.user.id]
      );
      if (storeRows.length > 0) {
        req.user.store_id = storeRows[0].store_id;
        req.user.store_name = storeRows[0].store_name;
      }
    }

    next();
  } catch (error) {
    return res.status(401).json({
      success: false,
      message: 'Token tidak valid atau telah kedaluwarsa.',
      error: error.message,
    });
  }
};

exports.authorize = (...roles) => {
  return (req, res, next) => {
    if (!req.user || !roles.includes(req.user.role)) {
      return res.status(403).json({
        success: false,
        message: `Akses dilarang. Role '${req.user ? req.user.role : 'anonym'}' tidak memiliki izin mengakses endpoint ini.`,
      });
    }
    next();
  };
};

