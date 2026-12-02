const mysql = require('mysql2/promise');
const dotenv = require('dotenv');
const fs = require('fs');
const path = require('path');

dotenv.config({ path: path.join(__dirname, '..', '.env') });
dotenv.config();

const useSsl =
  process.env.DB_SSL === 'true' ||
  (process.env.DB_HOST && process.env.DB_HOST.includes('aivencloud.com'));

const poolConfig = {
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
};

if (useSsl) {
  const caPath = path.join(__dirname, 'ca.pem');
  if (process.env.DB_CA_CERT) {
    poolConfig.ssl = { ca: process.env.DB_CA_CERT.replace(/\\n/g, '\n') };
  } else if (fs.existsSync(caPath)) {
    poolConfig.ssl = { ca: fs.readFileSync(caPath) };
  } else {
    poolConfig.ssl = { rejectUnauthorized: false };
  }
}

const pool = mysql.createPool(poolConfig);

pool.getConnection()
  .then(connection => {
    console.log('✅ Berhasil terhubung ke MySQL:', process.env.DB_NAME);
    connection.release();
  })
  .catch(error => {
    console.error('❌ Koneksi MySQL gagal:', error.message);
  });

module.exports = pool;
