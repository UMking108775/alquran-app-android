/// Translation source - offline bundled or downloaded from API
enum TranslationSource {
  bundled, // Bundled with app in assets
  downloaded, // Downloaded from API
  online, // Available online (not yet downloaded)
}

/// Translation model
class QuranTranslation {
  final String identifier;
  final String name;
  final String englishName;
  final String language;
  final String languageName;
  final TranslationSource source;
  final String? filePath; // For offline translations

  const QuranTranslation({
    required this.identifier,
    required this.name,
    required this.englishName,
    required this.language,
    required this.languageName,
    required this.source,
    this.filePath,
  });

  factory QuranTranslation.fromJson(Map<String, dynamic> json) {
    String langCode = json['language'] ?? '';
    return QuranTranslation(
      identifier: json['identifier'] ?? '',
      name: json['name'] ?? '',
      englishName: json['englishName'] ?? '',
      language: langCode,
      languageName: _getLanguageName(langCode),
      source: TranslationSource.online,
    );
  }

  static String _getLanguageName(String code) {
    switch (code.toLowerCase()) {
      case 'en':
        return 'English';
      case 'ur':
        return 'Urdu';
      case 'bn':
        return 'Bengali';
      case 'id':
        return 'Indonesian';
      case 'ru':
        return 'Russian';
      case 'tr':
        return 'Turkish';
      case 'fr':
        return 'French';
      case 'es':
        return 'Spanish';
      case 'de':
        return 'German';
      case 'it':
        return 'Italian';
      case 'zh':
        return 'Chinese';
      case 'fa':
        return 'Persian';
      case 'ar':
        return 'Arabic';
      case 'hi':
        return 'Hindi';
      case 'ms':
        return 'Malay';
      case 'ps':
        return 'Pashto';
      case 'ku':
        return 'Kurdish';
      case 'nl':
        return 'Dutch';
      default:
        return code;
    }
  }

  factory QuranTranslation.fromApiJson(Map<String, dynamic> json) =>
      QuranTranslation.fromJson(json);

  /// Bundled offline translations
  static const List<QuranTranslation> bundledTranslations = [
    QuranTranslation(
      identifier: 'ur.junagarhi',
      name: 'محمد جوناگڑھی',
      englishName: 'Muhammad Junagarhi',
      language: 'ur',
      languageName: 'Urdu',
      source: TranslationSource.bundled,
      filePath: 'assets/translations/ur.junagarhi.xml',
    ),
    QuranTranslation(
      identifier: 'en.ahmedali',
      name: 'Ahmed Ali',
      englishName: 'Ahmed Ali',
      language: 'en',
      languageName: 'English',
      source: TranslationSource.bundled,
      filePath: 'assets/translations/eng-ahmedali.json',
    ),
    QuranTranslation(
      identifier: 'ps.abdulwali',
      name: 'عبدالولي',
      englishName: 'Abdul Wali Khan',
      language: 'ps',
      languageName: 'Pashto',
      source: TranslationSource.bundled,
      filePath: 'assets/translations/ps.abdulwali.xml',
    ),
  ];

  /// Word by word translations (from words.db)
  static const List<QuranTranslation> wordByWordTranslations = [
    QuranTranslation(
      identifier: 'wbw_urdu',
      name: 'اردو',
      englishName: 'Urdu',
      language: 'ur',
      languageName: 'Urdu',
      source: TranslationSource.bundled,
    ),
    QuranTranslation(
      identifier: 'wbw_english',
      name: 'English',
      englishName: 'English',
      language: 'en',
      languageName: 'English',
      source: TranslationSource.bundled,
    ),
    QuranTranslation(
      identifier: 'wbw_bangla',
      name: 'বাংলা',
      englishName: 'Bangla',
      language: 'bn',
      languageName: 'Bangla',
      source: TranslationSource.bundled,
    ),
    QuranTranslation(
      identifier: 'wbw_indonesian',
      name: 'Indonesia',
      englishName: 'Indonesian',
      language: 'id',
      languageName: 'Indonesian',
      source: TranslationSource.bundled,
    ),
  ];
}
