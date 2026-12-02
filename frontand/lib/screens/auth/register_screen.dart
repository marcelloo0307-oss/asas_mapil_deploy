import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../l10n/app_strings.dart';
import '../../widgets/language_toggle.dart';
import '../seller/seller_main_screen.dart';
import '../buyer/buyer_main_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedRole = 'pembeli'; // 'pembeli' atau 'penjual'
  bool _agreeTerms = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.t('name_email_pw_required')),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.t('password_mismatch')),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
      return;
    }

    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.t('agree_terms_required')),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final res = await ApiService().register(
        name: name,
        email: email,
        phone: phone.isNotEmpty ? phone : null,
        password: password,
        role: _selectedRole,
      );

      setState(() => _isLoading = false);

      if (res['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.t('welcome_bakpaoku', {'name': name})),
            backgroundColor: AppTheme.successGreen,
          ),
        );

        if (_selectedRole == 'penjual') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const SellerMainScreen()),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const BuyerMainScreen()),
            (route) => false,
          );
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? S.t('register_failed')),
            backgroundColor: AppTheme.dangerRed,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.t('error_prefix', {'err': e})),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppTheme.darkBrown),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  const LanguageToggle(compact: true),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'BakpaoKu',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                S.t('create_account'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkBrown,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                S.t('register_subtitle'),
                style: const TextStyle(fontSize: 13.5, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 24),

              // Nama Lengkap (Figma 04)
              Text(S.t('full_name'), style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: S.t('full_name_hint'),
                  prefixIcon: const Icon(Icons.person_outline_rounded, color: AppTheme.secondaryOrange),
                ),
              ),
              const SizedBox(height: 14),

              // Email
              Text(S.t('email'), style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
              const SizedBox(height: 6),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: S.t('email_hint'),
                  prefixIcon: const Icon(Icons.mail_outline_rounded, color: AppTheme.secondaryOrange),
                ),
              ),
              const SizedBox(height: 14),

              // Nomor Telepon
              Text(S.t('phone_number'), style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
              const SizedBox(height: 6),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: S.t('phone_hint'),
                  prefixIcon: const Icon(Icons.phone_outlined, color: AppTheme.secondaryOrange),
                ),
              ),
              const SizedBox(height: 14),

              // Kata Sandi
              Text(S.t('password'), style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: S.t('min_8_chars'),
                  prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.secondaryOrange),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppTheme.textMuted,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Konfirmasi Kata Sandi
              Text(S.t('confirm_password'), style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
              const SizedBox(height: 6),
              TextField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                decoration: InputDecoration(
                  hintText: S.t('repeat_password'),
                  prefixIcon: const Icon(Icons.lock_reset_rounded, color: AppTheme.secondaryOrange),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppTheme.textMuted,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Daftar Sebagai (Role Selection Segmented - Figma 04)
              Text(S.t('register_as'), style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildRoleSelector('pembeli', S.t('role_buyer'), Icons.shopping_basket_outlined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildRoleSelector('penjual', S.t('role_seller'), Icons.storefront_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Checkbox Syarat & Ketentuan (Figma 04)
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _agreeTerms,
                      activeColor: AppTheme.primaryOrange,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      onChanged: (val) => setState(() => _agreeTerms = val ?? true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      S.t('agree_terms'),
                      style: const TextStyle(fontSize: 12.5, color: AppTheme.textDark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Tombol Daftar (Figma 04)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryOrange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  ),
                  onPressed: _isLoading ? null : _handleRegister,
                  child: _isLoading
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(S.t('register'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(S.t('already_have_account'), style: const TextStyle(color: AppTheme.textMuted, fontSize: 13.5)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(
                      S.t('sign_in'),
                      style: const TextStyle(
                        color: AppTheme.primaryOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSelector(String role, String label, IconData icon) {
    final isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryOrange : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppTheme.primaryOrange : const Color(0xFFEAD8C0),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppTheme.primaryOrange.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: isSelected ? Colors.white : AppTheme.darkBrown),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppTheme.darkBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
