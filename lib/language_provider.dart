import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const String _prefsKey = 'selectedLanguage';
  Locale _locale = const Locale('en');

  LanguageProvider() {
    _loadSavedLanguage();
  }

  Locale get locale => _locale;

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_prefsKey);

    if (languageCode != null) {
      _locale = Locale(languageCode);
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;

    _locale = locale;

    // Save the selected language
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, locale.languageCode);

    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    // Cycle between English, French and Arabic
    Locale newLocale;

    switch (_locale.languageCode) {
      case 'en':
        newLocale = const Locale('fr');
        break;
      case 'fr':
        newLocale = const Locale('ar');
        break;
      case 'ar':
      default:
        newLocale = const Locale('en');
        break;
    }

    await setLocale(newLocale);
  }
}
