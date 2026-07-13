import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/quran_page_info.dart';
import '../models/quran_script_config.dart';
import 'quran_metadata_service.dart';
import 'script_download_service.dart';

/// Service for accessing Quran databases
/// Supports switching between different script types
class QuranDatabaseService {
  static final QuranDatabaseService _instance =
      QuranDatabaseService._internal();
  factory QuranDatabaseService() => _instance;
  QuranDatabaseService._internal();

  Database? _quranTextDb;
  Database? _ayahInfoDb;
  Database? _wordsDb;

  QuranScriptType _currentScript = QuranScriptType.mushafMadani;
  bool _isTextDbInitialized = false;
  bool _isWordsDbInitialized = false;

  QuranScriptType get currentScript => _currentScript;

  /// Initialize databases by copying from assets
  Future<void> initialize() async {
    final databasesPath = await getDatabasesPath();

    if (!_isTextDbInitialized) {
      // Initialize Quran Arabic text database (shared across all scripts)
      _quranTextDb = await _initDatabase(
        databasesPath,
        'quran.ar.db',
        'assets/quran_data/quran.ar.db',
      );
      _isTextDbInitialized = true;
    }

    if (!_isWordsDbInitialized) {
      // Initialize Words database (shared)
      _wordsDb = await _initDatabase(
        databasesPath,
        'words.db',
        'assets/quran_data/words.db',
      );
      _isWordsDbInitialized = true;
    }

    // Note: ayahinfo database is NOT loaded during initialize()
    // It's loaded on-demand via switchScript() when Page View is needed
    // This allows the app to work without any downloaded scripts
  }

  /// Switch to a different script type
  /// Returns true if script database was loaded successfully
  Future<bool> switchScript(QuranScriptType scriptType) async {
    if (_currentScript == scriptType && _ayahInfoDb != null) return true;

    _currentScript = scriptType;
    return await _loadScriptDatabase(scriptType);
  }

  /// Load the ayah info database for a specific script
  /// Tries to load from downloaded location (assets are no longer bundled)
  /// Returns false if no database could be loaded
  Future<bool> _loadScriptDatabase(QuranScriptType scriptType) async {
    // Close existing ayah info db
    await _ayahInfoDb?.close();
    _ayahInfoDb = null;

    // Try to load from downloaded location
    final downloadService = ScriptDownloadService();
    final downloadedDbPath = await downloadService.getDatabasePath(scriptType);

    if (downloadedDbPath != null && await File(downloadedDbPath).exists()) {
      try {
        _ayahInfoDb = await openDatabase(downloadedDbPath, readOnly: true);
        debugPrint('Loaded script database from: $downloadedDbPath');
        return true;
      } catch (e) {
        debugPrint('Error loading downloaded database: $e');
        return false;
      }
    }

    // No downloaded script available
    debugPrint('No downloaded script available for ${scriptType.name}');
    return false;
  }

  /// Copy database from assets to device storage if not exists
  Future<Database> _initDatabase(
    String databasesPath,
    String dbName,
    String assetPath,
  ) async {
    final path = join(databasesPath, dbName);

    // Check if database exists
    final exists = await databaseExists(path);

    if (!exists) {
      // Make sure the parent directory exists
      try {
        await Directory(dirname(path)).create(recursive: true);
      } catch (_) {}

      // Copy from assets
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await File(path).writeAsBytes(bytes, flush: true);
    }

    return await openDatabase(path, readOnly: true);
  }

  /// Get Arabic text for a specific surah and ayah
  Future<AyahText?> getAyahText(int surah, int ayah) async {
    if (_quranTextDb == null) await initialize();

    final results = await _quranTextDb!.query(
      'arabic_text',
      where: 'sura = ? AND ayah = ?',
      whereArgs: [surah, ayah],
      limit: 1,
    );

    if (results.isEmpty) return null;
    return AyahText.fromMap(results.first);
  }

  /// Get Arabic text for a list of ayahs (batch query)
  Future<List<AyahText>> getAyahTextForAyahs(
    List<Map<String, int>> keys,
  ) async {
    if (_quranTextDb == null) await initialize();
    if (keys.isEmpty) return [];

    final whereBuffer = StringBuffer();
    final args = <Object>[];

    for (int i = 0; i < keys.length; i++) {
      if (i > 0) whereBuffer.write(' OR ');
      whereBuffer.write('(sura = ? AND ayah = ?)');
      args.add(keys[i]['surah']!);
      args.add(keys[i]['ayah']!);
    }

    final results = await _quranTextDb!.query(
      'arabic_text',
      where: whereBuffer.toString(),
      whereArgs: args,
      orderBy: 'sura ASC, ayah ASC',
    );

    return results.map((m) => AyahText.fromMap(m)).toList();
  }

  /// Get all ayahs for a specific surah
  Future<List<AyahText>> getSurahAyahs(int surah) async {
    if (_quranTextDb == null) await initialize();

    final results = await _quranTextDb!.query(
      'arabic_text',
      where: 'sura = ?',
      whereArgs: [surah],
      orderBy: 'ayah ASC',
    );

    return results.map((m) => AyahText.fromMap(m)).toList();
  }

