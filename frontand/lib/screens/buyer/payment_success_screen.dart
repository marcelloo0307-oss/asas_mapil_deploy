import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import 'order_tracking_screen.dart';
import 'buyer_main_screen.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final int orderId;
  final String orderNumber;
  final double grandTotal;
  final String? qrPayload;

  const PaymentSuccessScreen({
    super.key,
    required this.orderId,
    required this.orderNumber,
    required this.grandTotal,
    this.qrPayload,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Icon Sukses (Screen 30 Figma)
              Container(
                width: 86,
                height: 86,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F5E9),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.check_circle_rounded, color: AppTheme.successGreen, size: 54),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                S.t('order_received_title'),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
              ),
              const SizedBox(height: 8),
              Text(
                S.t('order_received_desc'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppTheme.textMuted, height: 1.4),
              ),
              const SizedBox(height: 28),

              // Kartu Rincian Transaksi
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF1E3D3)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(S.t('order_number_label'), style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                        Text(orderNumber, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(S.t('payment_method_label'), style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                        Text(S.t('qris_instant'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                      ],
                    ),
                    const Divider(color: Color(0xFFF1E3D3), height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(S.t('total_payment'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(
                          currencyFormat.format(grandTotal),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryOrange),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),

              // Tombol Aksi
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderTrackingScreen(orderId: orderId),
                      ),
                    );
                  },
                  child: Text(S.t('track_order')),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFEAD8C0)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const BuyerMainScreen()),
                      (route) => false,
                    );
                  },
                  child: Text(S.t('back_to_home'), style: const TextStyle(color: AppTheme.darkBrown, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

