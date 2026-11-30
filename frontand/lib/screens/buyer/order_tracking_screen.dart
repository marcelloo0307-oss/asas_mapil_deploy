import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../models/order_model.dart';
import 'buyer_main_screen.dart';

class OrderTrackingScreen extends StatefulWidget {
  final int orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  bool _isLoading = true;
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
      final o = await ApiService().getOrderDetail(widget.orderId);
      if (mounted) {
        setState(() {
          _order = o;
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

    if (_order == null) {
      return Scaffold(
        backgroundColor: AppTheme.creamBg,
        appBar: AppBar(title: const Text('Detail Pengiriman')),
        body: const Center(child: Text('Pesanan tidak ditemukan.')),
      );
    }

    final order = _order!;

    int currentStep = 1;
    String statusTitle = 'Pesanan Sedang Disiapkan';
    if (order.status == 'diproses') {
      currentStep = 2;
      statusTitle = 'Bakpao Sedang Dikukus Hangat!';
    } else if (order.status == 'dikirim') {
      currentStep = 3;
      statusTitle = 'Bakpaomu Sedang di Jalan!';
    } else if (order.status == 'selesai') {
      currentStep = 4;
      statusTitle = 'Pesanan Telah Tiba!';
    }

    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      appBar: AppBar(
        title: const Text('Detail pengiriman'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const BuyerMainScreen()),
              );
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brown Banner (Figma 27: Bakpaomu sedang di jalan!)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5D2E14), Color(0xFF3E1D0B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.delivery_dining_rounded, color: AppTheme.secondaryOrange, size: 22),
                      SizedBox(width: 8),
                      Text('ESTIMASI TIBA: 15.30 - 16.00 WIB', style: TextStyle(color: Color(0xFFF1E3D3), fontSize: 11.5, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    statusTitle,
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Nomor Pesanan: ${order.orderNumber}',
                    style: const TextStyle(color: Color(0xFFF1E3D3), fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Kurir Info Card (Figma 27: Budi Santoso)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF1E3D3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppTheme.creamCard,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.two_wheeler_rounded, color: AppTheme.primaryOrange, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Budi Santoso',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.darkBrown),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Kurir Instan • Motor Beat D 1487 SA',
                          style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
                    child: IconButton(
                      icon: const Icon(Icons.phone_rounded, color: AppTheme.successGreen, size: 20),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Menghubungi kurir...')),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Perjalanan Pesanan (Timeline Steps Figma 27)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF1E3D3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Perjalanan pesanan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkBrown)),
                  const SizedBox(height: 18),
                  _buildTrackingStep(
                    time: '15.05',
                    title: 'Dalam pengiriman',
                    desc: 'Kurir sedang menuju ke alamatmu',
                    isDone: currentStep >= 3,
                    isCurrent: currentStep == 3,
                    isLast: false,
                  ),
                  _buildTrackingStep(
                    time: '14.50',
                    title: 'Pesanan siap dikirim',
                    desc: 'Bakpao selesai dikukus hangat dan dipacking',
                    isDone: currentStep >= 2,
                    isCurrent: currentStep == 2,
                    isLast: false,
                  ),
                  _buildTrackingStep(
                    time: '14.35',
                    title: 'Pembayaran terkonfirmasi',
                    desc: 'Toko ${order.storeName ?? "Bakpao Bunda"} menerima pesanan',
                    isDone: currentStep >= 1,
                    isCurrent: false,
                    isLast: false,
                  ),
                  _buildTrackingStep(
                    time: '14.30',
                    title: 'Pesanan dibuat',
                    desc: 'Menunggu konfirmasi dapur',
                    isDone: true,
                    isCurrent: currentStep == 1,
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Alamat Tujuan (Figma 27: Rumah - Nadia Putri)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF1E3D3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on_rounded, color: AppTheme.primaryOrange, size: 20),
                      SizedBox(width: 8),
                      Text('Alamat Tujuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    order.shippingAddress,
                    style: const TextStyle(fontSize: 13, color: AppTheme.darkBrown, height: 1.4),
                  ),
                  const Divider(color: Color(0xFFF1E3D3), height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Pembayaran:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                      Text(
                        _currencyFormat.format(order.grandTotal),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primaryOrange),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tombol Kembali
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryOrange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                ),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const BuyerMainScreen()),
                    (route) => false,
                  );
                },
                child: const Text('Kembali ke Beranda', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingStep({
    required String time,
    required String title,
    required String desc,
    required bool isDone,
    required bool isCurrent,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 44,
          child: Text(
            time,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDone ? AppTheme.darkBrown : AppTheme.textMuted,
            ),
          ),
        ),
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isDone ? AppTheme.primaryOrange : const Color(0xFFEAD8C0),
                shape: BoxShape.circle,
                border: isCurrent ? Border.all(color: AppTheme.secondaryOrange, width: 3) : null,
              ),
              child: Center(
                child: isDone
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                    : null,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 48,
                color: isDone ? AppTheme.primaryOrange : const Color(0xFFEAD8C0),
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                  color: isDone ? AppTheme.darkBrown : AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ],
    );
  }
}
