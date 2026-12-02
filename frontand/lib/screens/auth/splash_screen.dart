import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../l10n/app_strings.dart';
import '../../widgets/language_toggle.dart';
import '../seller/seller_main_screen.dart';
import '../buyer/buyer_main_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 2200));
    final token = await ApiService().getToken();
    final user = await ApiService().getSavedUser();

    if (!mounted) return;

    if (token != null && user != null) {
      if (user.role == 'penjual') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const SellerMainScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const BuyerMainScreen()),
        );
      }
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: LanguageToggle(compact: true),
              ),
              const SizedBox(height: 8),
              // Pill Label (Figma 01)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE8D3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEAD8C0)),
                ),
                child: Text(
                  S.t('splash_badge'),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.brown,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'BakpaoKu',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkBrown,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),

              // Foto Bakpao Asli dalam Klakat Bambu (Figma 01)
              Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFEAD8C0), width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.brown.withValues(alpha: 0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/bakpao_hero.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              const Spacer(),

              // Judul & Tagline Bawah
              Text(
                S.t('splash_title'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkBrown,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                S.t('splash_subtitle'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 32),

              // Tombol Mulai Sekarang
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryOrange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                    );
                  },
                  child: Text(S.t('get_started'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
