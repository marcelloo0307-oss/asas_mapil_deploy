import '../services/language_service.dart';

/// Helper terpusat untuk lokalisasi dwibahasa (English & Bahasa Indonesia).
class S {
  static bool get isEn => LanguageService().isEnglish;

  static String t(String key, [Map<String, dynamic>? params]) {
    final map = isEn ? _en : _id;
    String value = map[key] ?? _id[key] ?? key;
    if (params != null) {
      params.forEach((k, v) {
        value = value.replaceAll('{$k}', v.toString());
      });
    }
    return value;
  }

  /// Terjemahan kategori dari database/slug
  static String category(String? raw) {
    if (raw == null || raw.isEmpty) return t('featured_menu');
    final lower = raw.toLowerCase().trim();
    if (!isEn) {
      switch (lower) {
        case 'semua':
        case 'all':
          return 'Semua';
        case 'manis':
        case 'sweet':
          return 'Manis';
        case 'gurih':
        case 'savory':
          return 'Gurih';
        case 'paket hemat':
        case 'value pack':
          return 'Paket hemat';
        default:
          return raw;
      }
    }
    switch (lower) {
      case 'semua':
      case 'all':
        return 'All';
      case 'manis':
      case 'sweet':
        return 'Sweet';
      case 'gurih':
      case 'savory':
        return 'Savory';
      case 'paket hemat':
      case 'value pack':
        return 'Value Pack';
      case 'cokelat':
      case 'chocolate':
        return 'Chocolate';
      case 'ayam gurih':
      case 'ayam':
        return 'Savory Chicken';
      case 'daging sapi':
      case 'daging-sapi':
        return 'Beef';
      case 'pandan asli':
      case 'pandan':
        return 'Original Pandan';
      case 'keju lumer':
      case 'keju':
        return 'Melted Cheese';
      case 'kacang hijau':
      case 'kacang-hijau':
        return 'Mung Bean';
      case 'paket premium':
      case 'premium':
        return 'Premium Pack';
      default:
        return raw;
    }
  }

  /// Terjemahan status pesanan
  static String orderStatus(String raw) {
    final lower = raw.toLowerCase().trim();
    if (!isEn) {
      switch (lower) {
        case 'semua':
          return 'Semua';
        case 'menunggu':
          return 'Menunggu';
        case 'diproses':
          return 'Diproses';
        case 'dikirim':
          return 'Dikirim';
        case 'selesai':
          return 'Selesai';
        case 'dibatalkan':
          return 'Dibatalkan';
        default:
          return raw.toUpperCase();
      }
    }
    switch (lower) {
      case 'semua':
        return 'All';
      case 'menunggu':
        return 'Pending';
      case 'diproses':
        return 'Processing';
      case 'dikirim':
        return 'Shipping';
      case 'selesai':
        return 'Completed';
      case 'dibatalkan':
        return 'Cancelled';
      default:
        return raw.toUpperCase();
    }
  }

  /// Terjemahan nama produk bawaan (custom product tetap sesuai input penjual)
  static String productName(String name) {
    if (!isEn) return name;
    switch (name) {
      case 'Bakpao Cokelat Lumer':
        return 'Molten Chocolate Bao';
      case 'Bakpao Ayam Cincang':
        return 'Savory Minced Chicken Bao';
      case 'Bakpao Pandan Wangi':
        return 'Fragrant Pandan Custard Bao';
      case 'Bakpao Keju Spesial':
        return 'Special Melted Cheese Bao';
      case 'Bakpao Daging Sapi Lada Hitam':
        return 'Black Pepper Beef Bao';
      case 'Bakpao Cokelat Kacang Hokky':
        return 'Hokky Choco-Peanut Bao';
      case 'Bakpao Kacang Hijau Asli':
        return 'Classic Mung Bean Bao';
      case 'Bakpao Ayam Spesial':
        return 'Special Chicken Bao';
      default:
        return name;
    }
  }

  /// Terjemahan deskripsi produk bawaan
  static String productDesc(String? desc) {
    if (desc == null || desc.isEmpty) return t('default_product_desc');
    if (!isEn) return desc;
    if (desc.contains('cokelat belgian')) {
      return 'Soft steamed bun filled with premium molten Belgian chocolate that melts on every bite.';
    }
    if (desc.contains('daging ayam cincang')) {
      return 'Savory steamed bun filled with sweet-savory minced chicken and fresh spring onions.';
    }
    if (desc.contains('pandan suji')) {
      return 'Authentic fragrant pandan aroma paired with smooth sweet coconut custard filling.';
    }
    if (desc.contains('cheddar dan mozzarella')) {
      return 'Rich combination of savory cheddar and stretchy melted mozzarella cheese.';
    }
    if (desc.contains('lada hitam')) {
      return 'Premium minced beef cooked in a bold, savory black pepper sauce.';
    }
    if (desc.contains('kacang cincang sangrai')) {
      return 'Rich molten chocolate blended with crunchy roasted crushed peanuts.';
    }
    if (desc.contains('kacang hijau manis legit')) {
      return 'Smooth, naturally sweet homemade mung bean paste with zero artificial sweeteners.';
    }
    return desc;
  }