  // Cache for surah ayah counts
  Map<int, int>? _surahAyahCounts;

  Future<void> _ensureSurahCountsLoaded() async {
    if (_surahAyahCounts != null) return;

    if (_quranTextDb == null) await initialize();

    final results = await _quranTextDb!.rawQuery(
      'SELECT sura, COUNT(*) as count FROM arabic_text GROUP BY sura',
    );
    _surahAyahCounts = {
      for (final row in results) row['sura'] as int: row['count'] as int,
    };
  }

  /// Get approximate starting global ayah index for a given surah/ayah
  int _getGlobalAyahIndex(int surah, int ayah) {
    if (_surahAyahCounts == null) return 0;

    int index = 0;
    for (int i = 1; i < surah; i++) {
      index += _surahAyahCounts![i] ?? 0;
    }
    return index + ayah - 1;
  }

  /// Get ayahs for a specific page number
  /// Uses XML metadata for 100% accurate page mapping
  Future<List<AyahText>> getAyahsForPage(int pageNumber) async {
    if (_quranTextDb == null) await initialize();
    await _ensureSurahCountsLoaded();

    // Initialize metadata service if needed
    final metadataService = QuranMetadataService();
    await metadataService.initialize();

    // 1. Get exact start for this page
    final start = metadataService.getPageStart(pageNumber);
    if (start == null) {
      // Fallback or out of range
      return [];
    }

    // 2. Get exact start for next page to determine count
    // Page 604 is the last page.
    final nextStart = metadataService.getPageStart(pageNumber + 1);

    // 3. Calculate global indices
    final startGlobal = _getGlobalAyahIndex(start.sura, start.ayah);

    int limit;
    if (nextStart != null) {
      final endGlobal = _getGlobalAyahIndex(nextStart.sura, nextStart.ayah);
      limit = endGlobal - startGlobal;
    } else {
      // If last page or next page not found, fetch a reasonable amount (e.g. 50 ayahs)
      // Page 604 contains Surah 112, 113, 114 (total ~15 ayahs)
      limit = 50;
    }

    // 4. Query exact range
    final results = await _quranTextDb!.rawQuery('''
      SELECT * FROM arabic_text 
      ORDER BY sura, ayah 
      LIMIT $limit OFFSET $startGlobal
    ''');

    return results.map((m) => AyahText.fromMap(m)).toList();
  }

  /// Get all glyph coordinates for a specific page
  Future<List<AyahGlyph>> getPageGlyphs(int pageNumber) async {
    // Note: _ayahInfoDb is loaded via switchScript(), not initialize()
    // If it's null, the script hasn't been downloaded or loaded yet
    if (_ayahInfoDb == null) {
      // Try to load the current script (this handles the race condition
      // where QuranPageView loads before QuranReaderScreen finishes init)
      final loaded = await _loadScriptDatabase(_currentScript);
      if (!loaded || _ayahInfoDb == null) {
        // Script not available - return empty list instead of crashing
        debugPrint(
          'getPageGlyphs: No script database available for page $pageNumber',
        );
        return [];
      }
    }

    final results = await _ayahInfoDb!.query(
      'glyphs',
      where: 'page_number = ?',
      whereArgs: [pageNumber],
      orderBy: 'glyph_id ASC',
    );

    return results.map((m) => AyahGlyph.fromMap(m)).toList();
  }

  /// Get QuranPageData for a specific page
  Future<QuranPageData> getPageData(int pageNumber) async {
    final glyphs = await getPageGlyphs(pageNumber);
    final dimensions = QuranPageData.getImageDimensions(pageNumber);

    return QuranPageData(
      pageNumber: pageNumber,
      glyphs: glyphs,
      imageWidth: dimensions.width,
      imageHeight: dimensions.height,
    );
  }

  /// Get the page number for a specific surah
  /// Returns the first page where the surah appears
  /// Get the page number for a specific surah
  /// Returns the first page where the surah appears
  Future<int?> getPageForSurah(int surahNumber) async {
    // initialize metadata if needed
    final metadataService = QuranMetadataService();
    await metadataService.initialize();

    return metadataService.getPageForSurah(surahNumber);
  }

  /// Get the page number for a specific para (juz)
  /// Paras start at specific pages
  /// Get the page number for a specific para (juz)
  /// Paras start at specific pages defined in metadata
  Future<int> getPageForPara(int paraNumber) async {
    // initialize metadata if needed
    final metadataService = QuranMetadataService();
    await metadataService.initialize();

    return metadataService.getPageForJuz(paraNumber);
  }

  /// Get the starting Surah and Ayah for a specific Juz
  ({int sura, int ayah})? getJuzStart(int paraNumber) {
    if (_ayahInfoDb == null) {
      // Just try to use metadata directly, assuming it's initialized by getPageForPara
      // Warning: if getPageForPara wasn't called, this might be uninitialized.
      // But in HomeScreen we call getPageForPara just before.
      return QuranMetadataService().getJuzStart(paraNumber);
    }
    return QuranMetadataService().getJuzStart(paraNumber);
  }

