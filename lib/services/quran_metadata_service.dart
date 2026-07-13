import 'package:flutter/services.dart' show rootBundle;
import 'package:xml/xml.dart';
import '../models/quran_navigation_models.dart';

/// Service to parse and provide data from quran-metadata.xml
/// This is the SINGLE SOURCE OF TRUTH for all Quran navigation metadata
class QuranMetadataService {
  static final QuranMetadataService _instance =
      QuranMetadataService._internal();
  factory QuranMetadataService() => _instance;
  QuranMetadataService._internal();

  // === Page and Juz start data from XML ===
  Map<int, ({int sura, int ayah})>? _pageStarts;
  Map<int, ({int sura, int ayah})>? _juzStarts;

  // === Surah and Juz info lists ===
  List<SurahInfo>? _surahs;
  List<JuzInfo>? _juzs;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  // ============================================================
  // SURAH DATA - All 114 Surahs
  // ============================================================

  /// Get all 114 Surahs
  List<SurahInfo> get allSurahs => _surahs ?? [];

  /// Get a specific Surah by number (1-114)
  SurahInfo? getSurah(int number) {
    if (number < 1 || number > 114) return null;
    return _surahs?[number - 1];
  }

  /// Get total ayahs in a Surah
  int getTotalAyahsInSurah(int surahNumber) {
    final surah = getSurah(surahNumber);
    return surah?.ayahCount ?? 0;
  }

  /// Get summaries for Jump-to navigation UI
  List<SurahSummary> getSurahSummaries() {
    return allSurahs
        .map(
          (s) => SurahSummary(
            number: s.number,
            name: s.nameTransliteration,
            totalAyahs: s.ayahCount,
            startPage: s.startPage,
          ),
        )
        .toList();
  }

  // ============================================================
  // JUZ/PARA DATA - All 30 Juzs
  // ============================================================

  /// Get all 30 Juzs
  List<JuzInfo> get allJuzs => _juzs ?? [];

  /// Get a specific Juz by number (1-30)
  JuzInfo? getJuz(int number) {
    if (number < 1 || number > 30) return null;
    return _juzs?[number - 1];
  }

  // ============================================================
  // INITIALIZATION
  // ============================================================

  /// Initialize and parse the metadata file
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      final xmlString = await rootBundle.loadString(
        'assets/quran_data/quran-metadata.xml',
      );
      final document = XmlDocument.parse(xmlString);

      // Parse Pages
      final pages = document.findAllElements('page');
      _pageStarts = {};

      for (final page in pages) {
        final indexStr = page.getAttribute('index');
        final suraStr = page.getAttribute('sura');
        final ayahStr = page.getAttribute('aya');

        if (indexStr != null && suraStr != null && ayahStr != null) {
          final index = int.parse(indexStr);
          final sura = int.parse(suraStr);
          final ayah = int.parse(ayahStr);
          _pageStarts![index] = (sura: sura, ayah: ayah);
        }
      }

      // Parse Juzs
      final juzElements = document.findAllElements('juz');
      _juzStarts = {};

      for (final juz in juzElements) {
        final indexStr = juz.getAttribute('index');
        final suraStr = juz.getAttribute('sura');
        final ayahStr = juz.getAttribute('aya');

        if (indexStr != null && suraStr != null && ayahStr != null) {
          final index = int.parse(indexStr);
          final sura = int.parse(suraStr);
          final ayah = int.parse(ayahStr);
          _juzStarts![index] = (sura: sura, ayah: ayah);
        }
      }

      // Build Surah list with startPage calculated
      _buildSurahList();

      // Build Juz list with startPage calculated
      _buildJuzList();

