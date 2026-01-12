import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xml/xml.dart';
import '../models/quran_translation.dart';

/// Service for managing Quran translations
class TranslationService {
  static final TranslationService _instance = TranslationService._internal();
  factory TranslationService() => _instance;
  TranslationService._internal();

  static const String _baseUrl = 'https://api.alquran.cloud/v1';
  static const String _selectedTranslationKey = 'selected_ayah_translation';
  static const String _selectedWbwKey = 'selected_wbw_translation';
  static const String _downloadedTranslationsKey = 'downloaded_translations';

  List<QuranTranslation>? _cachedEditions;
  Set<String> _downloadedIdentifiers = {};

  /// Get selected ayah translation identifier (default: Urdu)
  Future<String> getSelectedAyahTranslation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedTranslationKey) ?? 'ur.junagarhi';
  }

  /// Set selected ayah translation
  Future<void> setSelectedAyahTranslation(String identifier) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedTranslationKey, identifier);
  }

  /// Get selected word-by-word translation (default: Urdu)
  Future<String> getSelectedWbwTranslation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedWbwKey) ?? 'wbw_urdu';
  }

  /// Set selected word-by-word translation
  Future<void> setSelectedWbwTranslation(String identifier) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedWbwKey, identifier);
  }

  /// Load downloaded translations list
  Future<void> _loadDownloadedList() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_downloadedTranslationsKey) ?? [];
    _downloadedIdentifiers = list.toSet();
  }

  /// Check if translation is downloaded
  Future<bool> isDownloaded(String identifier) async {
    if (_downloadedIdentifiers.isEmpty) {
      await _loadDownloadedList();
    }
    return _downloadedIdentifiers.contains(identifier);
  }

  /// Get all available translations (bundled + downloaded + online)
  Future<List<QuranTranslation>> getAllTranslations() async {
    await _loadDownloadedList();

    final List<QuranTranslation> result = [];

    // Add bundled translations first
    result.addAll(QuranTranslation.bundledTranslations);

    // Add downloaded translations
    for (final id in _downloadedIdentifiers) {
      if (!result.any((t) => t.identifier == id)) {
        final edition = _cachedEditions?.firstWhere(
          (e) => e.identifier == id,
          orElse: () => QuranTranslation(
            identifier: id,
            name: id,
            englishName: id,
            language: '',
            languageName: '',
            source: TranslationSource.downloaded,
          ),
        );
        if (edition != null) {
          result.add(
            QuranTranslation(
              identifier: edition.identifier,
              name: edition.name,
              englishName: edition.englishName,
              language: edition.language,
              languageName: edition.languageName,
              source: TranslationSource.downloaded,
            ),
          );
        }
      }
    }

    return result;
  }

  /// Fetch translation editions from API or Cache
  Future<List<QuranTranslation>> fetchOnlineTranslations() async {
    if (_cachedEditions != null) return _cachedEditions!;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/edition/type/translation'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> list = data['data'];
        _cachedEditions = list
            .map((e) => QuranTranslation.fromJson(e))
            .toList();
        return _cachedEditions!;
      }
    } catch (e) {
      debugPrint('Error fetching editions: $e');
    }
    return [];
  }

  /// Download a translation
  Future<bool> downloadTranslation(String identifier) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/quran/$identifier'));
      if (response.statusCode == 200) {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/translations/$identifier.json');
        await file.create(recursive: true);
        await file.writeAsString(response.body);

        // Update downloaded list
        _downloadedIdentifiers.add(identifier);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(
          _downloadedTranslationsKey,
          _downloadedIdentifiers.toList(),
        );
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error downloading translation: $e');
      return false;
    }
  }

  /// Alias for compatibility
  Future<String> getAyahTranslation(
    int surah,
    int ayah,
    String identifier,
  ) async {
    return getAyahTranslationText(identifier, surah, ayah);
  }

  // Array of ayah counts per surah (114)
  static const List<int> ayahsPerSurah = [
    7,
    286,
    200,
    176,
    120,
    165,
    206,
    75,
    129,
    109,
    123,
    111,
    43,
    52,
    99,
    128,
    111,
    110,
    98,
    135,
    112,
    78,
    118,
    64,
    77,
    227,
    93,
    88,
    69,
    60,
    34,
    30,
    73,
    54,
    45,
    83,
    182,
    88,
    75,
    85,
    54,
    53,
    89,
    59,
    37,
    35,
    38,
    29,
    18,
    45,
    60,
    49,
    62,
    55,
    78,
    96,
    29,
    22,
    24,
    13,
    14,
    11,
    11,
    18,
    12,
    12,
    30,
    52,
    52,
    44,
    28,
    28,
    20,
    56,
    40,
    31,
    50,
    40,
    46,
    42,
    29,
    19,
    36,
    25,
    22,
    17,
    19,
    26,
    30,
    20,
    15,
    21,
    11,
    8,
    8,
    19,
    5,
    8,
    8,
    11,
    11,
    8,
    3,
    9,
    5,
    4,
    7,
    3,
    6,
    3,
    5,
    4,
    5,
    6,
  ];

  /// Get translation text for a specific ayah
  Future<String> getAyahTranslationText(
    String identifier,
    int surah,
    int ayah,
  ) async {
    // Map identifier to filename
    String filename;
    bool isXml = false;

    // Explicit mapping based on known assets
    if (identifier.contains('junagarhi')) {
      filename = 'ur.junagarhi.xml';
      isXml = true;
    } else if (identifier.contains('abdulwali')) {
      filename = 'ps.abdulwali.xml';
      isXml = true;
    } else if (identifier.contains('ahmedali')) {
      filename = 'eng-ahmedali.json';
    } else {
      // Allow direct filename usage if identifier matches
      filename = '$identifier.json';
    }

    try {
      // Use rootBundle to load assets
      // Note: All translation assets must be declared in pubspec.yaml
      final content = await rootBundle.loadString(
        'assets/translations/$filename',
      );

      if (isXml) {
        return _parseXmlTranslation(content, surah, ayah);
      } else {
        return _parseJsonTranslation(content, surah, ayah);
      }
    } catch (e) {
      debugPrint('Error loading translation asset $filename: $e');

      // Fallback to downloaded files check (as per original logic logic)
      try {
        if (await isDownloaded(identifier)) {
          final dir = await getApplicationDocumentsDirectory();
          final file = File('${dir.path}/translations/$identifier.json');
          if (await file.exists()) {
            final content = await file.readAsString();
            return _parseJsonTranslation(content, surah, ayah);
          }
        }
      } catch (e2) {
        debugPrint('Error loading downloaded translation: $e2');
      }

      return "Translation not available";
    }
  }

  String _parseXmlTranslation(String content, int surah, int ayah) {
    try {
      final document = XmlDocument.parse(content);
      // Standard Tanzil XML format: <quran> <sura index="1"> <aya index="1" text="..." />
      final suraNode = document
          .findAllElements('sura')
          .firstWhere((node) => node.getAttribute('index') == surah.toString());
      final ayaNode = suraNode
          .findAllElements('aya')
          .firstWhere((node) => node.getAttribute('index') == ayah.toString());
      return ayaNode.getAttribute('text') ?? '';
    } catch (e) {
      return 'Error parsing content';
    }
  }

  String _parseJsonTranslation(String content, int surah, int ayah) {
    try {
      final data = json.decode(content);
      // Handle eng-ahmedali.json structure (usually map or list of surahs)
      if (data is Map) {
        if (data.containsKey('quran')) {
          final quran = data['quran'];
          // 1. Array format: "quran": [ { "chapter": 1, "verse": 1, "text": "..." }, ... ]
          if (quran is List) {
            final verseData = quran.firstWhere(
              (item) => item['chapter'] == surah && item['verse'] == ayah,
              orElse: () => null,
            );
            if (verseData != null) {
              return verseData['text']?.toString() ?? '';
            }
          }
          // 2. Nested format: "quran": { "suras": [...] }
          else if (quran != null &&
              quran is Map &&
              quran.containsKey('suras')) {
            final suras = quran['suras'] as List;
            // Find surah by 'index': "1", "2"
            final sData = suras.firstWhere(
              (s) => s['index'] == surah.toString(),
              orElse: () => null,
            );
            if (sData != null) {
              final ayas = sData['aya'] as List;
              final aData = ayas.firstWhere(
                (a) => a['index'] == ayah.toString(),
                orElse: () => null,
              );
              return aData != null ? aData['text'] : '';
            }
          }
        } else if (data.containsKey('data')) {
          // API response format
          final surahs = data['data']['surahs'] as List;
          final surahData = surahs.firstWhere(
            (s) => s['number'] == surah,
            orElse: () => null,
          );
          if (surahData != null) {
            final ayahs = surahData['ayahs'] as List;
            final ayahData = ayahs.firstWhere(
              (a) => a['numberInSurah'] == ayah,
              orElse: () => null,
            );
            if (ayahData != null) return ayahData['text'];
          }
        }
      }
      return "Format not supported";
    } catch (e) {
      return 'Error parsing content: $e';
    }
  }
}
