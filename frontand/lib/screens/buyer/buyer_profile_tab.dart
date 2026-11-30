import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/cart_service.dart';
import '../../models/user_model.dart';
import '../auth/login_screen.dart';
import 'cart_screen.dart';

class BuyerProfileTab extends StatefulWidget {
  final VoidCallback onNavigateToOrders;
  const BuyerProfileTab({super.key, required this.onNavigateToOrders});

  @override
  State<BuyerProfileTab> createState() => _BuyerProfileTabState();
}

class _BuyerProfileTabState extends State<BuyerProfileTab> {
  UserModel? _user;
  bool _isLoading = true;
  int _orderCount = 0;
  String _shippingAddress = 'Jl. Melati No. 12, Sukmajaya, Depok';

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);
    try {
      final user = await ApiService().getMe();
      final address = await ApiService().getShippingAddress();
      final orders = await ApiService().getMyBuyerOrders();

      if (mounted) {
        setState(() {
          _user = user;
          _shippingAddress = address;
          _orderCount = orders.length;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- Modal Edit Profil (Nama & Nomor HP) ---
  void _showEditProfileModal() {
    final nameCtrl = TextEditingController(text: _user?.name ?? '');
    final phoneCtrl = TextEditingController(text: _user?.phone ?? '');
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAD8C0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Perbarui Profil',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkBrown,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Nama dan nomor HP akan disimpan langsung ke database.',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 18),

                  const Text(
                    'Nama Lengkap',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(hintText: 'Contoh: Nadia Putri'),
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'Nomor Telepon / WhatsApp',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(hintText: 'Contoh: 081234567890'),
                  ),
                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryOrange,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onPressed: isSaving
                          ? null
                          : () async {
                              final newName = nameCtrl.text.trim();
                              final newPhone = phoneCtrl.text.trim();

                              if (newName.isEmpty || newPhone.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Nama dan nomor telepon wajib diisi.'),
                                    backgroundColor: AppTheme.dangerRed,
                                  ),
                                );
                                return;
                              }

                              setModalState(() => isSaving = true);
                              final res = await ApiService().updateProfile(name: newName, phone: newPhone);

                              if (!modalCtx.mounted) return;
                              Navigator.pop(modalCtx);

                              if (!mounted) return;
                              if (res['success'] == true) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Profil berhasil diperbarui!'),
                                    backgroundColor: AppTheme.successGreen,
                                  ),
                                );
                                _loadProfileData();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(res['message'] ?? 'Gagal memperbarui profil.'),
                                    backgroundColor: AppTheme.dangerRed,
                                  ),
                                );
                              }
                            },
                      child: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              'Simpan Perubahan',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- Modal Edit Alamat Pengiriman Utama ---
  void _showEditAddressModal() {
    final addrCtrl = TextEditingController(text: _shippingAddress);
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAD8C0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Alamat Pengiriman Utama',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkBrown,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Alamat ini akan otomatis digunakan saat checkout pesanan.',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: addrCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Tulis nama jalan, nomor rumah, RT/RW, kecamatan, dan kota...',
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryOrange,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onPressed: isSaving
                          ? null
                          : () async {
                              final text = addrCtrl.text.trim();
                              if (text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Alamat tidak boleh kosong.'),
                                    backgroundColor: AppTheme.dangerRed,
                                  ),
                                );
                                return;
                              }

                              setModalState(() => isSaving = true);
                              await ApiService().saveShippingAddress(text);

                              if (!modalCtx.mounted) return;
                              Navigator.pop(modalCtx);

                              if (!mounted) return;
                              setState(() => _shippingAddress = text);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Alamat pengiriman berhasil diperbarui.'),
                                  backgroundColor: AppTheme.successGreen,
                                ),
                              );
                            },
                      child: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              'Simpan Alamat',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- Modal Konfigurasi Server API ---
  void _showServerSettingsDialog() {
    final controller = TextEditingController(text: ApiService().baseUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Server Backend API', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ubah URL backend jika menguji pada perangkat lain (misal emulator atau HP fisik):',
              style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'http://localhost:5000'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryOrange),
            onPressed: () {
              ApiService().setBaseUrl(controller.text.trim());
              Navigator.pop(ctx);
              _loadProfileData();
            },
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );
  }

  // --- Logout Dialog ---
  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Keluar dari Akun?',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari aplikasi BakpaoKu?',
          style: TextStyle(color: AppTheme.textMuted, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRed),
            onPressed: () async {
              await ApiService().clearAuth();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange));
    }

    final name = _user?.name ?? 'Nadia Putri';
    final email = _user?.email ?? 'nadia@email.com';
    final phone = _user?.phone ?? '0812-3456-7890';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'N';
    final cartCount = CartService().totalItemCount;

    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primaryOrange,
          onRefresh: _loadProfileData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Figma Screen 28: Akun saya)
                const Text(
                  'Akun saya',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBrown,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 16),

                // 1. KARTU PROFIL PENGGUNA (Sesuai Figma Screen 28)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFF1E3D3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF0E0),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: AppTheme.primaryOrange,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkBrown,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              email,
                              style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF0E0),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Pembeli',
                                style: TextStyle(
                                  color: AppTheme.primaryOrange,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. TIGA STAT SINGKAT YANG BERMANFAAT (Pesanan, Keranjang, Alamat)
                Row(
                  children: [
                    Expanded(
                      child: _buildStatChip(
                        icon: Icons.receipt_long_rounded,
                        title: 'Pesanan',
                        value: '$_orderCount Pesanan',
                        onTap: widget.onNavigateToOrders,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatChip(
                        icon: Icons.shopping_bag_outlined,
                        title: 'Keranjang',
                        value: '$cartCount Item',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CartScreen()),
                          ).then((_) => _loadProfileData());
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatChip(
                        icon: Icons.location_on_outlined,
                        title: 'Alamat',
                        value: 'Tersimpan',
                        onTap: _showEditAddressModal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // 3. PENGATURAN AKUN (Figma Screen 28: Ringkas, Rapi & Tidak Kebanyakan)
                const Text(
                  'Pengaturan akun',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                ),
                const SizedBox(height: 10),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFF1E3D3)),
                  ),
                  child: Column(
                    children: [
                      _buildMenuItem(
                        icon: Icons.person_outline_rounded,
                        title: 'Edit profil',
                        subtitle: '$name • $phone',
                        onTap: _showEditProfileModal,
                      ),
                      const Divider(color: Color(0xFFF6ECE0), height: 1),
                      _buildMenuItem(
                        icon: Icons.location_on_outlined,
                        title: 'Alamat pengiriman',
                        subtitle: _shippingAddress,
                        onTap: _showEditAddressModal,
                      ),
                      const Divider(color: Color(0xFFF6ECE0), height: 1),
                      _buildMenuItem(
                        icon: Icons.dns_outlined,
                        title: 'Pengaturan Server API',
                        subtitle: ApiService().baseUrl,
                        onTap: _showServerSettingsDialog,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // 4. TOMBOL KELUAR DARI AKUN (Sesuai Figma Screen 28)
                Center(
                  child: TextButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout_rounded, color: AppTheme.dangerRed, size: 19),
                    label: const Text(
                      'Keluar dari akun',
                      style: TextStyle(
                        color: AppTheme.dangerRed,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Footer (Sesuai Figma Screen 28)
                Center(
                  child: Text(
                    'BakpaoKu v1.0.0 • Dibuat untuk UMKM',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textMuted.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF1E3D3)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF4E6),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppTheme.primaryOrange, size: 18),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Color(0xFFFFF4E6),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppTheme.primaryOrange, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppTheme.darkBrown),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFFC7B7A3)),
    );
  }
}
