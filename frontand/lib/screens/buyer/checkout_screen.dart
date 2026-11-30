import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/cart_service.dart';
import '../../services/api_service.dart';
import 'payment_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _recipientController = TextEditingController(text: 'Nadia Putri');
  final _phoneController = TextEditingController(text: '0812 3456 7890');
  final _addressController = TextEditingController(text: 'Jl. Mawar No. 12, Bandung, Jawa Barat');
  final _notesController = TextEditingController();

  String _paymentMethod = 'qris'; // 'qris', 'transfer', 'tunai'
  bool _isLoading = false;
  final _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _loadUserAddress();
  }

  Future<void> _loadUserAddress() async {
    try {
      final user = await ApiService().getMe();
      final addr = await ApiService().getShippingAddress();
      if (mounted) {
        setState(() {
          if (user?.name != null && user!.name.isNotEmpty) {
            _recipientController.text = user.name;
          }
          if (user?.phone != null && user!.phone!.isNotEmpty) {
            _phoneController.text = user.phone!;
          }
          if (addr.isNotEmpty) {
            _addressController.text = addr;
          }
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _processCheckout() async {
    final address = _addressController.text.trim();
    final recipient = _recipientController.text.trim();
    final phone = _phoneController.text.trim();

    if (address.isEmpty || recipient.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama penerima, nomor HP, dan alamat wajib diisi.'),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
      return;
    }

    final cartService = CartService();
    if (cartService.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keranjang belanja kosong!'), backgroundColor: AppTheme.dangerRed),
      );
      return;
    }

    setState(() => _isLoading = true);

    final fullAddress = '$recipient ($phone) - $address';
    final itemsPayload = cartService.items.map((i) {
      return {
        'product_id': i.product.id,
        'quantity': i.quantity,
      };
    }).toList();

    try {
      final res = await ApiService().createOrder(
        items: itemsPayload,
        shippingAddress: fullAddress,
        paymentMethod: _paymentMethod,
        notes: _notesController.text.trim(),
      );

      setState(() => _isLoading = false);

      if (res['success'] == true) {
        final orderData = res['data'];
        cartService.clearCart();

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentSuccessScreen(
              orderId: orderData['order_id'],
              orderNumber: orderData['order_number'],
              grandTotal: double.tryParse(orderData['grand_total'].toString()) ?? cartService.grandTotal,
              qrPayload: orderData['qr_payload'],
            ),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Gagal membuat pesanan.'),
            backgroundColor: AppTheme.dangerRed,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi error: $e'), backgroundColor: AppTheme.dangerRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartService = CartService();
    final items = cartService.items;

    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Alamat Pengiriman (Screen 28 Figma)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF1E3D3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on_outlined, color: AppTheme.primaryOrange, size: 20),
                      SizedBox(width: 8),
                      Text('Alamat Pengiriman', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ],
                  ),
                  const Divider(color: Color(0xFFF1E3D3), height: 20),
                  TextField(
                    controller: _recipientController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Penerima',
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'No. Handphone',
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Alamat Lengkap',
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Ringkasan Item yang Dibeli (Screen 24 Figma)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF1E3D3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Daftar Bakpao', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  ...items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.quantity}x ${item.product.name}',
                              style: const TextStyle(fontSize: 13.5, color: AppTheme.darkBrown),
                            ),
                          ),
                          Text(
                            _currencyFormat.format(item.subtotal),
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      hintText: 'Catatan untuk penjual (misal: bungkus terpisah)',
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Metode Pembayaran (Screen 29 Figma)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF1E3D3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  _buildPaymentRadio('qris', 'QRIS (Semua E-Wallet / Mobile Banking)', Icons.qr_code_scanner_rounded),
                  _buildPaymentRadio('transfer', 'Transfer Bank Otomatis', Icons.account_balance_rounded),
                  _buildPaymentRadio('tunai', 'Bayar Tunai saat Terima (COD)', Icons.payments_outlined),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Ringkasan Biaya
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF1E3D3)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Produk:', style: TextStyle(color: AppTheme.textMuted)),
                      Text(_currencyFormat.format(cartService.subtotal)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ongkos Kirim:', style: TextStyle(color: AppTheme.textMuted)),
                      Text(_currencyFormat.format(cartService.shippingFee)),
                    ],
                  ),
                  const Divider(color: Color(0xFFF1E3D3), height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Tagihan:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(
                        _currencyFormat.format(cartService.grandTotal),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.primaryOrange),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tombol Bayar
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _processCheckout,
                child: _isLoading
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Bayar Sekarang'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentRadio(String value, String title, IconData icon) {
    final isSelected = _paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.creamCard : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryOrange : const Color(0xFFEAD8C0),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppTheme.primaryOrange : AppTheme.textMuted, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppTheme.darkBrown : AppTheme.textDark,
                ),
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? AppTheme.primaryOrange : const Color(0xFFC7B7A3),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

