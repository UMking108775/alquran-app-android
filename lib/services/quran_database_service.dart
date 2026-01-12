import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/quran_page_info.dart';
import '../models/quran_script_config.dart';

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

    // Initialize Ayah info database for current script
    if (_ayahInfoDb == null) {
      await _loadScriptDatabase(_currentScript);
    }
  }

  /// Switch to a different script type
  Future<void> switchScript(QuranScriptType scriptType) async {
    if (_currentScript == scriptType && _ayahInfoDb != null) return;

    _currentScript = scriptType;
    await _loadScriptDatabase(scriptType);
  }

  /// Load the ayah info database for a specific script
  Future<void> _loadScriptDatabase(QuranScriptType scriptType) async {
    // Close existing ayah info db
    await _ayahInfoDb?.close();

    final databasesPath = await getDatabasesPath();
    _ayahInfoDb = await _initDatabase(
      databasesPath,
      scriptType.databaseName,
      scriptType.databasePath,
    );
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

  /// Get all glyph coordinates for a specific page
  Future<List<AyahGlyph>> getPageGlyphs(int pageNumber) async {
    if (_ayahInfoDb == null) await initialize();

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
  Future<int?> getPageForSurah(int surahNumber) async {
    if (_ayahInfoDb == null) await initialize();

    final results = await _ayahInfoDb!.query(
      'glyphs',
      columns: ['page_number'],
      where: 'sura_number = ?',
      whereArgs: [surahNumber],
      orderBy: 'page_number ASC',
      limit: 1,
    );

    if (results.isEmpty) return null;
    return results.first['page_number'] as int;
  }

  /// Get the page number for a specific para (juz)
  /// Paras start at specific pages
  int getPageForPara(int paraNumber) {
    // Para to page mapping (approximate - first page of each para)
    const paraPages = [
      1, // Para 1
      22, // Para 2
      42, // Para 3
      62, // Para 4
      82, // Para 5
      102, // Para 6
      121, // Para 7
      142, // Para 8
      162, // Para 9
      182, // Para 10
      201, // Para 11
      222, // Para 12
      242, // Para 13
      262, // Para 14
      282, // Para 15
      302, // Para 16
      322, // Para 17
      342, // Para 18
      362, // Para 19
      382, // Para 20
      402, // Para 21
      422, // Para 22
      442, // Para 23
      462, // Para 24
      482, // Para 25
      502, // Para 26
      522, // Para 27
      542, // Para 28
      562, // Para 29
      582, // Para 30
    ];

    if (paraNumber < 1 || paraNumber > 30) return 1;
    return paraPages[paraNumber - 1];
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
