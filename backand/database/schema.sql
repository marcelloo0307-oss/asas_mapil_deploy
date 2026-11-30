-- ========================================================
-- DATABASE SCHEMA: BAKPAOKU (UMKM MARKETPLACE BAKPAO)
-- UJI LEVEL KOMPETENSI REKAYASA PERANGKAT LUNAK (AAS KOKE XI RPL)
-- ========================================================

CREATE DATABASE IF NOT EXISTS `bakpaoku_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `bakpaoku_db`;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `payments`;
DROP TABLE IF EXISTS `order_items`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `cart_items`;
DROP TABLE IF EXISTS `carts`;
DROP TABLE IF EXISTS `addresses`;
DROP TABLE IF EXISTS `products`;
DROP TABLE IF EXISTS `categories`;
DROP TABLE IF EXISTS `stores`;
DROP TABLE IF EXISTS `users`;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. TABEL USERS (Pengguna Sistem dengan Role Penjual dan Pembeli)
CREATE TABLE `users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NOT NULL UNIQUE,
  `phone` VARCHAR(20) NULL,
  `password` VARCHAR(255) NOT NULL,
  `role` ENUM('penjual', 'pembeli') NOT NULL DEFAULT 'pembeli',
  `avatar_url` VARCHAR(255) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. TABEL STORES (Informasi Toko Milik Penjual)
