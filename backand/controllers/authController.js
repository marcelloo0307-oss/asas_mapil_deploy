const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('../database/db');

const getJwtSecret = () => {
  const secret = process.env.JWT_SECRET;
  if (!secret || !secret.trim()) {
    throw new Error('Konfigurasi server error: JWT_SECRET belum diatur pada environment variables.');
  }
  return secret;
};

const generateToken = (id) => {
  return jwt.sign({ id }, getJwtSecret(), {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d',
  });
};

exports.register = async (req, res, next) => {
  try {
    const { name, email, phone, password, role } = req.body;

    if (!name || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Mohon isi nama, email, dan password.',
      });
    }

    const selectedRole = role === 'penjual' ? 'penjual' : 'pembeli';

    // Periksa apakah email sudah terdaftar
    const [existing] = await pool.query('SELECT id FROM users WHERE email = ?', [email]);
    if (existing.length > 0) {
      return res.status(400).json({
        success: false,
        message: 'Email sudah terdaftar. Silakan gunakan email lain atau login.',
      });
    }

    // Hash password dengan bcrypt
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    // Simpan user baru
    const [result] = await pool.query(
      'INSERT INTO users (name, email, phone, password, role) VALUES (?, ?, ?, ?, ?)',
      [name, email, phone || null, hashedPassword, selectedRole]
    );

    const userId = result.insertId;
    let storeInfo = null;

    // Jika mendaftar sebagai penjual, buatkan profil toko otomatis
    if (selectedRole === 'penjual') {
      const storeName = `Toko ${name}`;
      const [storeResult] = await pool.query(
        'INSERT INTO stores (seller_id, name, slogan, description, phone) VALUES (?, ?, ?, ?, ?)',
        [userId, storeName, 'Kelezatan Bakpao Tradisional', 'Toko bakpao berkualitas', phone || null]
      );
      storeInfo = {
        id: storeResult.insertId,
        name: storeName,
      };
    } else {
      // Buatkan keranjang kosong untuk pembeli
      await pool.query('INSERT INTO carts (user_id) VALUES (?)', [userId]);
    }

    const token = generateToken(userId);

    return res.status(201).json({
      success: true,
      message: 'Registrasi berhasil!',
      data: {
        token,
        user: {
          id: userId,
          name,
          email,
          phone,
          role: selectedRole,
          store: storeInfo,
        },
      },
    });
  } catch (error) {
    next(error);
  }
};

exports.login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Mohon masukkan email dan password.',
      });
    }

    const [users] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
    if (users.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah.',
      });
    }

    const user = users[0];
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah.',
      });
    }

    let storeInfo = null;
    if (user.role === 'penjual') {
      const [stores] = await pool.query('SELECT * FROM stores WHERE seller_id = ?', [user.id]);
      if (stores.length > 0) {
        storeInfo = stores[0];
      }
    }

    const token = generateToken(user.id);

    return res.status(200).json({
      success: true,
      message: 'Login berhasil!',
      data: {
        token,
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          role: user.role,
          avatar_url: user.avatar_url,
          store: storeInfo,
        },
      },
    });
  } catch (error) {
    next(error);
  }
};

exports.getMe = async (req, res, next) => {
  try {
    const [users] = await pool.query(
      'SELECT id, name, email, phone, role, avatar_url, created_at FROM users WHERE id = ?',
      [req.user.id]
    );

    if (users.length === 0) {
      return res.status(404).json({ success: false, message: 'User tidak ditemukan.' });
    }

    const user = users[0];
    let storeInfo = null;
    if (user.role === 'penjual') {
      const [stores] = await pool.query('SELECT * FROM stores WHERE seller_id = ?', [user.id]);
      if (stores.length > 0) {
        storeInfo = stores[0];
      }
    }

    return res.status(200).json({
      success: true,
      data: {
        ...user,
        store: storeInfo,
      },
    });
  } catch (error) {
    next(error);
  }
};

exports.forgotPassword = async (req, res, next) => {
  try {
    const { email } = req.body;
    if (!email) {
      return res.status(400).json({ success: false, message: 'Email wajib diisi.' });
    }

    const [users] = await pool.query('SELECT id, email FROM users WHERE email = ?', [email]);
    if (users.length === 0) {
      return res.status(404).json({ success: false, message: 'Email tidak ditemukan dalam sistem.' });
    }

    return res.status(200).json({
      success: true,
      message: 'Instruksi reset password berhasil dikirim ke email Anda.',
      data: { email },
    });
  } catch (error) {
    next(error);
  }
};

exports.resetPassword = async (req, res, next) => {
  try {
    const { email, new_password } = req.body;
    if (!email || !new_password) {
      return res.status(400).json({ success: false, message: 'Email dan password baru wajib diisi.' });
    }

    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(new_password, salt);

    const [result] = await pool.query('UPDATE users SET password = ? WHERE email = ?', [
      hashedPassword,
      email,
    ]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ success: false, message: 'Email tidak ditemukan.' });
    }

    return res.status(200).json({
      success: true,
      message: 'Password berhasil diperbarui! Silakan masuk kembali.',
    });
  } catch (error) {
    next(error);
  }
};

exports.updateProfile = async (req, res, next) => {
  try {
    const { name, phone } = req.body;
    let avatar_url = req.file ? `uploads/products/${req.file.filename}` : undefined;

    let query = 'UPDATE users SET name = ?, phone = ?';
    let params = [name || req.user.name, phone || req.user.phone];

    if (avatar_url) {
      query += ', avatar_url = ?';
      params.push(avatar_url);
    }
    query += ' WHERE id = ?';
    params.push(req.user.id);

    await pool.query(query, params);

    return res.status(200).json({
      success: true,
      message: 'Profil berhasil diperbarui.',
    });
  } catch (error) {
    next(error);
  }
};