  static const Map<String, String> _en = {
    // Common
    'app_name': 'BakpaoKu',
    'language': 'Language',
    'language_subtitle': 'English / Bahasa Indonesia',
    'cancel': 'Cancel',
    'save': 'Save',
    'apply': 'Apply',
    'done': 'Done',
    'error_prefix': 'Error occurred: {err}',
    'required_fields': 'Please fill in all required fields.',
    'all': 'All',
    'item_count': '{count} items',

    // Splash & Onboarding
    'splash_badge': 'FRESHLY STEAMED, JUST RIGHT',
    'splash_title': 'Warm Bao,\nHappiness in Every\nBite',
    'splash_subtitle': 'Local steamed goodness, now in your hand.',
    'get_started': 'Get Started',
    'skip': 'Skip',
    'onboarding_title': 'Warm steamed bao,\nright at your fingertips.',
    'onboarding_subtitle': 'Discover favorite steamed buns from local artisans. Order easily and enjoy them warm.',

    // Login
    'login_title': 'Welcome back!',
    'login_subtitle': 'Please sign in with your registered account.',
    'email': 'Email',
    'email_hint': 'name@email.com',
    'password': 'Password',
    'remember_me': 'Remember me',
    'forgot_password_link': 'Forgot password?',
    'sign_in': 'Sign In',
    'quick_demo_title': 'Quick Test (Demo Accounts):',
    'demo_seller': 'Seller (Bu Sari)',
    'demo_buyer': 'Buyer (Rani)',
    'no_account_yet': "Don't have an account? ",
    'register_now': 'Register Now',
    'enter_email_password': 'Please enter your email and password.',
    'welcome_back_user': 'Welcome back, {name}!',
    'login_failed': 'Sign in failed.',
    'backend_connect_error': 'Failed to connect to server: {err}',

    // Register & Role
    'create_account': 'Create new account',
    'register_subtitle': 'Start your delicious journey with us.',
    'full_name': 'Full name',
    'full_name_hint': 'Enter your full name',
    'phone_number': 'Phone number',
    'phone_hint': '08xxxxxxxxxx',
    'min_8_chars': 'Minimum 8 characters',
    'confirm_password': 'Confirm password',
    'repeat_password': 'Re-enter password',
    'register_as': 'Register as:',
    'role_buyer': 'Buyer',
    'role_seller': 'Seller (SME)',
    'agree_terms': 'I agree to the applicable terms & conditions',
    'register': 'Sign Up',
    'already_have_account': 'Already have an account? ',
    'name_email_pw_required': 'Name, email, and password are required.',
    'password_mismatch': 'Password confirmation does not match!',
    'agree_terms_required': 'Please agree to the terms & conditions first.',
    'welcome_bakpaoku': 'Welcome to BakpaoKu, {name}!',
    'register_failed': 'Registration failed.',
    'choose_role_title': 'Who would you like to be?',
    'choose_role_subtitle': 'Choose a role to customize your account features.',
    'i_am_buyer': 'I am a Buyer',
    'i_am_buyer_desc': 'Buy freshly steamed bao varieties, enjoy promos, and track your orders in real time.',
    'i_am_seller': 'I am a Seller (SME)',
    'i_am_seller_desc': 'Open your digital store, upload bao products, manage stock & orders, and grow your business.',

    // Forgot & Reset Password
    'forgot_title': 'Forgot password?',
    'forgot_subtitle': "Don't worry, we can help. Enter the email linked to your BakpaoKu account.",
    'send_code': 'Send verification code',
    'back_to_login': 'Back to sign in',
    'enter_your_email': 'Please enter your email.',
    'email_not_found': 'Email not found.',
    'new_password_title': 'New password',
    'new_password_subtitle': 'Enter the verification code from your email, then create a new password to secure your account.',
    'verification_code': 'Verification code',
    'code_hint': '6-digit code from email',
    'new_password': 'New password',
    'confirm_new_password': 'Confirm new password',
    'repeat_new_password': 'Re-enter new password',
    'save_password': 'Save password',
    'fill_new_password': 'Please enter your new password and confirmation.',
    'password_update_failed': 'Failed to update password.',
    'password_updated_title': 'Password updated!',
    'password_updated_desc': 'Your account password has been changed successfully. Please sign in again with your new password.',
    'back_to_sign_in': 'Back to Sign In',

    // Buyer Main Navigation
    'nav_home': 'Home',
    'nav_explore': 'Explore',
    'nav_cart': 'Cart',
    'nav_orders': 'Orders',
    'nav_profile': 'Profile',

    // Buyer Home
    'deliver_to': 'Deliver to: {address}',
    'search_bao_hint': 'Search chocolate, chicken, pandan bao...',
    'promo_badge': 'WARM EVERY DAY',
    'promo_title': 'So soft you will\nfall in love.',
    'order_now': 'Order now',
    'find_favorite': 'Find your favorite',
    'most_liked': 'Most popular',
    'menu_choices': '{count} menu options',
    'not_found_query': 'No bao found for "{query}"',
    'no_menu_category': 'No menu items in this category yet',
    'show_all_menu': 'Show all menu',
    'added_to_cart': '{name} added to cart!',

    // Buyer Explore
    'explore_bao': 'Explore bao',
    'explore_search_hint': 'Search chocolate, beef, chicken...',
    'bao_not_found': 'No bao found',
    'try_other_keyword': 'Try another keyword or category.',

    // Product Detail
    'product_detail': 'Product Detail',
    'product_not_found': 'Product not found.',
    'featured_menu': 'Featured Menu',
    'stock_left': 'Stock: {stock} pcs',
    'out_of_stock': 'Out of Stock',
    'rating_reviews': '4.9 (120 reviews)',
    'sold_count': '250+ sold',
    'store_open_daily': 'Open daily',
    'product_description': 'Product description',
    'default_product_desc': 'Soft outside, generously filled inside. Steamed fresh daily using a traditional family recipe with no preservatives.',
    'order_quantity': 'Quantity',
    'add_to_cart': '+ Add to Cart',
    'qty_added_to_cart': '{qty} x {name} added to cart!',
    'view_cart': 'View Cart',

    // Cart
    'my_cart': 'My Cart',
    'cart_empty': 'Your cart is empty',
    'cart_empty_sub': 'Let\'s pick your favorite warm steamed bao!',
    'start_shopping': 'Start Shopping',
    'delicious_picks': 'Your delicious picks',
    'cart_ready_sub': '{count} selected items ready to enjoy warm',
    'order_subtotal': 'Order subtotal:',
    'courier_shipping': 'Courier delivery fee:',
    'total_payment': 'Total payment:',
    'proceed_checkout': 'Proceed to Checkout',

    // Checkout & Payment Success
    'checkout': 'Checkout',
    'shipping_address': 'Shipping Address',
    'recipient_name': 'Recipient Name',
    'mobile_number': 'Phone Number',
    'full_address': 'Full Address',
    'bao_list': 'Order Items',
    'seller_notes_hint': 'Notes for seller (e.g. pack separately)',
    'payment_method': 'Payment Method',
    'pay_qris': 'QRIS (All E-Wallets / Mobile Banking)',
    'pay_transfer': 'Automatic Bank Transfer',
    'pay_cod': 'Cash on Delivery (COD)',
    'products_total': 'Subtotal:',
    'shipping_fee': 'Delivery Fee:',
    'grand_total': 'Grand Total:',
    'pay_now': 'Pay Now',
    'checkout_validation': 'Recipient name, phone number, and address are required.',
    'cart_is_empty_err': 'Shopping cart is empty!',
    'order_failed': 'Failed to create order.',
    'order_received_title': 'Yay, order received!',
    'order_received_desc': 'Your order has been sent to the store kitchen to be steamed fresh and warm.',
    'order_number_label': 'Order Number:',
    'payment_method_label': 'Payment Method:',
    'qris_instant': 'Instant QRIS',
    'track_order': 'Track Order',
    'back_to_home': 'Back to Home',

    // Order History & Tracking
    'my_orders': 'My Orders',
    'no_order_history': 'No order history yet',
    'default_store': 'Bao Store',
    'shipping_detail': 'Delivery Detail',
    'order_not_found': 'Order not found.',
    'status_preparing': 'Order is Being Prepared',
    'status_steaming': 'Your Bao is Steaming Hot!',
    'status_on_the_way': 'Your Bao is on the Way!',
    'status_arrived': 'Order Has Arrived!',
    'eta_banner': 'ESTIMATED ARRIVAL: 15:30 - 16:00 WIB',
    'order_number_short': 'Order Number: {number}',
    'courier_info': 'Instant Courier • Beat D 1487 SA',
    'calling_courier': 'Calling courier...',
    'order_journey': 'Order journey',
    'step_shipping_title': 'Out for delivery',
    'step_shipping_desc': 'Courier is heading to your address',
    'step_ready_title': 'Order ready for pickup',
    'step_ready_desc': 'Bao steamed fresh and neatly packed',
    'step_paid_title': 'Payment confirmed',
    'step_paid_desc': '{store} received your order',
    'step_created_title': 'Order created',
    'step_created_desc': 'Waiting for kitchen confirmation',
    'destination_address': 'Destination Address',

    // Buyer Profile
    'my_account': 'My Account',
    'stat_orders': 'Orders',
    'stat_orders_val': '{count} Orders',
    'stat_cart': 'Cart',
    'stat_cart_val': '{count} Items',
    'stat_address': 'Address',
    'stat_saved': 'Saved',
    'account_settings': 'Account Settings',
    'edit_profile': 'Edit Profile',
    'edit_profile_title': 'Update Profile',
    'edit_profile_desc': 'Name and phone number will be saved directly to the database.',
    'name_hint_example': 'Example: Nadia Putri',
    'phone_hint_example': 'Example: 081234567890',
    'name_phone_required': 'Name and phone number are required.',
    'profile_updated': 'Profile updated successfully!',
    'profile_update_failed': 'Failed to update profile.',
    'save_changes': 'Save Changes',
    'primary_shipping_address': 'Primary Shipping Address',
    'primary_address_desc': 'This address will be used automatically during checkout.',
    'address_hint': 'Street name, house number, district, and city...',
    'address_empty_err': 'Address cannot be empty.',
    'address_updated': 'Shipping address updated successfully.',
    'save_address': 'Save Address',
    'api_settings': 'Server API Settings',
    'api_settings_desc': 'Change backend URL if testing on another device or deployment:',
    'logout': 'Sign Out',
    'logout_title': 'Sign Out?',
    'logout_buyer_desc': 'Are you sure you want to sign out of BakpaoKu?',
    'yes_logout': 'Yes, Sign Out',
    'app_footer': 'BakpaoKu v1.0.0 • Built for Local SMEs',

    // Seller Navigation & Dashboard
    'nav_overview': 'Overview',
    'nav_products': 'Products',
    'nav_my_store': 'My Store',
    'hello_store': 'Hello, {name}!',
    'monthly_revenue': 'Revenue this month',
    'incoming_orders': 'Incoming orders',
    'active_products': 'Active products',
    'manage_store': 'Manage store',
    'add_new_product': '+ Add new product',
    'low_stock_warning': 'Low stock alert: Pandan Bao has 5 pcs remaining',
    'needs_processing': 'Needs processing',
    'see_all': 'See all',
    'no_orders_to_process': 'No orders need processing right now',
    'badge_new': 'NEW',
    'accept_process_order': 'Accept & process order',
    'view_order_detail': 'View order details',

    // Seller Products & Add/Edit
    'my_products': 'My Products',
    'manage_n_products': 'Manage {count} products in your store',
    'add_btn': 'Add',
    'filter_all': 'All',
    'filter_active': 'Active',
    'filter_out': 'Out of Stock',
    'no_products_yet': 'No products in your showcase yet',
    'tap_add_product': 'Tap Add to create a new menu item.',
    'delete_product_title': 'Delete this product?',
    'delete_product_desc': 'Product "{name}" will be permanently deleted from your store.',
    'yes_delete_product': 'Yes, Delete Product',
    'product_deleted': 'Product deleted successfully.',
    'product_delete_failed': 'Failed to delete product.',
    'edit_product': 'Edit Product',
    'add_product': 'Add Product',
    'product_photo': 'Product Photo',
    'choose_gallery': 'Choose from gallery',
    'take_camera': 'Take photo with camera',
    'pick_image_failed': 'Failed to pick image: {err}',
    'tap_upload_photo': 'Tap to upload bao photo',
    'photo_format_hint': 'JPG, PNG, WEBP format (Max 5MB)',
    'product_name': 'Product Name',
    'product_name_hint': 'e.g. Molten Chocolate Bao',
    'price_rp': 'Price (IDR)',
    'stock_pcs': 'Stock (Pcs)',
    'category': 'Category',
    'select_category': 'Select Category',
    'product_desc_hint': 'Describe the flavor, filling ingredients, or specialty of your bao...',
    'active_status_label': 'Active Product Status (Visible in store)',
    'save_product': 'Save Product',
    'changes_saved': 'Changes saved!',
    'product_added': 'Product added successfully!',
    'product_ready_sub': 'Your bao product is now visible to buyers.',
    'product_fields_required': 'Name, price, stock, and category are required!',
    'valid_number_required': 'Price and stock must be valid numbers.',
    'save_product_failed': 'Failed to save product.',

    // Seller Orders & Detail
    'incoming_orders_title': 'Incoming Orders',
    'no_orders_status': 'No {status} orders',
    'ordered_on': 'Ordered on {date}',
    'buyer_info': 'Buyer Information',
    'notes_prefix': 'Notes: {notes}',
    'order_items': 'Order Items',
    'subtotal_label': 'Subtotal:',
    'status_changed': 'Order status updated to "{status}".',
    'status_change_failed': 'Failed to update status.',
    'btn_accept_steam': 'Accept & Process Order (Steam)',
    'btn_reject_cancel': 'Reject / Cancel Order',
    'btn_ship_courier': 'Hand Over to Courier',
    'btn_mark_done': 'Mark Order as Completed',
    'order_already_status': 'Order status is {status}',

    // Seller Store & Profile
    'store_profile': 'Store Profile',
    'my_store_default': 'My Store',
    'default_slogan': 'Traditional Steamed Goodness',
    'edit_store_profile': 'Edit Store Profile',
    'edit_store_subtitle': 'Change store name, slogan, and address',
    'operating_hours': 'Opening & Operating Hours',
    'operating_hours_sub': 'Daily • 07:00 - 21:00 WIB',
    'api_settings_seller_sub': 'Change Express.js / Vercel Backend URL',
    'logout_seller_desc': 'You will be signed out from this store session.',
    'store_settings': 'Store Settings',
    'verified_store': 'Verified Store',
    'store_name': 'Store Name',
    'store_phone': 'Store Phone Number',
    'store_address': 'Store Address',
    'store_hours': 'Operating Hours',
    'store_status': 'Store Status',
    'accepting_orders': 'Accepting orders from buyers',
    'temporarily_closed': 'Temporarily closed',
    'save_settings': 'Save Settings',
    'store_name_empty': 'Store name cannot be empty!',
    'store_saved': 'Store settings saved successfully!',
    'store_save_failed': 'Failed to save store settings.',
  };

