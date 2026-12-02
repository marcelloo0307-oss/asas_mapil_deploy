import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/cart_service.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../widgets/bakpao_image.dart';
import '../../widgets/language_toggle.dart';
import '../../l10n/app_strings.dart';
import 'product_detail_screen.dart';

class BuyerHomeTab extends StatefulWidget {
  final VoidCallback onNavigateToCart;
  final Function(String) onSelectCategory;

  const BuyerHomeTab({
    super.key,
    required this.onNavigateToCart,
    required this.onSelectCategory,
  });

  @override
  State<BuyerHomeTab> createState() => _BuyerHomeTabState();
}

class _BuyerHomeTabState extends State<BuyerHomeTab> {
  bool _isLoading = true;
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  String _selectedCategorySlug = 'Semua';
  String _shippingAddress = 'Jl. Melati No. 12, Sukmajaya, Depok';
  String _searchQuery = '';
  final _searchController = TextEditingController();
  final _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final cats = await ApiService().getCategories();
      final prods = await ApiService().getProducts(
        category: _selectedCategorySlug == 'Semua' ? null : _selectedCategorySlug,
      );
      final addr = await ApiService().getShippingAddress();
      if (mounted) {
        setState(() {
          _categories = cats;
          _products = prods;
          _shippingAddress = addr;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _filterCategory(String slug) {
    setState(() {
      _selectedCategorySlug = slug;
      _searchQuery = '';
      _searchController.clear();
    });
    _loadData();
  }

  List<ProductModel> get _filteredProducts {
    final q = _searchQuery.toLowerCase().trim();
    if (q.isEmpty) return _products;
    return _products.where((p) {
      final matchName = p.name.toLowerCase().contains(q);
      final matchDesc = (p.description ?? '').toLowerCase().contains(q);
      final matchCat = (p.categoryName ?? '').toLowerCase().contains(q);
      return matchName || matchDesc || matchCat;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cartService = CartService();
    final displayProducts = _filteredProducts;

    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primaryOrange,
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. TOP HEADER: BRANDING & ALAMAT (Sesuai Figma Screen 22)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'BakpaoKu',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkBrown,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.primaryOrange),
                              const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    S.t('deliver_to', {'address': _shippingAddress}),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textMuted,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(Icons.keyboard_arrow_down_rounded, size: 15, color: AppTheme.textMuted),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(width: 8),
                    const LanguageToggle(compact: true),
                    const SizedBox(width: 8),

                    // Icon Keranjang dengan Badge
                    ListenableBuilder(
                      listenable: cartService,
                      builder: (context, _) {
                        final count = cartService.totalItemCount;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFF1E3D3)),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.shopping_bag_outlined, color: AppTheme.darkBrown, size: 21),
                                onPressed: widget.onNavigateToCart,
                              ),
                            ),
                            if (count > 0)
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryOrange,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: Text(
                                    '$count',
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 2. INPUT PENCARIAN AKTIF (Figma Screen 22)
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEAD8C0), width: 1.2),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: S.t('search_bao_hint'),
                      hintStyle: const TextStyle(color: Color(0xFFAFA295), fontSize: 13),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.secondaryOrange, size: 22),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18, color: AppTheme.textMuted),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // 3. PROMO BANNER: "Lembutnya bikin jatuh hati." (Sesuai Figma Screen 22: Kartu Cream Lembut)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E6), // Warna cream Figma asli (bukan gradient)
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFFFE0C2), width: 1.2),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFFFD8B3)),
                              ),
                              child: Text(
                                S.t('promo_badge'),
                                style: const TextStyle(
                                  color: AppTheme.darkBrown,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              S.t('promo_title'),
                              style: const TextStyle(
                                color: AppTheme.darkBrown,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryOrange,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                elevation: 0,
                              ),
                              onPressed: () => _filterCategory('Semua'),
                              child: Text(
                                S.t('order_now'),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Gambar Klakat Bambu Bakpao Asli
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.brown.withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            'assets/images/bakpao_hero.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 4. KATEGORI: "Temukan favoritmu" (Figma Screen 22)
                Text(
                  S.t('find_favorite'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildCategoryChip('Semua', S.category('Semua')),
                      _buildCategoryChip('cokelat', S.category('Manis')),
                      _buildCategoryChip('ayam', S.category('Gurih')),
                      _buildCategoryChip('premium', S.category('Paket hemat')),
                      ..._categories
                          .where((c) => !['cokelat', 'ayam', 'premium'].contains(c.slug))
                          .map((c) => _buildCategoryChip(c.slug, S.category(c.name))),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 5. KATALOG PRODUK: "Paling disukai" (Figma Screen 22)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      S.t('most_liked'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                    ),
                    Text(
                      S.t('menu_choices', {'count': displayProducts.length}),
                      style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange)),
                  )
                else if (displayProducts.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 36),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFF1E3D3)),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.search_off_rounded, size: 44, color: Color(0xFFC7B7A3)),
                        const SizedBox(height: 10),
                        Text(
                          _searchQuery.isNotEmpty
                              ? S.t('not_found_query', {'query': _searchQuery})
                              : S.t('no_menu_category'),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown, fontSize: 13.5),
                        ),
                        if (_searchQuery.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: Text(S.t('show_all_menu'), style: const TextStyle(color: AppTheme.primaryOrange, fontSize: 12.5)),
                          ),
                      ],
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayProducts.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final product = displayProducts[index];
                      return _buildProductGridCard(product);
                    },
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String slug, String name) {
    final isSelected = _selectedCategorySlug == slug;
    return GestureDetector(
      onTap: () => _filterCategory(slug),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryOrange : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryOrange : const Color(0xFFEAD8C0),
            width: 1.2,
          ),
        ),
        child: Text(
          name,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppTheme.darkBrown,
          ),
        ),
      ),
    );
  }

  Widget _buildProductGridCard(ProductModel product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1E3D3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(productId: product.id),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Bakpao Asli HD
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                child: SizedBox(
                  width: double.infinity,
                  child: BakpaoImage(
                    imageUrl: product.imageUrl,
                    productName: product.name,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.productName(product.name),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppTheme.darkBrown),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: const [
                      Icon(Icons.star_rounded, size: 14, color: Color(0xFFF4A261)),
                      SizedBox(width: 3),
                      Text(
                        '4.9 (1.2k)',
                        style: TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _currencyFormat.format(product.price),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryOrange),
                      ),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppTheme.creamCard,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.add_rounded, color: AppTheme.primaryOrange, size: 20),
                          onPressed: () {
                            CartService().addToCart(product);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(S.t('added_to_cart', {'name': S.productName(product.name)})),
                                duration: const Duration(seconds: 1),
                                backgroundColor: AppTheme.successGreen,
                              ),
                            );
                          },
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
    );
  }
}
