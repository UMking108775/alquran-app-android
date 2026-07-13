/// Lightweight navigation models for Quran metadata
/// These are used by QuranMetadataService for centralized navigation

/// Surah information for navigation
class SurahInfo {
  final int number;
  final String nameArabic;
  final String nameTransliteration;
  final int ayahCount;
  final String revelation; // 'Meccan' or 'Medinan'
  final int startPage; // First page where this surah appears

  const SurahInfo({
    required this.number,
    required this.nameArabic,
    required this.nameTransliteration,
    required this.ayahCount,
    required this.revelation,
    required this.startPage,
  });

  /// Get image path for surah Arabic name
  String get imagePath => 'assets/icons/surah_para_images/sname_$number.webp';
}

/// Juz/Para information for navigation
class JuzInfo {
  final int number;
  final String nameEnglish;
  final String nameArabic;
  final int startSurah;
  final int startAyah;
  final int startPage;
  final int verseCount;

  const JuzInfo({
    required this.number,
    required this.nameEnglish,
    required this.nameArabic,
    required this.startSurah,
    required this.startAyah,
    required this.startPage,
    required this.verseCount,
  });

  /// Get image path for para Arabic name
  String get imagePath => 'assets/icons/surah_para_images/para_$number.png';
}

/// Summary data for Jump-to navigation UI (like the dropdown)
class SurahSummary {
  final int number;
  final String name;
  final int totalAyahs;
  final int startPage;

  const SurahSummary({
    required this.number,
    required this.name,
    required this.totalAyahs,
    required this.startPage,
  });
}