  static const Map<String, String> _id = {
    // Common
    'app_name': 'BakpaoKu',
    'language': 'Bahasa',
    'language_subtitle': 'Bahasa Indonesia / English',
    'cancel': 'Batal',
    'save': 'Simpan',
    'apply': 'Terapkan',
    'done': 'Selesai',
    'error_prefix': 'Terjadi error: {err}',
    'required_fields': 'Mohon lengkapi semua kolom wajib.',
    'all': 'Semua',
    'item_count': '{count} item',

    // Splash & Onboarding
    'splash_badge': 'DIBUAT HANGAT, DINIKMATI PAS',
    'splash_title': 'Bakpao Hangat,\nKebahagiaan di Setiap\nGigitan',
    'splash_subtitle': 'Kelezatan lokal, kini di genggaman.',
    'get_started': 'Mulai sekarang',
    'skip': 'Lewati',
    'onboarding_title': 'Hangatnya bakpao,\nsedekat genggaman.',
    'onboarding_subtitle': 'Temukan bakpao favorit dari UMKM lokal. Pesan mudah, nikmati selagi hangat.',

    // Login
    'login_title': 'Selamat datang lagi!',
    'login_subtitle': 'Silakan masuk dengan akun yang sudah terdaftar.',
    'email': 'Email',
    'email_hint': 'nama@email.com',
    'password': 'Password',
    'remember_me': 'Ingat saya',
    'forgot_password_link': 'Lupa kata sandi?',
    'sign_in': 'Masuk',
    'quick_demo_title': 'Uji Coba Cepat (Akun Ujian):',
    'demo_seller': 'Penjual (Bu Sari)',
    'demo_buyer': 'Pembeli (Rani)',
    'no_account_yet': 'Belum punya akun? ',
    'register_now': 'Daftar Sekarang',
    'enter_email_password': 'Mohon masukkan email dan password.',
    'welcome_back_user': 'Selamat datang kembali, {name}!',
    'login_failed': 'Login gagal.',
    'backend_connect_error': 'Gagal terhubung ke backend: {err}',

    // Register & Role
    'create_account': 'Buat akun baru',
    'register_subtitle': 'Mulai perjalanan lezatmu bersama kami.',
    'full_name': 'Nama lengkap',
    'full_name_hint': 'Masukkan nama lengkap',
    'phone_number': 'Nomor telepon',
    'phone_hint': '08xxxxxxxxxx',
    'min_8_chars': 'Minimal 8 karakter',
    'confirm_password': 'Konfirmasi kata sandi',
    'repeat_password': 'Ulangi kata sandi',
    'register_as': 'Daftar sebagai:',
    'role_buyer': 'Pembeli',
    'role_seller': 'Penjual (UMKM)',
    'agree_terms': 'Saya menyetujui syarat & ketentuan yang berlaku',
    'register': 'Daftar',
    'already_have_account': 'Sudah punya akun? ',
    'name_email_pw_required': 'Nama, email, dan kata sandi wajib diisi.',
    'password_mismatch': 'Konfirmasi kata sandi tidak cocok!',
    'agree_terms_required': 'Mohon setujui syarat & ketentuan terlebih dahulu.',
    'welcome_bakpaoku': 'Selamat datang di BakpaoKu, {name}!',
    'register_failed': 'Gagal mendaftar.',
    'choose_role_title': 'Kamu ingin jadi apa?',
    'choose_role_subtitle': 'Pilih peran untuk menyesuaikan fitur akunmu.',
    'i_am_buyer': 'Saya Pembeli',
    'i_am_buyer_desc': 'Beli aneka bakpao kukus hangat, nikmati promo menarik, dan lacak pesananmu secara real-time.',
    'i_am_seller': 'Saya Penjual (UMKM)',
    'i_am_seller_desc': 'Buka toko digitalmu, upload produk bakpao, kelola stok & pesanan, dan kembangkan bisnismu.',

    // Forgot & Reset Password
    'forgot_title': 'Lupa kata sandi?',
    'forgot_subtitle': 'Tenang, kami bantu. Masukkan email yang terhubung dengan akun BakpaoKu.',
    'send_code': 'Kirim kode verifikasi',
    'back_to_login': 'Kembali ke halaman masuk',
    'enter_your_email': 'Mohon masukkan email Anda.',
    'email_not_found': 'Email tidak ditemukan.',
    'new_password_title': 'Kata sandi baru',
    'new_password_subtitle': 'Masukkan kode dari email, lalu buat kata sandi baru untuk mengamankan akunmu.',
    'verification_code': 'Kode verifikasi',
    'code_hint': '6 digit kode dari email',
    'new_password': 'Kata sandi baru',
    'confirm_new_password': 'Konfirmasi kata sandi baru',
    'repeat_new_password': 'Ulangi kata sandi baru',
    'save_password': 'Simpan kata sandi',
    'fill_new_password': 'Mohon isi kata sandi baru dan konfirmasinya.',
    'password_update_failed': 'Gagal memperbarui kata sandi.',
    'password_updated_title': 'Password diperbarui!',
    'password_updated_desc': 'Password akunmu telah berhasil diubah. Silakan masuk kembali dengan password baru.',
    'back_to_sign_in': 'Kembali Masuk',

    // Buyer Main Navigation
    'nav_home': 'Beranda',
    'nav_explore': 'Jelajahi',
    'nav_cart': 'Keranjang',
    'nav_orders': 'Pesanan',
    'nav_profile': 'Profil',

    // Buyer Home
    'deliver_to': 'Dikirim ke: {address}',
    'search_bao_hint': 'Cari bakpao cokelat, ayam, pandan...',
    'promo_badge': 'HANGAT SETIAP HARI',
    'promo_title': 'Lembutnya bikin\njatuh hati.',
    'order_now': 'Pesan sekarang',
    'find_favorite': 'Temukan favoritmu',
    'most_liked': 'Paling disukai',
    'menu_choices': '{count} pilihan menu',
    'not_found_query': 'Tidak ditemukan bakpao "{query}"',
    'no_menu_category': 'Belum ada menu di kategori ini',
    'show_all_menu': 'Tampilkan semua menu',
    'added_to_cart': '{name} dimasukkan ke keranjang!',

    // Buyer Explore
    'explore_bao': 'Jelajahi bakpao',
    'explore_search_hint': 'Cari rasa cokelat, daging, ayam...',
    'bao_not_found': 'Bakpao tidak ditemukan',
    'try_other_keyword': 'Coba kata kunci pencarian atau kategori lain.',

    // Product Detail
    'product_detail': 'Detail Produk',
    'product_not_found': 'Produk tidak ditemukan.',
    'featured_menu': 'Menu Pilihan',
    'stock_left': 'Stok: {stock} buah',
    'out_of_stock': 'Stok Habis',
    'rating_reviews': '4.9 (120 ulasan)',
    'sold_count': 'Terjual 250+',
    'store_open_daily': 'Buka setiap hari',
    'product_description': 'Deskripsi produk',
    'default_product_desc': 'Lembut di luar, isian lezat melimpah di dalam. Dikukus segar setiap hari dari resep turun-temurun tanpa bahan pengawet.',
    'order_quantity': 'Jumlah pesanan',
    'add_to_cart': '+ Keranjang',
    'qty_added_to_cart': '{qty} x {name} dimasukkan ke keranjang!',
    'view_cart': 'Lihat Keranjang',

    // Cart
    'my_cart': 'Keranjang saya',
    'cart_empty': 'Keranjangmu masih kosong',
    'cart_empty_sub': 'Yuk, pilih bakpao kukus hangat kesukaanmu!',
    'start_shopping': 'Mulai Belanja',
    'delicious_picks': 'Pilihan lezatmu',
    'cart_ready_sub': '{count} produk pilihan siap disantap hangat',
    'order_subtotal': 'Subtotal pesanan:',
    'courier_shipping': 'Ongkos kirim kurir:',
    'total_payment': 'Total pembayaran:',
    'proceed_checkout': 'Lanjut ke Pembayaran',

    // Checkout & Payment Success
    'checkout': 'Checkout',
    'shipping_address': 'Alamat Pengiriman',
    'recipient_name': 'Nama Penerima',
    'mobile_number': 'No. Handphone',
    'full_address': 'Alamat Lengkap',
    'bao_list': 'Daftar Bakpao',
    'seller_notes_hint': 'Catatan untuk penjual (misal: bungkus terpisah)',
    'payment_method': 'Metode Pembayaran',
    'pay_qris': 'QRIS (Semua E-Wallet / Mobile Banking)',
    'pay_transfer': 'Transfer Bank Otomatis',
    'pay_cod': 'Bayar Tunai saat Terima (COD)',
    'products_total': 'Total Produk:',
    'shipping_fee': 'Ongkos Kirim:',
    'grand_total': 'Total Tagihan:',
    'pay_now': 'Bayar Sekarang',
    'checkout_validation': 'Nama penerima, nomor HP, dan alamat wajib diisi.',
    'cart_is_empty_err': 'Keranjang belanja kosong!',
    'order_failed': 'Gagal membuat pesanan.',
    'order_received_title': 'Yeay, pesanan diterima!',
    'order_received_desc': 'Pesananmu telah diteruskan ke dapur toko untuk dikukus hangat.',
    'order_number_label': 'Nomor Pesanan:',
    'payment_method_label': 'Metode Pembayaran:',
    'qris_instant': 'QRIS Instan',
    'track_order': 'Lacak Pesanan',
    'back_to_home': 'Kembali ke Beranda',

    // Order History & Tracking
    'my_orders': 'Pesanan saya',
    'no_order_history': 'Belum ada riwayat pesanan',
    'default_store': 'Toko Bakpao',
    'shipping_detail': 'Detail pengiriman',
    'order_not_found': 'Pesanan tidak ditemukan.',
    'status_preparing': 'Pesanan Sedang Disiapkan',
    'status_steaming': 'Bakpao Sedang Dikukus Hangat!',
    'status_on_the_way': 'Bakpaomu Sedang di Jalan!',
    'status_arrived': 'Pesanan Telah Tiba!',
    'eta_banner': 'ESTIMASI TIBA: 15.30 - 16.00 WIB',
    'order_number_short': 'Nomor Pesanan: {number}',
    'courier_info': 'Kurir Instan • Motor Beat D 1487 SA',
    'calling_courier': 'Menghubungi kurir...',
    'order_journey': 'Perjalanan pesanan',
    'step_shipping_title': 'Dalam pengiriman',
    'step_shipping_desc': 'Kurir sedang menuju ke alamatmu',
    'step_ready_title': 'Pesanan siap dikirim',
    'step_ready_desc': 'Bakpao selesai dikukus hangat dan dipacking',
    'step_paid_title': 'Pembayaran terkonfirmasi',
    'step_paid_desc': 'Toko {store} menerima pesanan',
    'step_created_title': 'Pesanan dibuat',
    'step_created_desc': 'Menunggu konfirmasi dapur',
    'destination_address': 'Alamat Tujuan',

    // Buyer Profile
    'my_account': 'Akun saya',
    'stat_orders': 'Pesanan',
    'stat_orders_val': '{count} Pesanan',
    'stat_cart': 'Keranjang',
    'stat_cart_val': '{count} Item',
    'stat_address': 'Alamat',
    'stat_saved': 'Tersimpan',
    'account_settings': 'Pengaturan akun',
    'edit_profile': 'Edit profil',
    'edit_profile_title': 'Perbarui Profil',
    'edit_profile_desc': 'Nama dan nomor HP akan disimpan langsung ke database.',
    'name_hint_example': 'Contoh: Nadia Putri',
    'phone_hint_example': 'Contoh: 081234567890',
    'name_phone_required': 'Nama dan nomor telepon wajib diisi.',
    'profile_updated': 'Profil berhasil diperbarui!',
    'profile_update_failed': 'Gagal memperbarui profil.',
    'save_changes': 'Simpan Perubahan',
    'primary_shipping_address': 'Alamat Pengiriman Utama',
    'primary_address_desc': 'Alamat ini akan otomatis digunakan saat checkout pesanan.',
    'address_hint': 'Tulis nama jalan, nomor rumah, RT/RW, kecamatan, dan kota...',
    'address_empty_err': 'Alamat tidak boleh kosong.',
    'address_updated': 'Alamat pengiriman berhasil diperbarui.',
    'save_address': 'Simpan Alamat',
    'api_settings': 'Pengaturan Server API',
    'api_settings_desc': 'Ubah URL backend jika menguji pada perangkat lain (emulator / deployment):',
    'logout': 'Keluar dari akun',
    'logout_title': 'Keluar dari Akun?',
    'logout_buyer_desc': 'Apakah Anda yakin ingin keluar dari aplikasi BakpaoKu?',
    'yes_logout': 'Ya, Keluar',
    'app_footer': 'BakpaoKu v1.0.0 • Dibuat untuk UMKM',

    // Seller Navigation & Dashboard
    'nav_overview': 'Ringkasan',
    'nav_products': 'Produk',
    'nav_my_store': 'Toko saya',
    'hello_store': 'Halo, {name}!',
    'monthly_revenue': 'Pendapatan bulan ini',
    'incoming_orders': 'Pesanan masuk',
    'active_products': 'Produk aktif',
    'manage_store': 'Kelola toko',
    'add_new_product': '+ Tambah produk baru',
    'low_stock_warning': 'Stok mulai menipis: Bakpao Pandan tersisa 5 buah',
    'needs_processing': 'Perlu diproses',
    'see_all': 'Lihat semua',
    'no_orders_to_process': 'Tidak ada pesanan yang perlu diproses',
    'badge_new': 'BARU',
    'accept_process_order': 'Terima & proses pesanan',
    'view_order_detail': 'Lihat detail pesanan',

    // Seller Products & Add/Edit
    'my_products': 'Produk saya',
    'manage_n_products': 'Kelola {count} produk milik tokomu',
    'add_btn': 'Tambah',
    'filter_all': 'Semua',
    'filter_active': 'Aktif',
    'filter_out': 'Habis',
    'no_products_yet': 'Belum ada produk di etalase',
    'tap_add_product': 'Tekan tombol Tambah untuk membuat menu baru.',
    'delete_product_title': 'Hapus produk ini?',
    'delete_product_desc': 'Produk "{name}" akan dihapus permanen dari tokomu.',
    'yes_delete_product': 'Ya, Hapus Produk',
    'product_deleted': 'Produk berhasil dihapus.',
    'product_delete_failed': 'Gagal menghapus produk.',
    'edit_product': 'Edit produk',
    'add_product': 'Tambah produk',
    'product_photo': 'Foto Produk',
    'choose_gallery': 'Pilih dari galeri',
    'take_camera': 'Ambil foto dari kamera',
    'pick_image_failed': 'Gagal memilih gambar: {err}',
    'tap_upload_photo': 'Sentuh untuk upload foto bakpao',
    'photo_format_hint': 'Format JPG, PNG, WEBP (Maks 5MB)',
    'product_name': 'Nama Produk',
    'product_name_hint': 'Misal: Bakpao Cokelat Lumer',
    'price_rp': 'Harga (Rp)',
    'stock_pcs': 'Stok (Pcs)',
    'category': 'Kategori',
    'select_category': 'Pilih Kategori',
    'product_desc_hint': 'Tuliskan deskripsi rasa, isian bahan, atau keunikan bakpaomu...',
    'active_status_label': 'Status Produk Aktif (Tampil di etalase)',
    'save_product': 'Simpan Produk',
    'changes_saved': 'Perubahan disimpan!',
    'product_added': 'Produk berhasil ditambahkan!',
    'product_ready_sub': 'Produk bakpaomu kini siap dilihat oleh para pembeli.',
    'product_fields_required': 'Nama, harga, stok, dan kategori wajib diisi!',
    'valid_number_required': 'Harga dan stok harus berupa angka valid.',
    'save_product_failed': 'Gagal menyimpan produk.',

    // Seller Orders & Detail
    'incoming_orders_title': 'Pesanan masuk',
    'no_orders_status': 'Tidak ada pesanan ({status})',
    'ordered_on': 'Dipesan pada {date}',
    'buyer_info': 'Informasi Pembeli',
    'notes_prefix': 'Catatan: {notes}',
    'order_items': 'Item Pesanan',
    'subtotal_label': 'Subtotal:',
    'status_changed': 'Status pesanan berhasil diubah menjadi "{status}".',
    'status_change_failed': 'Gagal mengubah status.',
    'btn_accept_steam': 'Terima & Proses Pesanan (Kukus)',
    'btn_reject_cancel': 'Tolak / Batalkan Pesanan',
    'btn_ship_courier': 'Kirim Pesanan ke Kurir',
    'btn_mark_done': 'Tandai Pesanan Selesai Diterima',
    'order_already_status': 'Pesanan telah berstatus {status}',

    // Seller Store & Profile
    'store_profile': 'Profil toko',
    'my_store_default': 'Toko Saya',
    'default_slogan': 'Kelezatan Bakpao Tradisional',
    'edit_store_profile': 'Edit Profil Toko',
    'edit_store_subtitle': 'Ubah nama toko, slogan, dan alamat',
    'operating_hours': 'Jam Buka & Operasional',
    'operating_hours_sub': 'Setiap Hari • 07:00 - 21:00 WIB',
    'api_settings_seller_sub': 'Ubah URL Backend Express.js / Vercel',
    'logout_seller_desc': 'Anda akan keluar dari sesi toko ini.',
    'store_settings': 'Pengaturan toko',
    'verified_store': 'Toko terverifikasi',
    'store_name': 'Nama toko',
    'store_phone': 'Nomor telepon toko',
    'store_address': 'Alamat toko',
    'store_hours': 'Jam operasional',
    'store_status': 'Status toko',
    'accepting_orders': 'Terima pesanan dari pembeli',
    'temporarily_closed': 'Tutup sementara',
    'save_settings': 'Simpan pengaturan',
    'store_name_empty': 'Nama toko tidak boleh kosong!',
    'store_saved': 'Pengaturan toko berhasil disimpan!',
    'store_save_failed': 'Gagal menyimpan.',
  };
}

