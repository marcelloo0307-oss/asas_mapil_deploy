import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../models/user_model.dart';
import '../../l10n/app_strings.dart';

class EditStoreScreen extends StatefulWidget {
  final StoreModel store;
  const EditStoreScreen({super.key, required this.store});

  @override
  State<EditStoreScreen> createState() => _EditStoreScreenState();
}

class _EditStoreScreenState extends State<EditStoreScreen> {
  final _nameController = TextEditingController();
  final _sloganController = TextEditingController();
  final _descController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isOpen = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.store.name;
    _sloganController.text = widget.store.slogan ?? '07.30 - 18.00 WIB';
    _descController.text = widget.store.description ?? '';
    _addressController.text = widget.store.address ?? '';
    _phoneController.text = widget.store.phone ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sloganController.dispose();
    _descController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('store_name_empty')), backgroundColor: AppTheme.dangerRed),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final res = await ApiService().updateMyStore(
        name: name,
        slogan: _sloganController.text.trim(),
        description: _descController.text.trim(),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      setState(() => _isLoading = false);

      if (res['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.t('store_saved')), backgroundColor: AppTheme.successGreen),
        );
        Navigator.pop(context);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? S.t('store_save_failed')), backgroundColor: AppTheme.dangerRed),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('error_prefix', {'err': e})), backgroundColor: AppTheme.dangerRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      appBar: AppBar(
        title: Text(S.t('store_settings')),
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
            // Header Brown Card (Figma 30: Bakpao Bunda)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5D2E14), Color(0xFF3E1D0B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withValues(alpha: 0.2),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nameController.text.isNotEmpty ? _nameController.text : 'Bakpao Bunda',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${S.t('verified_store')} • Bandung',
                          style: const TextStyle(color: Color(0xFFF1E3D3), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Form Inputs (Figma 30)
            Text(S.t('store_name'), style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'Bakpao Bunda'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            Text(S.t('store_phone'), style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
            const SizedBox(height: 6),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(hintText: '0812 4567 8901'),
            ),
            const SizedBox(height: 16),

            Text(S.t('store_address'), style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
            const SizedBox(height: 6),
            TextField(
              controller: _addressController,
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'Jl. Anggrek No. 5, Bandung'),
            ),
            const SizedBox(height: 16),

            Text(S.t('store_hours'), style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
            const SizedBox(height: 6),
            TextField(
              controller: _sloganController,
              decoration: const InputDecoration(hintText: '07.30 - 18.00 WIB'),
            ),
            const SizedBox(height: 16),

            // Status Toko Switch (Figma 30)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEAD8C0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.t('store_status'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(
                        _isOpen ? S.t('accepting_orders') : S.t('temporarily_closed'),
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                  Switch(
                    value: _isOpen,
                    activeThumbColor: AppTheme.primaryOrange,
                    onChanged: (val) => setState(() => _isOpen = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Tombol Simpan Pengaturan (Figma 30)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryOrange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                ),
                onPressed: _isLoading ? null : _handleSave,
                child: _isLoading
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(S.t('save_settings'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
