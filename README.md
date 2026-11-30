# BakpaoKu — Marketplace UMKM Jual Beli Bakpao Online
**Uji Level Kompetensi Keahlian Rekayasa Perangkat Lunak (AAS KOKE XI RPL) — SMK Taruna Bhakti**

---

## 📋 Ringkasan Proyek
**BakpaoKu** adalah aplikasi marketplace UMKM berbasis mobile yang menghubungkan pengrajin/penjual bakpao kukus hangat tradisional dengan para pembeli. 

Aplikasi ini dibangun menggunakan arsitektur modern yang terpisah antara Backend dan Frontend:
- **Backend (`/backand`):** Node.js + Express.js RESTful API, Autentikasi JWT, Password Hash (`bcrypt`), Upload Foto (`Multer`), Validasi Input, dan Error Handling.
- **Database:** MySQL (`bakpaoku_db`) dengan relasi Primary Key - Foreign Key lengkap, integritas data, dan isolasi hak akses produk antar penjual.
- **Frontend Mobile (`/frontand`):** Flutter Mobile Application dengan palet warna dan susunan antarmuka yang 100% presisi mengacu pada 35 layar desain Figma **BakpaoKu**.

---

## 👥 Role Pengguna & Hak Akses
Sistem menerapkan **Role-Based Access Control (RBAC)** secara ketat di sisi backend:

1. **Penjual (UMKM):**
   - Dashboard ringkasan omset (Rp), total pesanan, jumlah produk, grafik penjualan mingguan, dan pesanan terbaru.
   - **CRUD Produk:** Tambah menu bakpao baru, ubah harga/stok/kategori, dan hapus produk dengan dialog konfirmasi.
   - **Upload Foto Produk:** Upload foto langsung dari galeri atau kamera ponsel.
   - **Aturan Isolasi Penjual:** Penjual A (misal: Toko Bu Sari) hanya dapat melihat, mengedit, dan menghapus produk miliknya sendiri. Tidak dapat mengubah produk Penjual B (dicek langsung pada query database).
   - **Kelola Pesanan:** Menerima pesanan, mengubah status (Menunggu -> Diproses/Kukus -> Dikirim -> Selesai / Dibatalkan).
   - **Edit Info Toko:** Mengubah nama toko, slogan, nomor telepon/WhatsApp, dan alamat.

2. **Pembeli:**
   - Halaman Utama (Beranda) dengan info lokasi Cimanggis Depok, banner promo hangat, kategori bakpao pilihan, dan menu terlaris.
   - Jelajahi & Cari produk bakpao berdasarkan nama atau kategori.
   - Detail produk dengan foto klakat bambu, informasi toko, dan pengatur jumlah pesanan.
   - Keranjang belanja (Cart) interaktif dengan perhitungan otomatis Subtotal, Ongkir, dan Total.
   - Checkout & Alamat pengiriman lengkap.
   - Simulasi pembayaran QRIS instan otomatis.
   - Riwayat pesanan & Pelacakan status pesanan real-time (Timeline 5 tahap).
   - Profil pembeli & Logout.

---

## 🗄️ Struktur Database & ERD

File SQL lengkap telah disediakan pada: `backand/database/schema.sql`

```
+----------------------------------------------------------------------------+
|                                    USERS                                   |
+----------------------------------------------------------------------------+
| id (PK) | name | email (UQ) | phone | password (hash) | role | avatar_url  |
+----------------------------------------------------------------------------+
          | 1                                            | 1
          |                                              |
          | 1                                            | M
+------------------------------------+         +-----------------------------+
|               STORES               |         |          ADDRESSES          |
+------------------------------------+         +-----------------------------+
| id (PK)                            |         | id (PK)                     |
| seller_id (FK -> users.id) (UQ)    |         | user_id (FK -> users.id)    |
| name, slogan, description, address |         | recipient_name, phone       |
| phone, logo_url, banner_url        |         | street_address, city        |
+------------------------------------+         +-----------------------------+
          | 1
          |
          | M
+------------------------------------+         +-----------------------------+
|              PRODUCTS              |         |         CATEGORIES          |
+------------------------------------+         +-----------------------------+
| id (PK)                            |    M    | id (PK)                     |
| store_id (FK -> stores.id)         |<------->| name                        |
| seller_id (FK -> users.id)         |    1    | slug (UQ)                   |
| category_id (FK -> categories.id)  |         | icon                        |
| name, price, stock, description    |         +-----------------------------+
| image_url, is_active               |
+------------------------------------+
          | 1
          |
          | M
+------------------------------------+         +-----------------------------+
|            ORDER_ITEMS             |         |           ORDERS            |
+------------------------------------+         +-----------------------------+
| id (PK)                            |    M    | id (PK)                     |
| order_id (FK -> orders.id)         |<------->| order_number (UQ)           |
| product_id (FK -> products.id)     |    1    | buyer_id (FK -> users.id)   |
| product_name, price, qty, subtotal |         | store_id (FK -> stores.id)  |
+------------------------------------+         | total_amount, shipping_fee  |
                                               | grand_total, status         |
                                               | shipping_address, notes     |
                                               +-----------------------------+
                                                              | 1
                                                              | 1
                                               +-----------------------------+
                                               |          PAYMENTS           |
                                               +-----------------------------+
                                               | id (PK)                     |
                                               | order_id (FK -> orders.id)  |
                                               | payment_method (qris/etc)   |
                                               | amount, status, qr_payload  |
                                               +-----------------------------+
```

---

## 🔑 Akun Demo untuk Pengujian Ujian

Semua akun pengujian telah disediakan dengan password standar: **`password123`**
Tersedia juga tombol **"Uji Coba Cepat (Akun Ujian)"** di halaman Login Flutter untuk masuk dengan 1 klik!

1. **Role Penjual (Owner Toko Bu Sari):**
   - Email: `penjual@bakpaoku.com`
   - Password: `password123`
2. **Role Penjual 2 (Owner Toko Hokky):**
   - Email: `penjual2@bakpaoku.com`
   - Password: `password123`
3. **Role Pembeli (Rani Putri):**
   - Email: `pembeli@bakpaoku.com`
   - Password: `password123`

---

## 🚀 Panduan Menjalankan Proyek

### 1. Persiapan Database MySQL
1. Buka MySQL Workbench, HeidiSQL, XAMPP phpMyAdmin, atau MySQL CLI.
2. Buka dan jalankan seluruh isi file:
   `c:\ujian_semester_1\backand\database\schema.sql`
3. Database `bakpaoku_db` beserta tabel dan data dummy awal akan otomatis dibuat.

### 2. Menjalankan Backend (Node.js Express.js)
```bash
cd c:\ujian_semester_1\backand
# Jika password MySQL root Anda memiliki password, sesuaikan pada file .env
npm start
```
Server akan aktif pada: `http://localhost:5000`

### 3. Menjalankan Frontend (Flutter)
```bash
cd c:\ujian_semester_1\frontand
flutter run
```
Aplikasi dapat dijalankan di emulator Android, Chrome (Web), maupun Windows Desktop.
*(Catatan: Pengaturan URL server dapat disesuaikan langsung melalui menu "Pengaturan Server API" pada tab Profil di aplikasi).*

