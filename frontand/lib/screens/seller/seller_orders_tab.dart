import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../models/order_model.dart';
import '../../widgets/bakpao_image.dart';
import '../../l10n/app_strings.dart';
import 'seller_order_detail_screen.dart';

class SellerOrdersTab extends StatefulWidget {
  const SellerOrdersTab({super.key});

  @override
  State<SellerOrdersTab> createState() => _SellerOrdersTabState();
}

class _SellerOrdersTabState extends State<SellerOrdersTab> {
  String _selectedStatus = 'Semua';
  final List<String> _statuses = ['Semua', 'Menunggu', 'Diproses', 'Dikirim', 'Selesai', 'Dibatalkan'];

  bool _isLoading = true;
  List<OrderModel> _orders = [];
  final _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService().getStoreOrders(status: _selectedStatus);
      if (mounted) {
        setState(() {
          _orders = list;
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                S.t('incoming_orders_title'),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
              ),
            ),

            // Horizontal Filter (Figma 21)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _statuses.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final status = _statuses[index];
                  final isSelected = _selectedStatus == status;

                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedStatus = status);
                      _fetchOrders();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.darkBrown : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppTheme.darkBrown : const Color(0xFFEAD8C0),
                        ),
                      ),
                      child: Text(
                        S.orderStatus(status),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : AppTheme.darkBrown,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Order List (Figma 21)
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange))
                  : _orders.isEmpty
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
                                child: const Icon(Icons.receipt_long_rounded, size: 50, color: AppTheme.secondaryOrange),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                S.t('no_orders_status', {'status': S.orderStatus(_selectedStatus).toLowerCase()}),
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: AppTheme.primaryOrange,
                          onRefresh: _fetchOrders,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                            itemCount: _orders.length,
                            itemBuilder: (context, index) {
                              final order = _orders[index];
                              return _buildOrderCard(order);
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    Color badgeBg;
    Color badgeText;

    switch (order.status) {
      case 'menunggu':
        badgeBg = const Color(0xFFFFF3CD);
        badgeText = const Color(0xFF856404);
        break;
      case 'diproses':
        badgeBg = const Color(0xFFCCE5FF);
        badgeText = const Color(0xFF004085);
        break;
      case 'dikirim':
        badgeBg = const Color(0xFFD4EDDA);
        badgeText = const Color(0xFF155724);
        break;
      case 'selesai':
        badgeBg = const Color(0xFFD1ECF1);
        badgeText = const Color(0xFF0C5460);
        break;
      default:
        badgeBg = const Color(0xFFF8D7DA);
        badgeText = const Color(0xFF721C24);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.orderNumber} • ${order.buyerName ?? "Nadia Putri"}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkBrown),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    S.orderStatus(order.status).toUpperCase(),
                    style: TextStyle(color: badgeText, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(color: Color(0xFFF1E3D3), height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 50,
                  height: 50,
                  child: BakpaoImage(
                    productName: order.firstItemName ?? 'Bakpao',
                    borderRadius: BorderRadius.circular(12),
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.productName(order.firstItemName ?? 'Bakpao Ayam Spesial'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkBrown),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${S.t('item_count', {'count': order.totalItems})} • ${_currencyFormat.format(order.grandTotal)}',
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryOrange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(21)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SellerOrderDetailScreen(orderId: order.id),
                    ),
                  ).then((_) => _fetchOrders());
                },
                child: Text(
                  order.status == 'menunggu' ? S.t('accept_process_order') : S.t('view_order_detail'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
