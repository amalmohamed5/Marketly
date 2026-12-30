import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_translations.dart';

class LanguageService extends ChangeNotifier {
  static final LanguageService instance = LanguageService._internal();

  LanguageService._internal();

  String _currentLanguage = 'en';

  String get currentLanguage => _currentLanguage;
  bool get isArabic => _currentLanguage == 'ar';
  Locale get locale => Locale(_currentLanguage);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('app_language');
    if (savedLang == 'ar' || savedLang == 'en') {
      _currentLanguage = savedLang!;
    } else {
      _currentLanguage = 'en'; // Default language is English
    }
    notifyListeners();
  }

  Future<void> setLanguage(String langCode) async {
    if (langCode != 'en' && langCode != 'ar') return;
    _currentLanguage = langCode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', langCode);
  }

  String t(String key) {
    return AppTranslations.get(key, _currentLanguage);
  }
}
