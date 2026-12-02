import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/language_service.dart';
import '../../models/user_model.dart';
import '../../l10n/app_strings.dart';
import '../../widgets/language_toggle.dart';
import 'edit_store_screen.dart';
import '../auth/login_screen.dart';

class SellerProfileTab extends StatefulWidget {
  const SellerProfileTab({super.key});

  @override
  State<SellerProfileTab> createState() => _SellerProfileTabState();
}

class _SellerProfileTabState extends State<SellerProfileTab> {
  UserModel? _user;
  StoreModel? _store;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() => _isLoading = true);
    try {
      final user = await ApiService().getMe();
      final store = await ApiService().getMyStore();
      if (mounted) {
        setState(() {
          _user = user;
          _store = store;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showServerSettingsDialog() {
    final controller = TextEditingController(text: ApiService().baseUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('api_settings')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              S.t('api_settings_desc'),
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'https://bakpaoku-api.vercel.app'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(S.t('cancel'))),
          ElevatedButton(
            onPressed: () async {
              await ApiService().setBaseUrl(controller.text);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              _fetchProfile();
            },
            child: Text(S.t('save')),
          ),
        ],
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('logout_title')),
        content: Text(S.t('logout_seller_desc')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(S.t('cancel'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRed),
            onPressed: () async {
              await ApiService().clearAuth();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: Text(S.t('yes_logout')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange));
    }

    final storeName = _store?.name ?? _user?.store?.name ?? S.t('my_store_default');
    final slogan = _store?.slogan ?? S.t('default_slogan');
    final phone = _store?.phone ?? _user?.phone ?? '-';

    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    S.t('store_profile'),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                  ),
                  const LanguageToggle(compact: true),
                ],
              ),
              const SizedBox(height: 20),

              // Store Card Header (Screen 17 Figma)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF1E3D3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppTheme.creamCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFF1E3D3), width: 2),
                      ),
                      child: const Icon(Icons.storefront_rounded, color: AppTheme.primaryOrange, size: 34),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            storeName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.darkBrown),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            slogan,
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            phone,
                            style: const TextStyle(color: AppTheme.secondaryOrange, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Menu Options
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFF1E3D3)),
                ),
                child: Column(
                  children: [
                    _buildMenuItem(
                      icon: Icons.edit_note_rounded,
                      title: S.t('edit_store_profile'),
                      subtitle: S.t('edit_store_subtitle'),
                      onTap: () {
                        if (_store != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => EditStoreScreen(store: _store!)),
                          ).then((_) => _fetchProfile());
                        }
                      },
                    ),
                    const Divider(color: Color(0xFFF1E3D3), height: 1),
                    _buildMenuItem(
                      icon: Icons.schedule_rounded,
                      title: S.t('operating_hours'),
                      subtitle: S.t('operating_hours_sub'),
                      onTap: () {},
                    ),
                    const Divider(color: Color(0xFFF1E3D3), height: 1),
                    _buildMenuItem(
                      icon: Icons.translate_rounded,
                      title: S.t('language'),
                      subtitle: LanguageService().isEnglish ? 'English (Active) — Tap to switch to ID' : 'Bahasa Indonesia (Aktif) — Ketuk ke EN',
                      onTap: () => LanguageService().toggleLanguage(),
                    ),
                    const Divider(color: Color(0xFFF1E3D3), height: 1),
                    _buildMenuItem(
                      icon: Icons.dns_outlined,
                      title: S.t('api_settings'),
                      subtitle: S.t('api_settings_seller_sub'),
                      onTap: _showServerSettingsDialog,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Logout Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.dangerRed),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.logout_rounded, color: AppTheme.dangerRed),
                  label: Text(S.t('logout'), style: const TextStyle(color: AppTheme.dangerRed, fontWeight: FontWeight.bold)),
                  onPressed: _logout,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(color: Color(0xFFFFF4E6), shape: BoxShape.circle),
        child: Icon(icon, color: AppTheme.primaryOrange, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.darkBrown)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFFC7B7A3)),
    );
  }
}

