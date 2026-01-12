import 'package:flutter/foundation.dart';
import '../core/utils/shared_prefs.dart';
import '../core/theme/app_theme.dart';

/// Provider for managing app theme state
class ThemeProvider with ChangeNotifier {
  String _currentThemePreset = AppTheme.emerald;

  String get currentThemePreset => _currentThemePreset;

  bool get isDarkMode => AppTheme.isDark(_currentThemePreset);

  /// Get current theme preset data
  ThemePresetData get currentPreset => AppTheme.getPreset(_currentThemePreset);

  /// Initialize theme from saved preferences
  Future<void> initializeTheme() async {
    _currentThemePreset = await SharedPrefsHelper.getThemePreset();
    notifyListeners();
  }

  /// Change theme preset
  Future<void> setThemePreset(String themePreset) async {
    if (_currentThemePreset != themePreset) {
      _currentThemePreset = themePreset;
      await SharedPrefsHelper.setThemePreset(themePreset);
      notifyListeners();
    }
  }
}
