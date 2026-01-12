import 'package:shared_preferences/shared_preferences.dart';

/// Helper class for SharedPreferences operations
class SharedPrefsHelper {
  static const String _keyFirstLaunch = 'first_launch';
  static const String _keyLanguage = 'language';
  static const String _keyThemePreset = 'theme_preset';
  static const String _keyLastReadSurah = 'last_read_surah';
  static const String _keyLastReadAyah = 'last_read_ayah';

  /// Check if this is the first launch
  static Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyFirstLaunch) ?? true;
  }

  /// Set first launch completed
  static Future<void> setFirstLaunchCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFirstLaunch, false);
  }

  /// Get saved language
  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage) ?? 'en';
  }

  /// Save language
  static Future<void> setLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, language);
  }

  /// Get saved theme preset
  static Future<String> getThemePreset() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyThemePreset) ?? 'emerald';
  }

  /// Save theme preset
  static Future<void> setThemePreset(String themePreset) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemePreset, themePreset);
  }

  /// Get last read position
  static Future<Map<String, int>> getLastReadPosition() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'surah': prefs.getInt(_keyLastReadSurah) ?? 1,
      'ayah': prefs.getInt(_keyLastReadAyah) ?? 1,
    };
  }

  /// Save last read position
  static Future<void> setLastReadPosition(int surah, int ayah) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLastReadSurah, surah);
    await prefs.setInt(_keyLastReadAyah, ayah);
  }
}
