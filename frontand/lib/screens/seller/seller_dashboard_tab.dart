import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../widgets/bakpao_image.dart';
import '../../widgets/language_toggle.dart';
import '../../l10n/app_strings.dart';
import 'add_edit_product_screen.dart';
import 'seller_order_detail_screen.dart';

class SellerDashboardTab extends StatefulWidget {
  final VoidCallback onNavigateToProducts;
  final VoidCallback onNavigateToOrders;

  const SellerDashboardTab({
    super.key,
    required this.onNavigateToProducts,
    required this.onNavigateToOrders,
  });

  @override
  State<SellerDashboardTab> createState() => _SellerDashboardTabState();
}

class _SellerDashboardTabState extends State<SellerDashboardTab> {
  bool _isLoading = true;
  Map<String, dynamic>? _dashboardData;
  final _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _fetchDashboard();
  }

  Future<void> _fetchDashboard() async {
    setState(() => _isLoading = true);
    try {
      final data = await ApiService().getSellerDashboard();
      if (mounted) {
        setState(() {
          _dashboardData = data;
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
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange));
    }

    final store = _dashboardData?['store'] ?? {};
    final totalRevenue = double.tryParse(_dashboardData?['total_revenue']?.toString() ?? '4860000') ?? 4860000.0;
    final totalOrders = int.tryParse(_dashboardData?['total_orders']?.toString() ?? '18') ?? 18;
    final totalProducts = int.tryParse(_dashboardData?['total_products']?.toString() ?? '12') ?? 12;
    final recentOrders = (_dashboardData?['recent_orders'] as List?) ?? [];

    return RefreshIndicator(
      color: AppTheme.primaryOrange,
      onRefresh: _fetchDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar: BakpaoKu & Bell (Figma 20)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'BakpaoKu',
                      style: TextStyle(fontSize: 16, color: AppTheme.textMuted, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      S.t('hello_store', {'name': store['name'] ?? 'Bu Rina'}),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const LanguageToggle(compact: true),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFF1E3D3)),
                      ),
                      child: const Icon(Icons.notifications_none_rounded, color: AppTheme.darkBrown),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Highlight Brown Card (Figma 20: Pendapatan bulan ini)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5D2E14), Color(0xFF3E1D0B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withValues(alpha: 0.22),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.t('monthly_revenue'),
                    style: const TextStyle(color: Color(0xFFF1E3D3), fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currencyFormat.format(totalRevenue),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.receipt_long_rounded, color: AppTheme.secondaryOrange, size: 20),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('$totalOrders', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                  Text(S.t('incoming_orders'), style: const TextStyle(color: Color(0xFFF1E3D3), fontSize: 11)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.bakery_dining_rounded, color: AppTheme.secondaryOrange, size: 20),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('$totalProducts', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                  Text(S.t('active_products'), style: const TextStyle(color: Color(0xFFF1E3D3), fontSize: 11)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Kelola Toko: + Tambah produk baru (Figma 20)
            Text(
              S.t('manage_store'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryOrange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: Text(S.t('add_new_product'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddEditProductScreen()),
                  ).then((_) => _fetchDashboard());
                },
              ),
            ),
            const SizedBox(height: 14),

            // Card Peringatan Stok (Figma 20)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3CD),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFFEEBA)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Color(0xFF856404), size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      S.t('low_stock_warning'),
                      style: const TextStyle(fontSize: 13, color: Color(0xFF856404), fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section "Perlu diproses" (Figma 20)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.t('needs_processing'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                ),
                TextButton(
                  onPressed: widget.onNavigateToOrders,
                  child: Text(S.t('see_all'), style: const TextStyle(color: AppTheme.primaryOrange, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (recentOrders.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFF1E3D3)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.inbox_outlined, size: 40, color: Color(0xFFC7B7A3)),
                    const SizedBox(height: 8),
                    Text(S.t('no_orders_to_process'), style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                  ],
                ),
              )
            else
              ...recentOrders.map((order) {
                return _buildRecentOrderCard(order);
              }),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrderCard(dynamic order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1E3D3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${order['order_number'] ?? "BK-0043"} • ${order['buyer_name'] ?? "Nadia Putri"}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkBrown),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  S.t('badge_new'),
                  style: const TextStyle(color: Color(0xFF856404), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: BakpaoImage(
                  productName: order['first_item_name'] ?? 'Bakpao Ayam Spesial',
                  borderRadius: BorderRadius.circular(10),
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.productName(order['first_item_name'] ?? 'Bakpao Ayam Spesial'),
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                    ),
                    Builder(
                      builder: (context) {
                        final orderTotalItems = int.tryParse(order['total_items']?.toString() ?? '2') ?? 2;
                        final orderGrandTotal = double.tryParse(order['grand_total']?.toString() ?? '30000') ?? 30000.0;
                        return Text(
                          '${S.t('item_count', {'count': orderTotalItems})} • ${_currencyFormat.format(orderGrandTotal)}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryOrange,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SellerOrderDetailScreen(orderId: order['id']),
                  ),
                ).then((_) => _fetchDashboard());
              },
              child: Text(S.t('accept_process_order'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
