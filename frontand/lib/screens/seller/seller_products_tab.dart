import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../models/product_model.dart';
import '../../widgets/bakpao_image.dart';
import 'add_edit_product_screen.dart';

class SellerProductsTab extends StatefulWidget {
  const SellerProductsTab({super.key});

  @override
  State<SellerProductsTab> createState() => _SellerProductsTabState();
}

class _SellerProductsTabState extends State<SellerProductsTab> {
  String _selectedFilter = 'semua'; // 'semua', 'aktif', 'habis'
  bool _isLoading = true;
  List<ProductModel> _products = [];
  final _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService().getMyProducts(status: _selectedFilter);
      if (mounted) {
        setState(() {
          _products = list;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onFilterChanged(String filter) {
    setState(() => _selectedFilter = filter);
    _fetchProducts();
  }

  // Dialog Konfirmasi Hapus (Figma 19)
  Future<void> _showDeleteConfirmDialog(ProductModel product) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFFFEBEE),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.delete_outline_rounded, color: AppTheme.dangerRed, size: 36),
            ),
            const SizedBox(height: 18),
            const Text(
              'Hapus produk ini?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
            ),
            const SizedBox(height: 8),
            Text(
              'Produk "${product.name}" akan dihapus permanen dari tokomu.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppTheme.textMuted, height: 1.4),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.dangerRed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Ya, Hapus Produk', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal', style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      try {
        final res = await ApiService().deleteProduct(product.id);
        if (!mounted) return;
        if (res['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Produk berhasil dihapus.'),
              backgroundColor: AppTheme.successGreen,
            ),
          );
          _fetchProducts();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res['message'] ?? 'Gagal menghapus produk.'),
              backgroundColor: AppTheme.dangerRed,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi error: $e'),
            backgroundColor: AppTheme.dangerRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar (Figma 29: Katalog Bakpao Bunda)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Produk saya',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Kelola ${_products.length} produk milik tokomu',
                        style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryOrange,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Tambah', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AddEditProductScreen()),
                      ).then((_) => _fetchProducts());
                    },
                  ),
                ],
              ),
            ),

            // Filter Tabs (Semua, Aktif, Habis)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  _buildFilterChip('semua', 'Semua'),
                  const SizedBox(width: 8),
                  _buildFilterChip('aktif', 'Aktif'),
                  const SizedBox(width: 8),
                  _buildFilterChip('habis', 'Habis'),
                ],
              ),
            ),

            // List Produk (Figma 29)
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange))
                  : _products.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: const BoxDecoration(
                                  color: AppTheme.creamCard,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.bakery_dining_rounded, size: 50, color: AppTheme.secondaryOrange),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Belum ada produk di etalase',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Tekan tombol Tambah untuk membuat menu baru.',
                                style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: AppTheme.primaryOrange,
                          onRefresh: _fetchProducts,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            itemCount: _products.length,
                            itemBuilder: (context, index) {
                              final product = _products[index];
                              return _buildProductCard(product);
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _selectedFilter == key;
    return GestureDetector(
      onTap: () => _onFilterChanged(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.darkBrown : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.darkBrown : const Color(0xFFEAD8C0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppTheme.darkBrown,
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    final isOut = product.stock <= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1E3D3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Gambar Produk HD dengan BakpaoImage (Figma 29)
          SizedBox(
            width: 76,
            height: 76,
            child: BakpaoImage(
              imageUrl: product.imageUrl,
              productName: product.name,
              borderRadius: BorderRadius.circular(14),
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 14),

          // Info Produk
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.darkBrown),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  _currencyFormat.format(product.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppTheme.primaryOrange,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isOut ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isOut ? 'Habis' : 'Stok: ${product.stock} buah',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isOut ? AppTheme.dangerRed : AppTheme.successGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tombol Edit & Hapus (Figma 29)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppTheme.secondaryOrange, size: 20),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditProductScreen(product: product),
                    ),
                  ).then((_) => _fetchProducts());
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.dangerRed, size: 20),
                onPressed: () => _showDeleteConfirmDialog(product),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
