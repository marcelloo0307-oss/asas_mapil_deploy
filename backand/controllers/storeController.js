const pool = require('../database/db');

exports.getMyStore = async (req, res, next) => {
  try {
    const [stores] = await pool.query('SELECT * FROM stores WHERE seller_id = ?', [req.user.id]);
    if (stores.length === 0) {
      return res.status(404).json({ success: false, message: 'Toko belum dibuat.' });
    }
    return res.status(200).json({ success: true, data: stores[0] });
  } catch (error) {
    next(error);
  }
};

exports.updateMyStore = async (req, res, next) => {
  try {
    const { name, slogan, description, address, phone } = req.body;

    const [stores] = await pool.query('SELECT * FROM stores WHERE seller_id = ?', [req.user.id]);
    if (stores.length === 0) {
      return res.status(404).json({ success: false, message: 'Toko tidak ditemukan.' });
    }

    const current = stores[0];
    const updatedName = name || current.name;
    const updatedSlogan = slogan !== undefined ? slogan : current.slogan;
    const updatedDesc = description !== undefined ? description : current.description;
    const updatedAddress = address !== undefined ? address : current.address;
    const updatedPhone = phone !== undefined ? phone : current.phone;

    let logoUrl = current.logo_url;
    if (req.file) {
      logoUrl = `uploads/products/${req.file.filename}`;
    }

    await pool.query(
      `
      UPDATE stores 
      SET name = ?, slogan = ?, description = ?, address = ?, phone = ?, logo_url = ?
      WHERE seller_id = ?
    `,
      [updatedName, updatedSlogan, updatedDesc, updatedAddress, updatedPhone, logoUrl, req.user.id]
    );

    const [updatedStore] = await pool.query('SELECT * FROM stores WHERE seller_id = ?', [req.user.id]);

    return res.status(200).json({
      success: true,
      message: 'Informasi toko berhasil diperbarui!',
      data: updatedStore[0],
    });
  } catch (error) {
    next(error);
  }
};

exports.getStoreById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const [stores] = await pool.query('SELECT * FROM stores WHERE id = ?', [id]);
    if (stores.length === 0) {
      return res.status(404).json({ success: false, message: 'Toko tidak ditemukan.' });
    }
    return res.status(200).json({ success: true, data: stores[0] });
  } catch (error) {
    next(error);
  }
};

