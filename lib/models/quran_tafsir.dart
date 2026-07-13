/// Tafsir source - online, downloaded, or bundled
enum TafsirSource {
  bundled, // Bundled with app (future use)
  downloaded, // Downloaded from API
  online, // Available online (not yet downloaded)
}

/// Tafsir model representing a Quranic commentary
class QuranTafsir {
  final int id;
  final String slug; // Unique identifier (e.g., "en-tafisr-ibn-kathir")
  final String name;
  final String authorName;
  final String language;
  final String languageName;
  final TafsirSource source;

  const QuranTafsir({
    required this.id,
    required this.slug,
    required this.name,
    required this.authorName,
    required this.language,
    required this.languageName,
    required this.source,
  });

  /// Create from Quran.com API response
  /// Create from Quran.com API response
  factory QuranTafsir.fromJson(Map<String, dynamic> json) {
    String langName = json['language_name'] ?? '';
    // If it looks like a code (2 chars), map it
    if (langName.length <= 3) {
      langName = _getLanguageName(langName);
    }

    return QuranTafsir(
      id: json['id'] ?? 0,
      slug: json['slug'] ?? '',
      name: json['name'] ?? '',
      authorName: json['author_name'] ?? json['translated_name']?['name'] ?? '',
      language: json['language_name'] ?? '',
      languageName: langName,
      source: TafsirSource.online,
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
        return _capitalize(code);
    }
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  /// Create a copy with different source
  QuranTafsir copyWith({TafsirSource? source}) {
    return QuranTafsir(
      id: id,
      slug: slug,
      name: name,
      authorName: authorName,
      language: language,
      languageName: languageName,
      source: source ?? this.source,
    );
  }

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'name': name,
      'author_name': authorName,
      'language': language,
      'language_name': languageName,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuranTafsir && other.slug == slug;
  }

  @override
  int get hashCode => slug.hashCode;
}