CREATE TABLE `stores` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `seller_id` INT NOT NULL UNIQUE,
  `name` VARCHAR(100) NOT NULL,
  `slogan` VARCHAR(255) NULL,
  `description` TEXT NULL,
  `address` TEXT NULL,
  `phone` VARCHAR(20) NULL,
  `logo_url` VARCHAR(255) NULL,
  `banner_url` VARCHAR(255) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `fk_stores_seller` FOREIGN KEY (`seller_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 3. TABEL CATEGORIES (Kategori Bakpao)
CREATE TABLE `categories` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL,
  `slug` VARCHAR(100) NOT NULL UNIQUE,
  `icon` VARCHAR(100) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 4. TABEL PRODUCTS (Produk Bakpao - Wajib seller_id untuk isolasi hak akses)
CREATE TABLE `products` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `store_id` INT NOT NULL,
  `seller_id` INT NOT NULL,
  `category_id` INT NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `price` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `stock` INT NOT NULL DEFAULT 0,
  `description` TEXT NULL,
  `image_url` VARCHAR(255) NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `fk_products_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_products_seller` FOREIGN KEY (`seller_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_products_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5. TABEL ADDRESSES (Alamat Pengiriman Pembeli)
CREATE TABLE `addresses` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT NOT NULL,
  `label` VARCHAR(50) DEFAULT 'Rumah',
  `recipient_name` VARCHAR(100) NOT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `street_address` TEXT NOT NULL,
  `city` VARCHAR(100) NOT NULL,
  `postal_code` VARCHAR(10) NULL,
  `is_default` TINYINT(1) DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `fk_addresses_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 6. TABEL CARTS & CART_ITEMS (Keranjang Belanja)
CREATE TABLE `carts` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT NOT NULL UNIQUE,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `fk_carts_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `cart_items` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `cart_id` INT NOT NULL,
  `product_id` INT NOT NULL,
  `quantity` INT NOT NULL DEFAULT 1,
  `notes` VARCHAR(255) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `fk_cart_items_cart` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cart_items_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 7. TABEL ORDERS (Transaksi Pesanan)
CREATE TABLE `orders` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `order_number` VARCHAR(50) NOT NULL UNIQUE,
  `buyer_id` INT NOT NULL,
  `store_id` INT NOT NULL,
  `total_amount` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `shipping_fee` DECIMAL(12,2) NOT NULL DEFAULT 10000.00,
  `grand_total` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `status` ENUM('menunggu', 'diproses', 'dikirim', 'selesai', 'dibatalkan') NOT NULL DEFAULT 'menunggu',
  `shipping_address` TEXT NOT NULL,
  `notes` VARCHAR(255) NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `fk_orders_buyer` FOREIGN KEY (`buyer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_orders_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 8. TABEL ORDER_ITEMS (Detail Produk Pada Pesanan)
CREATE TABLE `order_items` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `order_id` INT NOT NULL,
  `product_id` INT NULL,
  `product_name` VARCHAR(150) NOT NULL,
  `price` DECIMAL(12,2) NOT NULL,
  `quantity` INT NOT NULL,
  `subtotal` DECIMAL(12,2) NOT NULL,
  CONSTRAINT `fk_order_items_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_order_items_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 9. TABEL PAYMENTS (Simulasi Pembayaran QRIS / COD / Transfer)
CREATE TABLE `payments` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `order_id` INT NOT NULL,
  `payment_method` ENUM('qris', 'transfer', 'tunai') NOT NULL DEFAULT 'qris',
  `amount` DECIMAL(12,2) NOT NULL,
  `status` ENUM('pending', 'success', 'failed') NOT NULL DEFAULT 'success',
  `qr_payload` TEXT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `fk_payments_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ========================================================
-- SEED DATA (DATA AWAL UNTUK PENGUJIAN)
-- Password untuk semua akun default: password123
-- Hash: $2b$10$s12Rmt0./eoRQSAO8jqMoOpyBvfCLXtP7S0YDsKk6k3mq0orVGEjW
-- ========================================================

-- Akun Pengguna
INSERT INTO `users` (`id`, `name`, `email`, `phone`, `password`, `role`, `avatar_url`) VALUES
(1, 'Bu Sari', 'penjual@bakpaoku.com', '081234567890', '$2b$10$s12Rmt0./eoRQSAO8jqMoOpyBvfCLXtP7S0YDsKk6k3mq0orVGEjW', 'penjual', NULL),
(2, 'Ko Ahok', 'penjual2@bakpaoku.com', '081298765432', '$2b$10$s12Rmt0./eoRQSAO8jqMoOpyBvfCLXtP7S0YDsKk6k3mq0orVGEjW', 'penjual', NULL),
(3, 'Rani Putri', 'pembeli@bakpaoku.com', '085712345678', '$2b$10$s12Rmt0./eoRQSAO8jqMoOpyBvfCLXtP7S0YDsKk6k3mq0orVGEjW', 'pembeli', NULL);

-- Data Toko Penjual
INSERT INTO `stores` (`id`, `seller_id`, `name`, `slogan`, `description`, `address`, `phone`) VALUES
(1, 1, 'Bakpao Bu Sari', 'Kelezatan Asli Tradisional', 'Menyediakan bakpao kukus hangat dengan isian melimpah dan resep turun-temurun.', 'Jl. Dahlia No. 12, Cimanggis, Depok', '081234567890'),
(2, 2, 'Bakpao Hokky Jaya', 'Hangat, Lembut, Menggoda', 'Bakpao lembut rasa premium khas nusantara.', 'Jl. Margonda Raya No. 45, Depok', '081298765432');

-- Data Kategori
INSERT INTO `categories` (`id`, `name`, `slug`, `icon`) VALUES
(1, 'Cokelat', 'cokelat', 'chocolate'),
(2, 'Ayam Gurih', 'ayam', 'fastfood'),
(3, 'Daging Sapi', 'daging-sapi', 'restaurant'),
(4, 'Pandan Asli', 'pandan', 'eco'),
(5, 'Keju Lumer', 'keju', 'local_pizza'),
(6, 'Kacang Hijau', 'kacang-hijau', 'grain'),
(7, 'Paket Premium', 'premium', 'star');

-- Data Produk
INSERT INTO `products` (`id`, `store_id`, `seller_id`, `category_id`, `name`, `price`, `stock`, `description`, `image_url`, `is_active`) VALUES
(1, 1, 1, 1, 'Bakpao Cokelat Lumer', 12000.00, 25, 'Bakpao empuk hangat dengan cokelat belgian premium yang meleleh saat digigit.', 'uploads/products/bakpao-cokelat.jpg', 1),
(2, 1, 1, 2, 'Bakpao Ayam Cincang', 14000.00, 20, 'Bakpao gurih berisikan daging ayam cincang manis gurih dengan daun bawang pilihan.', 'uploads/products/bakpao-ayam.jpg', 1),
(3, 1, 1, 4, 'Bakpao Pandan Wangi', 12000.00, 15, 'Aroma pandan suji asli berpadu lembutnya isian fla kelapa manis yang pas.', 'uploads/products/bakpao-pandan.jpg', 1),
(4, 1, 1, 5, 'Bakpao Keju Spesial', 15000.00, 18, 'Kombinasi keju cheddar dan mozzarella gurih yang melar sempurna.', 'uploads/products/bakpao-keju.jpg', 1),
(5, 1, 1, 3, 'Bakpao Daging Sapi Lada Hitam', 16000.00, 10, 'Daging sapi cincang istimewa berpadu saus lada hitam pedas gurih mantap.', 'uploads/products/bakpao-daging.jpg', 1),
(6, 2, 2, 1, 'Bakpao Cokelat Kacang Hokky', 13000.00, 30, 'Isian kombinasi cokelat leleh dan kacang cincang sangrai yang harum.', 'uploads/products/bakpao-cokelat.jpg', 1),
(7, 2, 2, 6, 'Bakpao Kacang Hijau Asli', 11000.00, 20, 'Pasta kacang hijau manis legit olahan homemade tanpa pemanis buatan.', 'uploads/products/bakpao-pandan.jpg', 1);

-- Data Alamat Pembeli
INSERT INTO `addresses` (`id`, `user_id`, `label`, `recipient_name`, `phone`, `street_address`, `city`, `postal_code`, `is_default`) VALUES
(1, 3, 'Rumah', 'Rani Putri', '085712345678', 'Jl. Kenanga Blok C4 No. 10, RT 02/05, Kel. Tugu', 'Cimanggis, Depok', '16451', 1);

-- Data Pesanan Contoh
INSERT INTO `orders` (`id`, `order_number`, `buyer_id`, `store_id`, `total_amount`, `shipping_fee`, `grand_total`, `status`, `shipping_address`, `notes`) VALUES
(1, 'BK-202611-001', 3, 1, 26000.00, 10000.00, 36000.00, 'menunggu', 'Jl. Kenanga Blok C4 No. 10, Cimanggis, Depok', 'Tolong dikirim yang hangat ya.'),
(2, 'BK-202611-002', 3, 1, 28000.00, 10000.00, 38000.00, 'diproses', 'Jl. Kenanga Blok C4 No. 10, Cimanggis, Depok', 'Kukus yang matang.'),
(3, 'BK-202611-003', 3, 1, 24000.00, 10000.00, 34000.00, 'dikirim', 'Jl. Kenanga Blok C4 No. 10, Cimanggis, Depok', 'Jangan miring kardusnya.');

-- Data Item Pesanan
INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `product_name`, `price`, `quantity`, `subtotal`) VALUES
(1, 1, 1, 'Bakpao Cokelat Lumer', 12000.00, 1, 12000.00),
(2, 1, 2, 'Bakpao Ayam Cincang', 14000.00, 1, 14000.00),
(3, 2, 2, 'Bakpao Ayam Cincang', 14000.00, 2, 28000.00),
(4, 3, 1, 'Bakpao Cokelat Lumer', 12000.00, 2, 24000.00);

-- Data Pembayaran Contoh
INSERT INTO `payments` (`id`, `order_id`, `payment_method`, `amount`, `status`, `qr_payload`) VALUES
(1, 1, 'qris', 36000.00, 'success', '00020101021226680016ID.BAKPAOKU.WWW011893600911002026110015204581253033605802ID5914BAKPAO BU SARI6005DEPOK62070703A016304'),
(2, 2, 'qris', 38000.00, 'success', '00020101021226680016ID.BAKPAOKU.WWW011893600911002026110025204581253033605802ID5914BAKPAO BU SARI6005DEPOK62070703A016304'),
(3, 3, 'qris', 34000.00, 'success', '00020101021226680016ID.BAKPAOKU.WWW011893600911002026110035204581253033605802ID5914BAKPAO BU SARI6005DEPOK62070703A016304');

