import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { en, id }

class LanguageService extends ChangeNotifier {
  static final LanguageService _instance = LanguageService._internal();
  factory LanguageService() => _instance;
  LanguageService._internal();

  static const String _prefKey = 'app_language';
  AppLanguage _language = AppLanguage.en;

  AppLanguage get language => _language;
  bool get isEnglish => _language == AppLanguage.en;
  bool get isIndonesian => _language == AppLanguage.id;
  String get code => _language == AppLanguage.en ? 'en' : 'id';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == 'id') {
      _language = AppLanguage.id;
    } else {
      _language = AppLanguage.en;
    }
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    if (_language == lang) return;
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, code);
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    await setLanguage(isEnglish ? AppLanguage.id : AppLanguage.en);
  }
}
