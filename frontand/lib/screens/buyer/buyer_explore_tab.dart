import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../widgets/bakpao_image.dart';
import '../../l10n/app_strings.dart';
import 'product_detail_screen.dart';

class BuyerExploreTab extends StatefulWidget {
  final String? initialCategory;
  const BuyerExploreTab({super.key, this.initialCategory});

  @override
  State<BuyerExploreTab> createState() => _BuyerExploreTabState();
}

class _BuyerExploreTabState extends State<BuyerExploreTab> {
  final _searchController = TextEditingController();
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  String _selectedCategory = 'Semua';
  bool _isLoading = true;
  final _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null) {
      _selectedCategory = widget.initialCategory!;
    }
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
        category: _selectedCategory == 'Semua' ? null : _selectedCategory,
        search: _searchController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _categories = cats;
          _products = prods;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.t('explore_bao'),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                  ),
                  const SizedBox(height: 12),
                  // Search Bar (Screen 20 Figma)
                  TextField(
                    controller: _searchController,
                    onSubmitted: (_) => _loadData(),
                    decoration: InputDecoration(
                      hintText: S.t('explore_search_hint'),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.secondaryOrange),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, color: AppTheme.textMuted, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _loadData();
                              },
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),

            // Horizontal Category Chips
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildChip('Semua', S.category('Semua')),
                  ..._categories.map((c) => _buildChip(c.slug, S.category(c.name))),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Product List / Grid
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange))
                  : _products.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off_rounded, size: 54, color: Color(0xFFC7B7A3)),
                              const SizedBox(height: 12),
                              Text(
                                S.t('bao_not_found'),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkBrown),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                S.t('try_other_keyword'),
                                style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: AppTheme.primaryOrange,
                          onRefresh: _loadData,
                          child: GridView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            itemCount: _products.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.72,
                            ),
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

  Widget _buildChip(String slug, String name) {
    final isSelected = _selectedCategory == slug;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategory = slug);
        _loadData();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.darkBrown : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppTheme.darkBrown : const Color(0xFFEAD8C0)),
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

  Widget _buildProductCard(ProductModel product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1E3D3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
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
                    product.storeName ?? 'BakpaoKu',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    S.productName(product.name),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppTheme.darkBrown),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _currencyFormat.format(product.price),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryOrange),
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