  /// Get surah name based on surah number
  String getSurahName(int surahNumber) {
    const surahNames = [
      'Al-Fatiha',
      'Al-Baqarah',
      'Aal-E-Imran',
      'An-Nisa',
      'Al-Maeda',
      'Al-Anam',
      'Al-Araf',
      'Al-Anfal',
      'At-Tawba',
      'Yunus',
      'Hud',
      'Yusuf',
      'Ar-Rad',
      'Ibrahim',
      'Al-Hijr',
      'An-Nahl',
      'Al-Isra',
      'Al-Kahf',
      'Maryam',
      'Ta-Ha',
      'Al-Anbiya',
      'Al-Hajj',
      'Al-Muminun',
      'An-Nur',
      'Al-Furqan',
      'Ash-Shuara',
      'An-Naml',
      'Al-Qasas',
      'Al-Ankabut',
      'Ar-Rum',
      'Luqman',
      'As-Sajda',
      'Al-Ahzab',
      'Saba',
      'Fatir',
      'Ya-Sin',
      'As-Saffat',
      'Sad',
      'Az-Zumar',
      'Ghafir',
      'Fussilat',
      'Ash-Shura',
      'Az-Zukhruf',
      'Ad-Dukhan',
      'Al-Jathiya',
      'Al-Ahqaf',
      'Muhammad',
      'Al-Fath',
      'Al-Hujurat',
      'Qaf',
      'Adh-Dhariyat',
      'At-Tur',
      'An-Najm',
      'Al-Qamar',
      'Ar-Rahman',
      'Al-Waqia',
      'Al-Hadid',
      'Al-Mujadila',
      'Al-Hashr',
      'Al-Mumtahina',
      'As-Saff',
      'Al-Jumua',
      'Al-Munafiqun',
      'At-Taghabun',
      'At-Talaq',
      'At-Tahrim',
      'Al-Mulk',
      'Al-Qalam',
      'Al-Haaqqa',
      'Al-Maarij',
      'Nuh',
      'Al-Jinn',
      'Al-Muzzammil',
      'Al-Muddaththir',
      'Al-Qiyama',
      'Al-Insan',
      'Al-Mursalat',
      'An-Naba',
      'An-Naziat',
      'Abasa',
      'At-Takwir',
      'Al-Infitar',
      'Al-Mutaffifin',
      'Al-Inshiqaq',
      'Al-Buruj',
      'At-Tariq',
      'Al-Ala',
      'Al-Ghashiya',
      'Al-Fajr',
      'Al-Balad',
      'Ash-Shams',
      'Al-Lail',
      'Ad-Duha',
      'Ash-Sharh',
      'At-Tin',
      'Al-Alaq',
      'Al-Qadr',
      'Al-Bayyina',
      'Az-Zalzala',
      'Al-Adiyat',
      'Al-Qaria',
      'At-Takathur',
      'Al-Asr',
      'Al-Humaza',
      'Al-Fil',
      'Quraish',
      'Al-Maun',
      'Al-Kawthar',
      'Al-Kafirun',
      'An-Nasr',
      'Al-Masad',
      'Al-Ikhlas',
      'Al-Falaq',
      'An-Nas',
    ];

    if (surahNumber < 1 || surahNumber > 114) return 'Unknown';
    return surahNames[surahNumber - 1];
  }

  /// Get words for a specific ayah (raw data)
  /// Get words for a list of ayahs (batch query)
  Future<List<Map<String, dynamic>>> getWordsForAyahs(
    List<Map<String, int>> keys,
  ) async {
    if (_wordsDb == null) await initialize();
    if (keys.isEmpty) return [];

    // Construct WHERE clause
    // (sura = ? AND ayah = ?) OR (sura = ? AND ayah = ?) ...
    final whereBuffer = StringBuffer();
    final args = <Object>[];

    for (int i = 0; i < keys.length; i++) {
      if (i > 0) whereBuffer.write(' OR ');
      whereBuffer.write('(sura = ? AND ayah = ?)');
      args.add(keys[i]['surah']!);
      args.add(keys[i]['ayah']!);
    }

    return await _wordsDb!.query(
      'allwords',
      where: whereBuffer.toString(),
      whereArgs: args,
      orderBy: 'sura ASC, ayah ASC, word ASC',
    );
  }

  /// Get words for a specific ayah (raw data)
  Future<List<Map<String, dynamic>>> getWordsForAyah(
    int surah,
    int ayah,
  ) async {
    if (_wordsDb == null) await initialize();

    // Query words.db
    return await _wordsDb!.query(
      'allwords',
      where: 'sura = ? AND ayah = ?',
      whereArgs: [surah, ayah],
      orderBy: 'word ASC',
    );
  }

  /// Close all databases
  Future<void> close() async {
    await _quranTextDb?.close();
    await _ayahInfoDb?.close();
    await _wordsDb?.close();
    _quranTextDb = null;
    _ayahInfoDb = null;
    _wordsDb = null;
    _isTextDbInitialized = false;
    _isWordsDbInitialized = false;
  }
}
