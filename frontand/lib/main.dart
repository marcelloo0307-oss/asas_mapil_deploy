import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/auth/splash_screen.dart';
import 'services/api_service.dart';
import 'services/language_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService().initBaseUrl();
  await LanguageService().init();
  runApp(const BakpaoKuApp());
}

class BakpaoKuApp extends StatelessWidget {
  const BakpaoKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final langService = LanguageService();
    return ListenableBuilder(
      listenable: langService,
      builder: (context, _) {
        return MaterialApp(
          title: 'BakpaoKu',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const SplashScreen(),
        );
      },
    );
  }
}
