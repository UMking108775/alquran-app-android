import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quran_script_config.dart';
import '../services/translation_service.dart';

/// Provider for managing Quran Reader settings and persistence
class QuranSettingsProvider extends ChangeNotifier {
  final TranslationService _translationService = TranslationService();

  // State
  QuranViewMode _viewMode = QuranViewMode.pageView;
  QuranScriptType _scriptType = QuranScriptType.mushafMadani;
  String _wbwTranslationId = 'wbw_urdu';
  String _ayahTranslationId = 'ur.junagarhi';
  bool _isLoaded = false;

  // Getters
  QuranViewMode get viewMode => _viewMode;
  QuranScriptType get scriptType => _scriptType;
  String get wbwTranslationId => _wbwTranslationId;
  String get ayahTranslationId => _ayahTranslationId;
  bool get isLoaded => _isLoaded;

  // Constructor
  QuranSettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    // Load View Mode
    final viewModeStr = prefs.getString('view_mode');
    if (viewModeStr != null) {
      _viewMode = QuranViewMode.values.firstWhere(
        (e) => e.name == viewModeStr,
        orElse: () => QuranViewMode.pageView,
      );
    }

    // Load Script Type
    final scriptStr = prefs.getString('script_type');
    if (scriptStr != null) {
      _scriptType = QuranScriptType.values.firstWhere(
        (e) => e.name == scriptStr,
        orElse: () => QuranScriptType.mushafMadani,
      );
    }

    // Load Translations
    _wbwTranslationId = await _translationService.getSelectedWbwTranslation();
    _ayahTranslationId = await _translationService.getSelectedAyahTranslation();

    _isLoaded = true;
    notifyListeners();
  }

  // Setters with Persistence

  Future<void> setViewMode(QuranViewMode mode) async {
    if (_viewMode == mode) return;
    _viewMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('view_mode', mode.name);
  }

  Future<void> setScriptType(QuranScriptType type) async {
    if (_scriptType == type) return;
    _scriptType = type;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('script_type', type.name);
  }

  Future<void> setWbwTranslation(String id) async {
    if (_wbwTranslationId == id) return;
    _wbwTranslationId = id;
    notifyListeners();
    await _translationService.setSelectedWbwTranslation(id);
  }

  Future<void> setAyahTranslation(String id) async {
    if (_ayahTranslationId == id) return;
    _ayahTranslationId = id;
    notifyListeners();
    await _translationService.setSelectedAyahTranslation(id);
  }
}
