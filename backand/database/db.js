const mysql = require('mysql2/promise');
const dotenv = require('dotenv');

dotenv.config();

// Dukungan SSL otomatis untuk Cloud Database (Aiven, TiDB, PlanetScale, dll.)
const sslConfig =
  process.env.DB_SSL === 'true' ||
  (process.env.DB_HOST && process.env.DB_HOST.includes('aivencloud.com'))
    ? { rejectUnauthorized: false }
    : undefined;

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || 'Cello_12345',
  database: process.env.DB_NAME || 'bakpaoku_db',
  port: Number(process.env.DB_PORT) || 3306,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  ssl: sslConfig,
});

pool.getConnection()
  .then(connection => {
    console.log('✅ Berhasil terhubung ke database MySQL:', process.env.DB_NAME || 'bakpaoku_db');
    connection.release();
  })
  .catch(err => {
    console.error('❌ Gagal terhubung ke MySQL:', err.message);
    console.warn('⚠️ Pastikan MySQL berjalan dan file schema.sql telah di-import ke MySQL.');
  });

module.exports = pool;

