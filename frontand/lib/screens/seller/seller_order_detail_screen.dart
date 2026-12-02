import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../models/order_model.dart';
import '../../widgets/bakpao_image.dart';
import '../../l10n/app_strings.dart';

class SellerOrderDetailScreen extends StatefulWidget {
  final int orderId;
  const SellerOrderDetailScreen({super.key, required this.orderId});

  @override
  State<SellerOrderDetailScreen> createState() => _SellerOrderDetailScreenState();
}

class _SellerOrderDetailScreenState extends State<SellerOrderDetailScreen> {
  bool _isLoading = true;
  bool _isUpdating = false;
  OrderModel? _order;
  final _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() => _isLoading = true);
    try {
      final order = await ApiService().getOrderDetail(widget.orderId);
      if (mounted) {
        setState(() {
          _order = order;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(String nextStatus) async {
    setState(() => _isUpdating = true);
    try {
      final res = await ApiService().updateOrderStatus(widget.orderId, nextStatus);
      setState(() => _isUpdating = false);

      if (res['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.t('status_changed', {'status': S.orderStatus(nextStatus).toUpperCase()})),
            backgroundColor: AppTheme.successGreen,
          ),
        );
        _fetchDetail();
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? S.t('status_change_failed')),
            backgroundColor: AppTheme.dangerRed,
          ),
        );
      }
    } catch (e) {
      setState(() => _isUpdating = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('error_prefix', {'err': e})), backgroundColor: AppTheme.dangerRed),
      );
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

    if (_order == null) {
      return Scaffold(
        backgroundColor: AppTheme.creamBg,
        appBar: AppBar(title: Text(S.t('order_not_found'))),
        body: Center(child: Text(S.t('order_not_found'))),
      );
    }

    final order = _order!;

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

    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      appBar: AppBar(
        title: Text(S.t('view_order_detail')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1E3D3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkBrown),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        S.t('ordered_on', {'date': order.createdAt.substring(0, 10)}),
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
            ),
            const SizedBox(height: 16),

            // Informasi Pembeli
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1E3D3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person_outline_rounded, size: 20, color: AppTheme.primaryOrange),
                      const SizedBox(width: 8),
                      Text(
                        S.t('buyer_info'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.darkBrown),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFFF1E3D3), height: 20),
                  Text(
                    order.buyerName ?? S.t('role_buyer'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    order.buyerPhone ?? '-',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Text('${S.t('shipping_address')}:', style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                  const SizedBox(height: 2),
                  Text(
                    order.shippingAddress,
                    style: const TextStyle(fontSize: 13, color: AppTheme.darkBrown, height: 1.4),
                  ),
                  if (order.notes != null && order.notes!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.creamCard,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.sticky_note_2_outlined, size: 16, color: AppTheme.secondaryOrange),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              S.t('notes_prefix', {'notes': order.notes}),
                              style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppTheme.darkBrown),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Rincian Item Pesanan
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1E3D3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.t('order_items'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.darkBrown),
                  ),
                  const SizedBox(height: 12),
                  if (order.items != null)
                    ...order.items!.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 48,
                              height: 48,
                              child: BakpaoImage(
                                imageUrl: item.imageUrl,
                                productName: item.productName,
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
                                    S.productName(item.productName),
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                  ),
                                  Text(
                                    '${item.quantity} x ${_currencyFormat.format(item.price)}',
                                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _currencyFormat.format(item.subtotal),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkBrown),
                            ),
                          ],
                        ),
                      );
                    }),
                  const Divider(color: Color(0xFFF1E3D3), height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(S.t('subtotal_label'), style: const TextStyle(color: AppTheme.textMuted)),
                      Text(_currencyFormat.format(order.totalAmount)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(S.t('shipping_fee'), style: const TextStyle(color: AppTheme.textMuted)),
                      Text(_currencyFormat.format(order.shippingFee)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(S.t('total_payment'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(
                        _currencyFormat.format(order.grandTotal),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryOrange),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Tombol Aksi Status Pesanan
            if (_isUpdating)
              const Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange))
            else ...[
              if (order.status == 'menunggu') ...[
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryOrange),
                    onPressed: () => _updateStatus('diproses'),
                    child: Text(S.t('btn_accept_steam')),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.dangerRed)),
                    onPressed: () => _updateStatus('dibatalkan'),
                    child: Text(S.t('btn_reject_cancel'), style: const TextStyle(color: AppTheme.dangerRed)),
                  ),
                ),
              ] else if (order.status == 'diproses') ...[
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryOrange),
                    onPressed: () => _updateStatus('dikirim'),
                    child: Text(S.t('btn_ship_courier')),
                  ),
                ),
              ] else if (order.status == 'dikirim') ...[
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
                    onPressed: () => _updateStatus('selesai'),
                    child: Text(S.t('btn_mark_done')),
                  ),
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF1E3D3)),
                  ),
                  child: Center(
                    child: Text(
                      S.t('order_already_status', {'status': S.orderStatus(order.status).toUpperCase()}),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textMuted),
                    ),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

