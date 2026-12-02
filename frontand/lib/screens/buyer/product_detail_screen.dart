import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/cart_service.dart';
import '../../models/product_model.dart';
import '../../widgets/bakpao_image.dart';
import '../../l10n/app_strings.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isLoading = true;
  ProductModel? _product;
  int _quantity = 1;
  final _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() => _isLoading = true);
    try {
      final p = await ApiService().getProductById(widget.productId);
      if (mounted) {
        setState(() {
          _product = p;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.creamBg,
        body: Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange)),
      );
    }

    if (_product == null) {
      return Scaffold(
        backgroundColor: AppTheme.creamBg,
        appBar: AppBar(title: Text(S.t('product_detail'))),
        body: Center(child: Text(S.t('product_not_found'))),
      );
    }

    final product = _product!;

    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      body: Stack(
        children: [
          // Content Scroll
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gambar Hero Produk HD (Figma 23)
                SizedBox(
                  width: double.infinity,
                  height: 330,
                  child: BakpaoImage(
                    imageUrl: product.imageUrl,
                    productName: product.name,
                    fit: BoxFit.cover,
                  ),
                ),

                // Detail Box
                Container(
                  transform: Matrix4.translationValues(0, -20, 0),
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  decoration: const BoxDecoration(
                    color: AppTheme.creamBg,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.creamCard,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              S.category(product.categoryName),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryOrange,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: product.stock > 0 ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              product.stock > 0 ? S.t('stock_left', {'stock': product.stock}) : S.t('out_of_stock'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: product.stock > 0 ? AppTheme.successGreen : AppTheme.dangerRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        S.productName(product.name),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkBrown,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _currencyFormat.format(product.price),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryOrange,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Rating & Terjual (Figma 23)
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 18, color: Color(0xFFF4A261)),
                          const SizedBox(width: 4),
                          Text(
                            S.t('rating_reviews'),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.darkBrown),
                          ),
                          const SizedBox(width: 8),
                          const Text('•', style: TextStyle(color: AppTheme.textMuted)),
                          const SizedBox(width: 8),
                          Text(
                            S.t('sold_count'),
                            style: const TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Store Info Card (Figma 23: Bakpao Bunda)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF1E3D3)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                color: AppTheme.creamCard,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.storefront_rounded, color: AppTheme.primaryOrange, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.storeName ?? 'Bakpao Bunda',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkBrown),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    product.storeAddress ?? 'Bandung • ${S.t('store_open_daily')}',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Deskripsi (Figma 23)
                      Text(
                        S.t('product_description'),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        S.productDesc(product.description),
                        style: const TextStyle(fontSize: 13.5, color: AppTheme.textDark, height: 1.6),
                      ),
                      const SizedBox(height: 24),

                      // Atur Jumlah Beli
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            S.t('order_quantity'),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFEAD8C0)),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, size: 18, color: AppTheme.darkBrown),
                                  onPressed: () {
                                    if (_quantity > 1) setState(() => _quantity--);
                                  },
                                ),
                                Text(
                                  '$_quantity',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add, size: 18, color: AppTheme.primaryOrange),
                                  onPressed: () {
                                    if (_quantity < product.stock) setState(() => _quantity++);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Top Action Buttons (Back & Cart)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppTheme.darkBrown),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined, color: AppTheme.darkBrown),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CartScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Bottom Bar CTA (Figma 23: + Keranjang)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                border: const Border(top: BorderSide(color: Color(0xFFF1E3D3), width: 1)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, -4)),
                ],
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryOrange,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                    ),
                    icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 20),
                    label: Text(S.t('add_to_cart'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    onPressed: product.stock <= 0
                        ? null
                        : () {
                            CartService().addToCart(product, quantity: _quantity);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(S.t('qty_added_to_cart', {'qty': _quantity, 'name': S.productName(product.name)})),
                                backgroundColor: AppTheme.successGreen,
                                action: SnackBarAction(
                                  label: S.t('view_cart'),
                                  textColor: Colors.white,
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const CartScreen()),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