      _initialized = true;
      print(
        'Quran Metadata Loaded: ${_pageStarts?.length} pages, ${_surahs?.length} surahs, ${_juzs?.length} juzs',
      );
    } catch (e) {
      print('Error loading quran-metadata.xml: $e');
      rethrow;
    }
  }

  /// Build the list of all 114 Surahs with start pages
  void _buildSurahList() {
    _surahs = _surahData.map((data) {
      final startPage = _calculatePageForSurah(data['number'] as int);
      return SurahInfo(
        number: data['number'] as int,
        nameArabic: data['nameArabic'] as String,
        nameTransliteration: data['nameTransliteration'] as String,
        ayahCount: data['ayahCount'] as int,
        revelation: data['revelation'] as String,
        startPage: startPage,
      );
    }).toList();
  }

  /// Build the list of all 30 Juzs with start pages
  void _buildJuzList() {
    _juzs = _juzData.map((data) {
      final juzNumber = data['number'] as int;
      final juzStart = _juzStarts?[juzNumber];
      final startPage = getPageForJuz(juzNumber);

      return JuzInfo(
        number: juzNumber,
        nameEnglish: data['nameEnglish'] as String,
        nameArabic: data['nameArabic'] as String,
        startSurah: juzStart?.sura ?? 1,
        startAyah: juzStart?.ayah ?? 1,
        startPage: startPage,
        verseCount: data['verseCount'] as int,
      );
    }).toList();
  }

  /// Calculate page for surah using page starts
  int _calculatePageForSurah(int surahNumber) {
    if (_pageStarts == null) return 1;

    for (int i = 1; i <= 604; i++) {
      final start = _pageStarts![i];
      if (start == null) continue;

      if (start.sura == surahNumber && start.ayah == 1) return i;
      if (start.sura > surahNumber) return i - 1;
    }
    return 604;
  }

  // ============================================================
  // PAGE NAVIGATION
  // ============================================================

  /// Get the page number where a specific Surah starts
  int getPageForSurah(int surahNumber) {
    // Use cached value if available
    final surah = getSurah(surahNumber);
    if (surah != null) return surah.startPage;

    // Fallback to calculation
    if (!_initialized || _pageStarts == null) return 1;
    return _calculatePageForSurah(surahNumber);
  }

  /// Get the starting Surah and Ayah for a specific page (1-604)
  ({int sura, int ayah})? getPageStart(int pageNumber) {
    if (!_initialized || _pageStarts == null) {
      if (pageNumber == 1) return (sura: 1, ayah: 1);
      return null;
    }
    return _pageStarts![pageNumber];
  }

  /// Get the page number where a specific Juz starts
  int getPageForJuz(int juzNumber) {
    // Use cached value if available
    final juz = getJuz(juzNumber);
    if (juz != null && _initialized) return juz.startPage;

    if (!_initialized || _juzStarts == null || _pageStarts == null) return 1;

    final start = _juzStarts![juzNumber];
    if (start == null) return 1;

    for (int i = 1; i <= 604; i++) {
      final pStart = _pageStarts![i];
      if (pStart == null) continue;

      if (pStart.sura > start.sura ||
          (pStart.sura == start.sura && pStart.ayah > start.ayah)) {
        return i - 1;
      }

      if (pStart.sura == start.sura && pStart.ayah == start.ayah) {
        return i;
      }
    }
    return 604;
  }

  /// Get the starting Surah and Ayah for a specific Juz (1-30)
  ({int sura, int ayah})? getJuzStart(int juzNumber) {
    if (!_initialized || _juzStarts == null) {
      if (juzNumber == 1) return (sura: 1, ayah: 1);
      return null;
    }
    return _juzStarts![juzNumber];
  }

  // ============================================================
  // STATIC SURAH DATA (114 Surahs)
  // ============================================================
  static const List<Map<String, dynamic>> _surahData = [
    {
      'number': 1,
      'nameArabic': 'ٱلْفَاتِحَة',
      'nameTransliteration': 'Al-Fatihah',
      'ayahCount': 7,
      'revelation': 'Meccan',
    },
    {
      'number': 2,
      'nameArabic': 'ٱلْبَقَرَة',
      'nameTransliteration': 'Al-Baqarah',
      'ayahCount': 286,
      'revelation': 'Medinan',
    },
    {
      'number': 3,
      'nameArabic': 'آل عمران',
      'nameTransliteration': 'Ali Imran',
      'ayahCount': 200,
      'revelation': 'Medinan',
    },
    {
      'number': 4,
      'nameArabic': 'ٱلنِّسَاء',
      'nameTransliteration': 'An-Nisa',
      'ayahCount': 176,
      'revelation': 'Medinan',
    },
    {
      'number': 5,
      'nameArabic': 'ٱلْمَائِدَة',
      'nameTransliteration': "Al-Ma'idah",
      'ayahCount': 120,
      'revelation': 'Medinan',
    },
    {
      'number': 6,
      'nameArabic': 'ٱلْأَنْعَام',
      'nameTransliteration': "Al-An'am",
      'ayahCount': 165,
      'revelation': 'Meccan',
    },
    {
      'number': 7,
      'nameArabic': 'ٱلْأَعْرَاف',
      'nameTransliteration': "Al-A'raf",
      'ayahCount': 206,
      'revelation': 'Meccan',
    },
    {
      'number': 8,
      'nameArabic': 'ٱلْأَنْفَال',
      'nameTransliteration': 'Al-Anfal',
      'ayahCount': 75,
      'revelation': 'Medinan',
    },
    {
      'number': 9,
      'nameArabic': 'ٱلتَّوْبَة',
      'nameTransliteration': 'At-Tawbah',
      'ayahCount': 129,
      'revelation': 'Medinan',
    },
    {
      'number': 10,
      'nameArabic': 'يُونُس',
      'nameTransliteration': 'Yunus',
      'ayahCount': 109,
      'revelation': 'Meccan',
    },
    {
      'number': 11,
      'nameArabic': 'هُود',
      'nameTransliteration': 'Hud',
      'ayahCount': 123,
      'revelation': 'Meccan',
    },
    {
      'number': 12,
      'nameArabic': 'يُوسُف',
      'nameTransliteration': 'Yusuf',
      'ayahCount': 111,
      'revelation': 'Meccan',
    },
    {
      'number': 13,
      'nameArabic': 'ٱلرَّعْد',
      'nameTransliteration': "Ar-Ra'd",
      'ayahCount': 43,
      'revelation': 'Medinan',
    },
    {
      'number': 14,
      'nameArabic': 'إِبْرَاهِيم',
      'nameTransliteration': 'Ibrahim',
      'ayahCount': 52,
      'revelation': 'Meccan',
    },
    {
      'number': 15,
      'nameArabic': 'ٱلْحِجْر',
      'nameTransliteration': 'Al-Hijr',
      'ayahCount': 99,
      'revelation': 'Meccan',
    },
    {
      'number': 16,
      'nameArabic': 'ٱلنَّحْل',
      'nameTransliteration': 'An-Nahl',
      'ayahCount': 128,
      'revelation': 'Meccan',
    },
    {
      'number': 17,
      'nameArabic': 'ٱلْإِسْرَاء',
      'nameTransliteration': "Al-Isra'",
      'ayahCount': 111,
      'revelation': 'Meccan',
    },
    {
      'number': 18,
      'nameArabic': 'ٱلْكَهْف',
      'nameTransliteration': 'Al-Kahf',
      'ayahCount': 110,
      'revelation': 'Meccan',
    },
    {
      'number': 19,
      'nameArabic': 'مَرْيَم',
      'nameTransliteration': 'Maryam',
      'ayahCount': 98,
      'revelation': 'Meccan',
    },
    {
      'number': 20,
      'nameArabic': 'طه',
      'nameTransliteration': 'Ta-Ha',
      'ayahCount': 135,
      'revelation': 'Meccan',
    },
    {
      'number': 21,
      'nameArabic': 'ٱلْأَنْبِيَاء',
      'nameTransliteration': "Al-Anbiya'",
      'ayahCount': 112,
      'revelation': 'Meccan',
    },
    {
      'number': 22,
      'nameArabic': 'ٱلْحَجّ',
      'nameTransliteration': 'Al-Hajj',
      'ayahCount': 78,
      'revelation': 'Medinan',
    },
    {
      'number': 23,
      'nameArabic': 'ٱلْمُؤْمِنُون',
      'nameTransliteration': "Al-Mu'minun",
      'ayahCount': 118,
      'revelation': 'Meccan',
    },
    {
      'number': 24,
      'nameArabic': 'ٱلنُّور',
      'nameTransliteration': 'An-Nur',
      'ayahCount': 64,
      'revelation': 'Medinan',
    },
    {
      'number': 25,
      'nameArabic': 'ٱلْفُرْقَان',
      'nameTransliteration': 'Al-Furqan',
      'ayahCount': 77,
      'revelation': 'Meccan',
    },
    {
      'number': 26,
      'nameArabic': 'ٱلشُّعَرَاء',
      'nameTransliteration': "Ash-Shu'ara",
      'ayahCount': 227,
      'revelation': 'Meccan',
    },
    {
      'number': 27,
      'nameArabic': 'ٱلنَّمْل',
      'nameTransliteration': 'An-Naml',
      'ayahCount': 93,
      'revelation': 'Meccan',
    },
    {
      'number': 28,
      'nameArabic': 'ٱلْقَصَص',
      'nameTransliteration': 'Al-Qasas',
      'ayahCount': 88,
      'revelation': 'Meccan',
    },
    {
      'number': 29,
      'nameArabic': 'ٱلْعَنْكَبُوت',
      'nameTransliteration': "Al-'Ankabut",
      'ayahCount': 69,
      'revelation': 'Meccan',
    },
    {
      'number': 30,
      'nameArabic': 'ٱلرُّوم',
      'nameTransliteration': 'Ar-Rum',
      'ayahCount': 60,
      'revelation': 'Meccan',
    },
    {
      'number': 31,
      'nameArabic': 'لُقْمَان',
      'nameTransliteration': 'Luqman',
      'ayahCount': 34,
      'revelation': 'Meccan',
    },
    {
      'number': 32,
      'nameArabic': 'ٱلسَّجْدَة',
      'nameTransliteration': 'As-Sajdah',
      'ayahCount': 30,
      'revelation': 'Meccan',
    },
    {
      'number': 33,
      'nameArabic': 'ٱلْأَحْزَاب',
      'nameTransliteration': 'Al-Ahzab',
      'ayahCount': 73,
      'revelation': 'Medinan',
    },
    {
      'number': 34,
      'nameArabic': 'سَبَأ',
      'nameTransliteration': "Saba'",
      'ayahCount': 54,
      'revelation': 'Meccan',
    },
    {
      'number': 35,
      'nameArabic': 'فَاطِر',
      'nameTransliteration': 'Fatir',
      'ayahCount': 45,
      'revelation': 'Meccan',
    },
    {
      'number': 36,
      'nameArabic': 'يس',
      'nameTransliteration': 'Ya-Sin',
      'ayahCount': 83,
      'revelation': 'Meccan',
    },
    {
      'number': 37,
      'nameArabic': 'ٱلصَّافَّات',
      'nameTransliteration': 'As-Saffat',
      'ayahCount': 182,
      'revelation': 'Meccan',
    },
    {
      'number': 38,
      'nameArabic': 'ص',
      'nameTransliteration': 'Sad',
      'ayahCount': 88,
      'revelation': 'Meccan',
    },
    {
      'number': 39,
      'nameArabic': 'ٱلزُّمَر',
      'nameTransliteration': 'Az-Zumar',
      'ayahCount': 75,
      'revelation': 'Meccan',
    },
    {
      'number': 40,
      'nameArabic': 'غَافِر',
      'nameTransliteration': 'Ghafir',
      'ayahCount': 85,
      'revelation': 'Meccan',
    },
    {
      'number': 41,
      'nameArabic': 'فُصِّلَت',
      'nameTransliteration': 'Fussilat',
      'ayahCount': 54,
      'revelation': 'Meccan',
    },
    {
      'number': 42,
      'nameArabic': 'ٱلشُّورَىٰ',
      'nameTransliteration': 'Ash-Shura',
      'ayahCount': 53,
      'revelation': 'Meccan',
    },
    {
      'number': 43,
      'nameArabic': 'ٱلزُّخْرُف',
      'nameTransliteration': 'Az-Zukhruf',
      'ayahCount': 89,
      'revelation': 'Meccan',
    },
    {
      'number': 44,
      'nameArabic': 'ٱلدُّخَان',
      'nameTransliteration': 'Ad-Dukhan',
      'ayahCount': 59,
      'revelation': 'Meccan',
    },
    {
      'number': 45,
      'nameArabic': 'ٱلْجَاثِيَة',
      'nameTransliteration': 'Al-Jathiyah',
      'ayahCount': 37,
      'revelation': 'Meccan',
    },
    {
      'number': 46,
      'nameArabic': 'ٱلْأَحْقَاف',
      'nameTransliteration': 'Al-Ahqaf',
      'ayahCount': 35,
      'revelation': 'Meccan',
    },
    {
      'number': 47,
      'nameArabic': 'مُحَمَّد',
      'nameTransliteration': 'Muhammad',
      'ayahCount': 38,
      'revelation': 'Medinan',
    },
    {
      'number': 48,
      'nameArabic': 'ٱلْفَتْح',
      'nameTransliteration': 'Al-Fath',
      'ayahCount': 29,
      'revelation': 'Medinan',
    },
    {
      'number': 49,
      'nameArabic': 'ٱلْحُجُرَات',
      'nameTransliteration': 'Al-Hujurat',
      'ayahCount': 18,
      'revelation': 'Medinan',
    },
    {
      'number': 50,
      'nameArabic': 'ق',
      'nameTransliteration': 'Qaf',
      'ayahCount': 45,
      'revelation': 'Meccan',
    },
    {
      'number': 51,
      'nameArabic': 'ٱلذَّارِيَات',
      'nameTransliteration': 'Adh-Dhariyat',
      'ayahCount': 60,
      'revelation': 'Meccan',
    },
    {
      'number': 52,
      'nameArabic': 'ٱلطُّور',
      'nameTransliteration': 'At-Tur',
      'ayahCount': 49,
      'revelation': 'Meccan',
    },
    {
      'number': 53,
      'nameArabic': 'ٱلنَّجْم',
      'nameTransliteration': 'An-Najm',
      'ayahCount': 62,
      'revelation': 'Meccan',
    },
    {
      'number': 54,
      'nameArabic': 'ٱلْقَمَر',
      'nameTransliteration': 'Al-Qamar',
      'ayahCount': 55,
      'revelation': 'Meccan',
    },
    {
      'number': 55,
      'nameArabic': 'ٱلرَّحْمَٰن',
      'nameTransliteration': 'Ar-Rahman',
      'ayahCount': 78,
      'revelation': 'Medinan',
    },
    {
      'number': 56,
      'nameArabic': 'ٱلْوَاقِعَة',
      'nameTransliteration': "Al-Waqi'ah",
      'ayahCount': 96,
      'revelation': 'Meccan',
    },
    {
      'number': 57,
      'nameArabic': 'ٱلْحَدِيد',
      'nameTransliteration': 'Al-Hadid',
      'ayahCount': 29,
      'revelation': 'Medinan',
    },
    {
      'number': 58,
      'nameArabic': 'ٱلْمُجَادِلَة',
      'nameTransliteration': 'Al-Mujadilah',
      'ayahCount': 22,
      'revelation': 'Medinan',
    },
    {
      'number': 59,
      'nameArabic': 'ٱلْحَشْر',
      'nameTransliteration': 'Al-Hashr',
      'ayahCount': 24,
      'revelation': 'Medinan',
    },
    {
      'number': 60,
      'nameArabic': 'ٱلْمُمْتَحَنَة',
      'nameTransliteration': 'Al-Mumtahanah',
      'ayahCount': 13,
      'revelation': 'Medinan',
    },
    {
      'number': 61,
      'nameArabic': 'ٱلصَّفّ',
      'nameTransliteration': 'As-Saff',
      'ayahCount': 14,
      'revelation': 'Medinan',
    },
    {
      'number': 62,
      'nameArabic': 'ٱلْجُمُعَة',
      'nameTransliteration': "Al-Jumu'ah",
      'ayahCount': 11,
      'revelation': 'Medinan',
    },
    {
      'number': 63,
      'nameArabic': 'ٱلْمُنَافِقُون',
      'nameTransliteration': 'Al-Munafiqun',
      'ayahCount': 11,
      'revelation': 'Medinan',
    },
    {
      'number': 64,
      'nameArabic': 'ٱلتَّغَابُن',
      'nameTransliteration': 'At-Taghabun',
      'ayahCount': 18,
      'revelation': 'Medinan',
    },
    {
      'number': 65,
      'nameArabic': 'ٱلطَّلَاق',
      'nameTransliteration': 'At-Talaq',
      'ayahCount': 12,
      'revelation': 'Medinan',
    },
    {
      'number': 66,
      'nameArabic': 'ٱلتَّحْرِيم',
      'nameTransliteration': 'At-Tahrim',
      'ayahCount': 12,
      'revelation': 'Medinan',
    },
    {
      'number': 67,
      'nameArabic': 'ٱلْمُلْك',
      'nameTransliteration': 'Al-Mulk',
      'ayahCount': 30,
      'revelation': 'Meccan',
    },
    {
      'number': 68,
      'nameArabic': 'ٱلْقَلَم',
      'nameTransliteration': 'Al-Qalam',
      'ayahCount': 52,
      'revelation': 'Meccan',
    },
    {
      'number': 69,
      'nameArabic': 'ٱلْحَاقَّة',
      'nameTransliteration': 'Al-Haqqah',
      'ayahCount': 52,
      'revelation': 'Meccan',
    },
    {
      'number': 70,
      'nameArabic': 'ٱلْمَعَارِج',
      'nameTransliteration': "Al-Ma'arij",
      'ayahCount': 44,
      'revelation': 'Meccan',
    },
    {
      'number': 71,
      'nameArabic': 'نُوح',
      'nameTransliteration': 'Nuh',
      'ayahCount': 28,
      'revelation': 'Meccan',
    },
    {
      'number': 72,
      'nameArabic': 'ٱلْجِنّ',
      'nameTransliteration': 'Al-Jinn',
      'ayahCount': 28,
      'revelation': 'Meccan',
    },
    {
      'number': 73,
      'nameArabic': 'ٱلْمُزَّمِّل',
      'nameTransliteration': 'Al-Muzzammil',
      'ayahCount': 20,
      'revelation': 'Meccan',
    },
    {
      'number': 74,
      'nameArabic': 'ٱلْمُدَّثِّر',
      'nameTransliteration': 'Al-Muddaththir',
      'ayahCount': 56,
      'revelation': 'Meccan',
    },
    {
      'number': 75,
      'nameArabic': 'ٱلْقِيَامَة',
      'nameTransliteration': 'Al-Qiyamah',
      'ayahCount': 40,
      'revelation': 'Meccan',
    },
    {
      'number': 76,
      'nameArabic': 'ٱلْإِنْسَان',
      'nameTransliteration': 'Al-Insan',
      'ayahCount': 31,
      'revelation': 'Medinan',
    },
    {
      'number': 77,
      'nameArabic': 'ٱلْمُرْسَلَات',
      'nameTransliteration': 'Al-Mursalat',
      'ayahCount': 50,
      'revelation': 'Meccan',
    },
    {
      'number': 78,
      'nameArabic': 'ٱلنَّبَأ',
      'nameTransliteration': "An-Naba'",
      'ayahCount': 40,
      'revelation': 'Meccan',
    },
    {
      'number': 79,
      'nameArabic': 'ٱلنَّازِعَات',
      'nameTransliteration': "An-Nazi'at",
      'ayahCount': 46,
      'revelation': 'Meccan',
    },
    {
      'number': 80,
      'nameArabic': 'عَبَسَ',
      'nameTransliteration': 'Abasa',
      'ayahCount': 42,
      'revelation': 'Meccan',
    },
    {
      'number': 81,
      'nameArabic': 'ٱلتَّكْوِير',
      'nameTransliteration': 'At-Takwir',
      'ayahCount': 29,
      'revelation': 'Meccan',
    },
    {
      'number': 82,
      'nameArabic': 'ٱلْإِنْفِطَار',
      'nameTransliteration': 'Al-Infitar',
      'ayahCount': 19,
      'revelation': 'Meccan',
    },
    {
      'number': 83,
      'nameArabic': 'ٱلْمُطَفِّفِين',
      'nameTransliteration': 'Al-Mutaffifin',
      'ayahCount': 36,
      'revelation': 'Meccan',
    },
    {
      'number': 84,
      'nameArabic': 'ٱلْإِنْشِقَاق',
      'nameTransliteration': 'Al-Inshiqaq',
      'ayahCount': 25,
      'revelation': 'Meccan',
    },
    {
      'number': 85,
      'nameArabic': 'ٱلْبُرُوج',
      'nameTransliteration': 'Al-Buruj',
      'ayahCount': 22,
      'revelation': 'Meccan',
    },
    {
      'number': 86,
      'nameArabic': 'ٱلطَّارِق',
      'nameTransliteration': 'At-Tariq',
      'ayahCount': 17,
      'revelation': 'Meccan',
    },
    {
      'number': 87,
      'nameArabic': 'ٱلْأَعْلَىٰ',
      'nameTransliteration': "Al-A'la",
      'ayahCount': 19,
      'revelation': 'Meccan',
    },
    {
      'number': 88,
      'nameArabic': 'ٱلْغَاشِيَة',
      'nameTransliteration': 'Al-Ghashiyah',
      'ayahCount': 26,
      'revelation': 'Meccan',
    },
    {
      'number': 89,
      'nameArabic': 'ٱلْفَجْر',
      'nameTransliteration': 'Al-Fajr',
      'ayahCount': 30,
      'revelation': 'Meccan',
    },
    {
      'number': 90,
      'nameArabic': 'ٱلْبَلَد',
      'nameTransliteration': 'Al-Balad',
      'ayahCount': 20,
      'revelation': 'Meccan',
    },
    {
      'number': 91,
      'nameArabic': 'ٱلشَّمْس',
      'nameTransliteration': 'Ash-Shams',
      'ayahCount': 15,
      'revelation': 'Meccan',
    },
    {
      'number': 92,
      'nameArabic': 'ٱللَّيْل',
      'nameTransliteration': 'Al-Layl',
      'ayahCount': 21,
      'revelation': 'Meccan',
    },
    {
      'number': 93,
      'nameArabic': 'ٱلضُّحَىٰ',
      'nameTransliteration': 'Ad-Duha',
      'ayahCount': 11,
      'revelation': 'Meccan',
    },
    {
      'number': 94,
      'nameArabic': 'ٱلشَّرْح',
      'nameTransliteration': 'Ash-Sharh',
      'ayahCount': 8,
      'revelation': 'Meccan',
    },
    {
      'number': 95,
      'nameArabic': 'ٱلتِّين',
      'nameTransliteration': 'At-Tin',
      'ayahCount': 8,
      'revelation': 'Meccan',
    },
    {
      'number': 96,
      'nameArabic': 'ٱلْعَلَق',
      'nameTransliteration': "Al-'Alaq",
      'ayahCount': 19,
      'revelation': 'Meccan',
    },
    {
      'number': 97,
      'nameArabic': 'ٱلْقَدْر',
      'nameTransliteration': 'Al-Qadr',
      'ayahCount': 5,
      'revelation': 'Meccan',
    },
    {
      'number': 98,
      'nameArabic': 'ٱلْبَيِّنَة',
      'nameTransliteration': 'Al-Bayyinah',
      'ayahCount': 8,
      'revelation': 'Medinan',
    },
    {
      'number': 99,
      'nameArabic': 'ٱلزَّلْزَلَة',
      'nameTransliteration': 'Az-Zalzalah',
      'ayahCount': 8,
      'revelation': 'Medinan',
    },
    {
      'number': 100,
      'nameArabic': 'ٱلْعَادِيَات',
      'nameTransliteration': "Al-'Adiyat",
      'ayahCount': 11,
      'revelation': 'Meccan',
    },
    {
      'number': 101,
      'nameArabic': 'ٱلْقَارِعَة',
      'nameTransliteration': "Al-Qari'ah",
      'ayahCount': 11,
      'revelation': 'Meccan',
    },
    {
      'number': 102,
      'nameArabic': 'ٱلتَّكَاثُر',
      'nameTransliteration': 'At-Takathur',
      'ayahCount': 8,
      'revelation': 'Meccan',
    },
    {
      'number': 103,
      'nameArabic': 'ٱلْعَصْر',
      'nameTransliteration': "Al-'Asr",
      'ayahCount': 3,
      'revelation': 'Meccan',
    },
    {
      'number': 104,
      'nameArabic': 'ٱلْهُمَزَة',
      'nameTransliteration': 'Al-Humazah',
      'ayahCount': 9,
      'revelation': 'Meccan',
    },
    {
      'number': 105,
      'nameArabic': 'ٱلْفِيل',
      'nameTransliteration': 'Al-Fil',
      'ayahCount': 5,
      'revelation': 'Meccan',
    },
    {
      'number': 106,
      'nameArabic': 'قُرَيْش',
      'nameTransliteration': 'Quraysh',
      'ayahCount': 4,
      'revelation': 'Meccan',
    },
    {
      'number': 107,
      'nameArabic': 'ٱلْمَاعُون',
      'nameTransliteration': "Al-Ma'un",
      'ayahCount': 7,
      'revelation': 'Meccan',
    },
    {
      'number': 108,
      'nameArabic': 'ٱلْكَوْثَر',
      'nameTransliteration': 'Al-Kawthar',
      'ayahCount': 3,
      'revelation': 'Meccan',
    },
    {
      'number': 109,
      'nameArabic': 'ٱلْكَافِرُون',
      'nameTransliteration': 'Al-Kafirun',
      'ayahCount': 6,
      'revelation': 'Meccan',
    },
    {
      'number': 110,
      'nameArabic': 'ٱلنَّصْر',
      'nameTransliteration': 'An-Nasr',
      'ayahCount': 3,
      'revelation': 'Medinan',
    },
    {
      'number': 111,
      'nameArabic': 'ٱلْمَسَد',
      'nameTransliteration': 'Al-Masad',
      'ayahCount': 5,
      'revelation': 'Meccan',
    },
    {
      'number': 112,
      'nameArabic': 'ٱلْإِخْلَاص',
      'nameTransliteration': 'Al-Ikhlas',
      'ayahCount': 4,
      'revelation': 'Meccan',
    },
    {
      'number': 113,
      'nameArabic': 'ٱلْفَلَق',
      'nameTransliteration': 'Al-Falaq',
      'ayahCount': 5,
      'revelation': 'Meccan',
    },
    {
      'number': 114,
      'nameArabic': 'ٱلنَّاس',
      'nameTransliteration': 'An-Nas',
      'ayahCount': 6,
      'revelation': 'Meccan',
    },
  ];

  // ============================================================
  // STATIC JUZ DATA (30 Juzs)
  // ============================================================
  static const List<Map<String, dynamic>> _juzData = [
    {
      'number': 1,
      'nameEnglish': 'Alif Laam Meem',
      'nameArabic': 'الٓمٓ',
      'verseCount': 148,
    },
    {
      'number': 2,
      'nameEnglish': 'Sayaqool',
      'nameArabic': 'سَيَقُولُ',
      'verseCount': 111,
    },
    {
      'number': 3,
      'nameEnglish': 'Tilkar Rusul',
      'nameArabic': 'تِلْكَ الرُّسُلُ',
      'verseCount': 126,
    },
    {
      'number': 4,
      'nameEnglish': 'Lan Tana Loo',
      'nameArabic': 'لَن تَنَالُوا',
      'verseCount': 131,
    },
    {
      'number': 5,
      'nameEnglish': 'Wal Mohsanat',
      'nameArabic': 'وَالْمُحْصَنَاتُ',
      'verseCount': 124,
    },
    {
      'number': 6,
      'nameEnglish': 'La Yuhibbullah',
      'nameArabic': 'لَا يُحِبُّ اللَّهُ',
      'verseCount': 110,
    },
    {
      'number': 7,
      'nameEnglish': 'Wa Iza Samiu',
      'nameArabic': 'وَإِذَا سَمِعُوا',
      'verseCount': 149,
    },
    {
      'number': 8,
      'nameEnglish': 'Wa Lau Annana',
      'nameArabic': 'وَلَوْ أَنَّنَا',
      'verseCount': 142,
    },
    {
      'number': 9,
      'nameEnglish': 'Qalal Malao',
      'nameArabic': 'قَالَ الْمَلَأُ',
      'verseCount': 159,
    },
    {
      'number': 10,
      'nameEnglish': 'Wa Alamu',
      'nameArabic': 'وَاعْلَمُوا',
      'verseCount': 127,
    },
    {
      'number': 11,
      'nameEnglish': 'Yatazeroon',
      'nameArabic': 'يَعْتَذِرُونَ',
      'verseCount': 151,
    },
    {
      'number': 12,
      'nameEnglish': 'Wa Mamin Daabbah',
      'nameArabic': 'وَمَا مِن دَابَّةٍ',
      'verseCount': 109,
    },
    {
      'number': 13,
      'nameEnglish': 'Wa Ma Ubriyo',
      'nameArabic': 'وَمَا أُبَرِّئُ',
      'verseCount': 154,
    },
    {
      'number': 14,
      'nameEnglish': 'Rubama',
      'nameArabic': 'رُبَمَا',
      'verseCount': 227,
    },
    {
      'number': 15,
      'nameEnglish': 'Subhanallazi',
      'nameArabic': 'سُبْحَانَ الَّذِي',
      'verseCount': 185,
    },
    {
      'number': 16,
      'nameEnglish': 'Qal Alam',
      'nameArabic': 'قَالَ أَلَمْ',
      'verseCount': 269,
    },
    {
      'number': 17,
      'nameEnglish': 'Iqtarabo',
      'nameArabic': 'اقْتَرَبَ',
      'verseCount': 190,
    },
    {
      'number': 18,
      'nameEnglish': 'Qadd Aflaha',
      'nameArabic': 'قَدْ أَفْلَحَ',
      'verseCount': 202,
    },
    {
      'number': 19,
      'nameEnglish': 'Wa Qalallazina',
      'nameArabic': 'وَقَالَ الَّذِينَ',
      'verseCount': 339,
    },
    {
      'number': 20,
      'nameEnglish': 'Amman Khalaq',
      'nameArabic': 'أَمَّنْ خَلَقَ',
      'verseCount': 171,
    },
    {
      'number': 21,
      'nameEnglish': 'Utlu Ma Oohi',
      'nameArabic': 'اتْلُ مَا أُوحِيَ',
      'verseCount': 178,
    },
    {
      'number': 22,
      'nameEnglish': 'Wa Manyaqnut',
      'nameArabic': 'وَمَن يَقْنُتْ',
      'verseCount': 169,
    },
    {
      'number': 23,
      'nameEnglish': 'Wa Mali',
      'nameArabic': 'وَمَا لِيَ',
      'verseCount': 357,
    },
    {
      'number': 24,
      'nameEnglish': 'Faman Azlam',
      'nameArabic': 'فَمَنْ أَظْلَمُ',
      'verseCount': 175,
    },
    {
      'number': 25,
      'nameEnglish': 'Elahe Yuruddo',
      'nameArabic': 'إِلَيْهِ يُرَدُّ',
      'verseCount': 246,
    },
    {
      'number': 26,
      'nameEnglish': 'Ha Meem',
      'nameArabic': 'حٓمٓ',
      'verseCount': 195,
    },
    {
      'number': 27,
      'nameEnglish': 'Qala Fama Khatbukum',
      'nameArabic': 'قَالَ فَمَا خَطْبُكُمْ',
      'verseCount': 399,
    },
    {
      'number': 28,
      'nameEnglish': 'Qadd Sami Allah',
      'nameArabic': 'قَدْ سَمِعَ اللَّهُ',
      'verseCount': 137,
    },
    {
      'number': 29,
      'nameEnglish': 'Tabarakal Lazi',
      'nameArabic': 'تَبَارَكَ الَّذِي',
      'verseCount': 431,
    },
    {
      'number': 30,
      'nameEnglish': 'Amma',
      'nameArabic': 'عَمَّ',
      'verseCount': 564,
    },
  ];
}
