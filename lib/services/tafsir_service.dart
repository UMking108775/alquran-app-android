import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quran_tafsir.dart';

/// Service for managing Quran Tafsir (Commentary)
class TafsirService {
  static final TafsirService _instance = TafsirService._internal();
  factory TafsirService() => _instance;
  TafsirService._internal();

  static const String _baseUrl = 'https://api.quran.com/api/v4';
  static const String _cdnUrl = 'https://api.qurancdn.com/api/v4';
  static const String _selectedTafsirKey = 'selected_tafsir';
  static const String _downloadedTafsirsKey = 'downloaded_tafsirs';
  static const String _tafsirMetadataKey = 'tafsir_metadata';

  List<QuranTafsir>? _cachedTafsirs;
  Set<String> _downloadedSlugs = {};
  Map<String, QuranTafsir> _tafsirMetadata = {};

  /// Get selected tafsir slug (null means disabled)
  Future<String?> getSelectedTafsir() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedTafsirKey);
  }

  /// Set selected tafsir
  Future<void> setSelectedTafsir(String? slug) async {
    final prefs = await SharedPreferences.getInstance();
    if (slug == null) {
      await prefs.remove(_selectedTafsirKey);
    } else {
      await prefs.setString(_selectedTafsirKey, slug);
    }
  }

  /// Load downloaded tafsirs list from preferences
  Future<void> _loadDownloadedList() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_downloadedTafsirsKey) ?? [];
    _downloadedSlugs = list.toSet();

    // Load metadata
    final metadataJson = prefs.getString(_tafsirMetadataKey);
    if (metadataJson != null) {
      try {
        final Map<String, dynamic> data = json.decode(metadataJson);
        _tafsirMetadata = data.map(
          (key, value) => MapEntry(
            key,
            QuranTafsir.fromJson(
              value,
            ).copyWith(source: TafsirSource.downloaded),
          ),
        );
      } catch (e) {
        debugPrint('Error loading tafsir metadata: $e');
      }
    }
  }

  /// Save tafsir metadata
  Future<void> _saveTafsirMetadata(QuranTafsir tafsir) async {
    _tafsirMetadata[tafsir.slug] = tafsir;
    final prefs = await SharedPreferences.getInstance();
    final data = _tafsirMetadata.map(
      (key, value) => MapEntry(key, value.toJson()),
    );
    await prefs.setString(_tafsirMetadataKey, json.encode(data));
  }

  /// Check if tafsir is downloaded
  Future<bool> isTafsirDownloaded(String slug) async {
    if (_downloadedSlugs.isEmpty) {
      await _loadDownloadedList();
    }
    return _downloadedSlugs.contains(slug);
  }

  /// Get list of downloaded tafsirs
  Future<List<QuranTafsir>> getDownloadedTafsirs() async {
    await _loadDownloadedList();
    return _tafsirMetadata.values.toList();
  }

  /// Fetch all available tafsirs from API
  Future<List<QuranTafsir>> fetchAvailableTafsirs() async {
    if (_cachedTafsirs != null) return _cachedTafsirs!;

    try {
      final response = await http.get(Uri.parse('$_baseUrl/resources/tafsirs'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> tafsirsList = data['tafsirs'] ?? [];

        _cachedTafsirs = tafsirsList
            .map((t) => QuranTafsir.fromJson(t))
            .toList();

        return _cachedTafsirs!;
      }
    } catch (e) {
      debugPrint('Error fetching tafsirs: $e');
    }

    return [];
  }

  /// Get tafsir text for a specific ayah
  Future<String?> getTafsirForAyah(int surah, int ayah, String slug) async {
    // First try to get from downloaded data
    if (await isTafsirDownloaded(slug)) {
      final text = await _getDownloadedTafsir(surah, ayah, slug);
      if (text != null) return text;
    }

    // Fall back to API
    return await _fetchTafsirFromApi(surah, ayah, slug);
  }

  /// Fetch tafsir from API
  Future<String?> _fetchTafsirFromApi(int surah, int ayah, String slug) async {
    try {
      final response = await http.get(
        Uri.parse('$_cdnUrl/tafsirs/$slug/by_ayah/$surah:$ayah'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final tafsir = data['tafsir'];
        if (tafsir != null) {
          // The text might be HTML, we'll strip basic tags
          String text = tafsir['text'] ?? '';
          text = _stripHtmlTags(text);
          return text.isNotEmpty ? text : null;
        }
      }
    } catch (e) {
      debugPrint('Error fetching tafsir from API: $e');
    }
    return null;
  }

  /// Get tafsir from downloaded file
  Future<String?> _getDownloadedTafsir(int surah, int ayah, String slug) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/tafsirs/$slug/surah_$surah.json');

      if (await file.exists()) {
        final content = await file.readAsString();
        final data = json.decode(content);

        // Find the ayah in the data
        if (data is Map && data.containsKey('verses')) {
          final verses = data['verses'] as Map<String, dynamic>?;
          if (verses != null) {
            final verseKey = '$surah:$ayah';
            final verseData = verses[verseKey];
            if (verseData != null) {
              String text = verseData['text'] ?? '';
              return _stripHtmlTags(text);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error reading downloaded tafsir: $e');
    }
    return null;
  }

  /// Download tafsir for offline use
  /// Downloads all 114 surahs
  Future<bool> downloadTafsir(
    QuranTafsir tafsir, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final tafsirDir = Directory('${dir.path}/tafsirs/${tafsir.slug}');
      await tafsirDir.create(recursive: true);

      int totalAyahs = 6236;
      int downloadedAyahs = 0;

      // Download surah by surah
      for (int surah = 1; surah <= 114; surah++) {
        final success = await _downloadSurahTafsir(
          tafsir.slug,
          surah,
          tafsirDir.path,
          onProgress: (surahProgress) {
            // Calculate overall progress
            // surahProgress is normalized (0-1) for current surah
            // But simpler to just track ayahs
          },
          onAyahDownloaded: () {
            downloadedAyahs++;
            onProgress?.call(downloadedAyahs / totalAyahs);
          },
        );

        if (!success) {
          debugPrint('Failed to download tafsir for surah $surah');
        }
      }

      // Mark as downloaded
      _downloadedSlugs.add(tafsir.slug);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _downloadedTafsirsKey,
        _downloadedSlugs.toList(),
      );

      // Save metadata
      await _saveTafsirMetadata(
        tafsir.copyWith(source: TafsirSource.downloaded),
      );

      return true;
    } catch (e) {
      debugPrint('Error downloading tafsir: $e');
      return false;
    }
  }

  /// Download tafsir for a single surah
  Future<bool> _downloadSurahTafsir(
    String slug,
    int surah,
    String dirPath, {
    Function(double)? onProgress,
    VoidCallback? onAyahDownloaded,
  }) async {
    try {
      // Get ayah count for this surah
      final ayahCount = _ayahsPerSurah[surah - 1];
      final Map<String, dynamic> verses = {};

      // Batch requests to improve speed
      final batchSize = 5;

      for (int i = 1; i <= ayahCount; i += batchSize) {
        final end = (i + batchSize - 1 < ayahCount)
            ? i + batchSize - 1
            : ayahCount;
        final futures = <Future<MapEntry<int, String?>>>[];

        for (int ayah = i; ayah <= end; ayah++) {
          futures.add(
            _fetchTafsirFromApi(surah, ayah, slug).then((text) {
              onAyahDownloaded?.call();
              return MapEntry(ayah, text);
            }),
          );
        }

        final results = await Future.wait(futures);

        for (final entry in results) {
          if (entry.value != null) {
            verses['$surah:${entry.key}'] = {'text': entry.value};
          }
        }
      }

      // Save to file
      final file = File('$dirPath/surah_$surah.json');
      await file.writeAsString(json.encode({'verses': verses}));

      return true;
    } catch (e) {
      debugPrint('Error downloading surah $surah tafsir: $e');
      return false;
    }
  }

  /// Delete downloaded tafsir
  Future<bool> deleteTafsir(String slug) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final tafsirDir = Directory('${dir.path}/tafsirs/$slug');

      if (await tafsirDir.exists()) {
        await tafsirDir.delete(recursive: true);
      }

      _downloadedSlugs.remove(slug);
      _tafsirMetadata.remove(slug);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _downloadedTafsirsKey,
        _downloadedSlugs.toList(),
      );

      // Update metadata
      final data = _tafsirMetadata.map(
        (key, value) => MapEntry(key, value.toJson()),
      );
      await prefs.setString(_tafsirMetadataKey, json.encode(data));

      // Clear selection if this was selected
      final selected = await getSelectedTafsir();
      if (selected == slug) {
        await setSelectedTafsir(null);
      }

      return true;
    } catch (e) {
      debugPrint('Error deleting tafsir: $e');
      return false;
    }
  }

  /// Strip HTML tags from text
  String _stripHtmlTags(String htmlText) {
    // Remove HTML tags
    final tagRegex = RegExp(r'<[^>]*>', multiLine: true);
    String text = htmlText.replaceAll(tagRegex, '');

    // Decode common HTML entities
    text = text
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('<br>', '\n')
        .replaceAll('<br/>', '\n')
        .replaceAll('<br />', '\n');

    return text.trim();
  }

  // Ayah counts per surah (1-114)
  static const List<int> _ayahsPerSurah = [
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
}
