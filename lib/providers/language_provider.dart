import 'package:flutter/material.dart';
import '../core/utils/shared_prefs.dart';
import '../core/constants/app_strings.dart';

/// Provider for managing app language state
class LanguageProvider with ChangeNotifier {
  String _currentLanguage = AppStrings.english;

  String get currentLanguage => _currentLanguage;

  /// Initialize language from saved preferences
  Future<void> initializeLanguage() async {
    _currentLanguage = await SharedPrefsHelper.getLanguage();
    notifyListeners();
  }

  /// Change language
  Future<void> setLanguage(String language) async {
    if (_currentLanguage != language) {
      _currentLanguage = language;
      await SharedPrefsHelper.setLanguage(language);
      notifyListeners();
    }
  }

  /// Get translated string
  String getString(Map<String, String> stringMap) {
    return stringMap[_currentLanguage] ?? stringMap[AppStrings.english] ?? '';
  }

  /// Check if current language is RTL
  bool get isRtl {
    return _currentLanguage == AppStrings.urdu ||
        _currentLanguage == AppStrings.pashto;
  }

  /// Get current locale
  Locale get locale {
    switch (_currentLanguage) {
      case AppStrings.urdu:
        return const Locale('ur');
      case AppStrings.pashto:
        return const Locale('ps');
      default:
        return const Locale('en');
    }
  }

  /// Get text direction
  TextDirection get textDirection {
    return isRtl ? TextDirection.rtl : TextDirection.ltr;
  }
}
