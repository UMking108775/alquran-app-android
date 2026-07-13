/// Quran view modes
enum QuranViewMode { pageView, wordByWord, ayahByAyah }

/// Quran script types with their configurations
enum QuranScriptType { mushafMadani, mushafClassic, mushafTajweed, indopak }

/// Extension to provide script configurations
extension QuranScriptTypeExtension on QuranScriptType {
  String get displayName {
    switch (this) {
      case QuranScriptType.mushafMadani:
        return 'Mushaf Madani';
      case QuranScriptType.mushafClassic:
        return 'Mushaf Classic';
      case QuranScriptType.mushafTajweed:
        return 'Mushaf Tajweed';
      case QuranScriptType.indopak:
        return 'Indopak Script';
    }
  }

  String get previewImagePath {
    switch (this) {
      case QuranScriptType.mushafMadani:
        return 'assets/quran_script_type/mushaf_madani_script.png';
      case QuranScriptType.mushafClassic:
        return 'assets/quran_script_type/mushaf_classic_script.png';
      case QuranScriptType.mushafTajweed:
        return 'assets/quran_script_type/mushaf_tajweed_script.png';
      case QuranScriptType.indopak:
        return 'assets/quran_script_type/indopak_script.png';
    }
  }

  String get pagesFolder {
    switch (this) {
      case QuranScriptType.mushafMadani:
        return 'assets/quran_scripts/mushaf madani script/pages';
      case QuranScriptType.mushafClassic:
        return 'assets/quran_scripts/mushaf classic script/pages';
      case QuranScriptType.mushafTajweed:
        return 'assets/quran_scripts/mushaf tajweed script/pages';
      case QuranScriptType.indopak:
        return 'assets/quran_scripts/indopak script/pages';
    }
  }

  String get databasePath {
    switch (this) {
      case QuranScriptType.mushafMadani:
        return 'assets/quran_scripts/mushaf madani script/databases/ayahinfo_1352.db';
      case QuranScriptType.mushafClassic:
        return 'assets/quran_scripts/mushaf classic script/databases/ayahinfo_1260.db';
      case QuranScriptType.mushafTajweed:
        return 'assets/quran_scripts/mushaf tajweed script/databases/ayahinfo_1280.db';
      case QuranScriptType.indopak:
        return 'assets/quran_scripts/indopak script/databases/ayahinfo_1152.db';
    }
  }

  String get databaseName {
    switch (this) {
      case QuranScriptType.mushafMadani:
        return 'ayahinfo_1352.db';
      case QuranScriptType.mushafClassic:
        return 'ayahinfo_1260.db';
      case QuranScriptType.mushafTajweed:
        return 'ayahinfo_1280.db';
      case QuranScriptType.indopak:
        return 'ayahinfo_1152.db';
    }
  }

  /// Download size in MB
  double get downloadSizeMB {
    switch (this) {
      case QuranScriptType.mushafMadani:
        return 123.49;
      case QuranScriptType.mushafClassic:
        return 76.27;
      case QuranScriptType.mushafTajweed:
        return 85.0;
      case QuranScriptType.indopak:
        return 121.13;
    }
  }

  /// R2 file name (URL encoded)
  String get r2FileName {
    switch (this) {
      case QuranScriptType.mushafMadani:
        return 'mushaf%20madani%20script.zip';
      case QuranScriptType.mushafClassic:
        return 'mushaf%20classic%20script.zip';
      case QuranScriptType.mushafTajweed:
        return 'mushaf%20tajweed%20script.zip';
      case QuranScriptType.indopak:
        return 'indopak%20script.zip';
    }
  }

  /// Local folder name for downloaded script
  String get localFolderName {
    switch (this) {
      case QuranScriptType.mushafMadani:
        return 'mushaf_madani_script';
      case QuranScriptType.mushafClassic:
        return 'mushaf_classic_script';
      case QuranScriptType.mushafTajweed:
        return 'mushaf_tajweed_script';
      case QuranScriptType.indopak:
        return 'indopak_script';
    }
  }

  /// Image width for coordinate scaling
  int get imageWidth {
    switch (this) {
      case QuranScriptType.mushafMadani:
        return 1352;
      case QuranScriptType.mushafClassic:
        return 1260;
      case QuranScriptType.mushafTajweed:
        return 1340;
      case QuranScriptType.indopak:
        return 1152;
    }
  }

  /// Image height for coordinate scaling
  int get imageHeight {
    switch (this) {
      case QuranScriptType.mushafMadani:
        return 2170;
      case QuranScriptType.mushafClassic:
        return 2038;
      case QuranScriptType.mushafTajweed:
        return 1890;
      case QuranScriptType.indopak:
        return 2048;
    }
  }

  /// First 2 pages have different dimensions (only for Mushaf Madani)
  int getImageWidth(int pageNumber) {
    if (this == QuranScriptType.mushafMadani && pageNumber <= 2) {
      return 1014;
    }
    return imageWidth;
  }

  int getImageHeight(int pageNumber) {
    if (this == QuranScriptType.mushafMadani && pageNumber <= 2) {
      return 1628;
    }
    return imageHeight;
  }

  /// Total pages in this script
  int get totalPages {
    switch (this) {
      case QuranScriptType.indopak:
        return 611;
      default:
        return 604;
    }
  }

  /// Para to page mapping (different for IndoPak)
  int getPageForPara(int paraNumber) {
    if (paraNumber < 1 || paraNumber > 30) return 1;

    if (this == QuranScriptType.indopak) {
      // IndoPak has 611 pages, slightly different mapping
      const paraPages = [
        1,
        22,
        43,
        63,
        83,
        103,
        123,
        144,
        164,
        185,
        206,
        227,
        247,
        268,
        288,
        309,
        329,
        350,
        370,
        391,
        411,
        432,
        452,
        472,
        493,
        513,
        534,
        554,
        575,
        595,
      ];
      return paraPages[paraNumber - 1];
    } else {
      // Standard 604-page Mushaf
      const paraPages = [
        1,
        22,
        42,
        62,
        82,
        102,
        121,
        142,
        162,
        182,
        201,
        222,
        242,
        262,
        282,
        302,
        322,
        342,
        362,
        382,
        402,
        422,
        442,
        462,
        482,
        502,
        522,
        542,
        562,
        582,
      ];
      return paraPages[paraNumber - 1];
    }
  }
}
