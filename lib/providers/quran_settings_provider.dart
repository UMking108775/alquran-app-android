import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quran_script_config.dart';
import '../services/translation_service.dart';
import '../services/script_download_service.dart';
import '../services/tafsir_service.dart';

/// Provider for managing Quran Reader settings and persistence
class QuranSettingsProvider extends ChangeNotifier {
  final TranslationService _translationService = TranslationService();
  final ScriptDownloadService _downloadService = ScriptDownloadService();
  final TafsirService _tafsirService = TafsirService();

  // State - Default to ayahByAyah view
  QuranViewMode _viewMode = QuranViewMode.ayahByAyah;
  QuranScriptType _scriptType = QuranScriptType.mushafMadani;
  String _wbwTranslationId = 'wbw_urdu';
  String _ayahTranslationId = 'ur.junagarhi';
  String? _selectedTafsirId; // null means no tafsir selected
  bool _isLoaded = false;

  // Getters
  QuranViewMode get viewMode => _viewMode;
  QuranScriptType get scriptType => _scriptType;
  String get wbwTranslationId => _wbwTranslationId;
  String get ayahTranslationId => _ayahTranslationId;
  String? get selectedTafsirId => _selectedTafsirId;
  bool get isLoaded => _isLoaded;
  ScriptDownloadService get downloadService => _downloadService;
  TafsirService get tafsirService => _tafsirService;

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
        orElse: () => QuranViewMode.ayahByAyah,
      );
    }

    // If user selected pageView but no scripts are downloaded, fall back to ayahByAyah
    if (_viewMode == QuranViewMode.pageView) {
      final hasAnyScript = await _hasAnyDownloadedScript();
      if (!hasAnyScript) {
        _viewMode = QuranViewMode.ayahByAyah;
      }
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

    // Load Tafsir
    _selectedTafsirId = await _tafsirService.getSelectedTafsir();

    _isLoaded = true;
    notifyListeners();
  }

  /// Check if any script is downloaded
  Future<bool> _hasAnyDownloadedScript() async {
    for (final script in QuranScriptType.values) {
      if (await _downloadService.isScriptDownloaded(script)) {
        return true;
      }
    }
    return false;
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

  Future<void> setSelectedTafsir(String? id) async {
    if (_selectedTafsirId == id) return;
    _selectedTafsirId = id;
    notifyListeners();
    await _tafsirService.setSelectedTafsir(id);
  }
}
