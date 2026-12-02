const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');
const dotenv = require('dotenv');

dotenv.config({ path: path.join(__dirname, '..', '.env') });

async function runMigration() {
  console.log('==================================================');
  console.log('🔄 Memulai Migrasi Database BakpaoKu...');
  console.log('==================================================');

  const dbUri = process.env.DATABASE_URL || process.env.DB_URI;
  let host = process.env.DB_HOST;
  let port = process.env.DB_PORT ? Number(process.env.DB_PORT) : 3306;
  let user = process.env.DB_USER;
  let password = process.env.DB_PASSWORD;
  let database = process.env.DB_NAME;

  if (dbUri) {
    const parsed = new URL(dbUri);
    host = parsed.hostname;
    port = parsed.port ? Number(parsed.port) : 3306;
    user = decodeURIComponent(parsed.username);
    password = decodeURIComponent(parsed.password);
    database = parsed.pathname.replace(/^\//, '');
  }

  if (!host || !user || password === undefined || !database) {
    console.error('❌ Konfigurasi database belum lengkap pada environment variables (.env).');
    console.error('👉 Wajib mengatur DB_HOST, DB_USER, DB_PASSWORD, DB_NAME (atau DATABASE_URL).');
    process.exit(1);
  }

  const isAiven = host.includes('aivencloud.com') || process.env.DB_SSL === 'true';

  console.log(`📡 Host      : ${host}:${port}`);
  console.log(`👤 User      : ${user}`);
  console.log(`🗄️ Database  : ${database}`);
  console.log(`🔒 SSL Mode  : ${isAiven ? 'AKTIF (Aiven Cloud)' : 'Non-SSL (Lokal)'}`);

  const sslConfig = isAiven ? { rejectUnauthorized: false } : undefined;

  let connection;
  try {
    // 1. Hubungkan ke MySQL
    connection = await mysql.createConnection({
      host,
      port,
      user,
      password,
      database: isAiven ? database : undefined, // Aiven sudah menyediakan database default
      ssl: sslConfig,
      multipleStatements: true,
    });

    console.log('✅ Berhasil terhubung ke server MySQL.');

    // 2. Baca file schema.sql
    const schemaPath = path.join(__dirname, 'schema.sql');
    let sql = fs.readFileSync(schemaPath, 'utf8');

    // Jika Aiven, jangan jalankan "CREATE DATABASE" atau "USE bakpaoku_db"
    // karena di Aiven nama database sudah ditentukan (misal defaultdb atau bakpaoku_db)
    if (isAiven) {
      console.log('ℹ️ Mengadaptasi query untuk Aiven Cloud (melewati CREATE DATABASE & USE)...');
      sql = sql
        .replace(/CREATE DATABASE[\s\S]*?USE\s+`?bakpaoku_db`?;/gi, '')
        .replace(/USE\s+`?bakpaoku_db`?;/gi, '');
    }

    console.log('⏳ Menjalankan DDL & Seeding Data...');
    await connection.query(sql);

    console.log('==================================================');
    console.log('🎉 MIGRASI SUKSES!');
    console.log('Tabel berhasil dibuat & data awal berhasil di-seed:');
    console.log('  - users (Penjual & Pembeli)');
    console.log('  - stores');
    console.log('  - categories (Manis, Gurih, Premium)');
    console.log('  - products (Bakpao Cokelat, Ayam, Pandan, dll.)');
    console.log('  - orders & order_items');
    console.log('==================================================');
  } catch (err) {
    console.error('❌ Gagal menjalankan migrasi:', err.message);
    if (err.code === 'ER_ACCESS_DENIED_ERROR') {
      console.error('👉 Periksa kembali USER dan PASSWORD database Anda di .env');
    } else if (err.code === 'ECONNREFUSED' || err.code === 'ENOTFOUND') {
      console.error('👉 Periksa kembali HOST dan PORT database Anda di .env');
    }
    process.exit(1);
  } finally {
    if (connection) {
      await connection.end();
    }
  }
}

runMigration();
