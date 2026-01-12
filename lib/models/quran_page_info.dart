/// Model class representing an ayah's bounding box on a Quran page
class AyahGlyph {
  final int glyphId;
  final int pageNumber;
  final int lineNumber;
  final int suraNumber;
  final int ayahNumber;
  final int position;
  final int minX;
  final int maxX;
  final int minY;
  final int maxY;

  const AyahGlyph({
    required this.glyphId,
    required this.pageNumber,
    required this.lineNumber,
    required this.suraNumber,
    required this.ayahNumber,
    required this.position,
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
  });

  factory AyahGlyph.fromMap(Map<String, dynamic> map) {
    return AyahGlyph(
      glyphId: map['glyph_id'] as int,
      pageNumber: map['page_number'] as int,
      lineNumber: map['line_number'] as int,
      suraNumber: map['sura_number'] as int,
      ayahNumber: map['ayah_number'] as int,
      position: map['position'] as int,
      minX: map['min_x'] as int,
      maxX: map['max_x'] as int,
      minY: map['min_y'] as int,
      maxY: map['max_y'] as int,
    );
  }

  /// Check if a point (in image coordinates) is within this glyph's bounds
  bool containsPoint(double x, double y) {
    return x >= minX && x <= maxX && y >= minY && y <= maxY;
  }

  /// Get width of the glyph
  int get width => maxX - minX;

  /// Get height of the glyph
  int get height => maxY - minY;

  @override
  String toString() {
    return 'AyahGlyph(surah: $suraNumber, ayah: $ayahNumber, page: $pageNumber, line: $lineNumber)';
  }
}

/// Model class for storing Arabic text of an ayah
class AyahText {
  final int sura;
  final int ayah;
  final String text;

  const AyahText({required this.sura, required this.ayah, required this.text});

  factory AyahText.fromMap(Map<String, dynamic> map) {
    return AyahText(
      sura: map['sura'] as int,
      ayah: map['ayah'] as int,
      text: map['text'] as String,
    );
  }

  @override
  String toString() => 'AyahText(sura: $sura, ayah: $ayah)';
}

/// Model class containing all data for a Quran page
class QuranPageData {
  final int pageNumber;
  final List<AyahGlyph> glyphs;

  /// Image dimensions for the page
  /// Pages 1-2: 1014x1628
  /// Pages 3+: 1352x2170
  final int imageWidth;
  final int imageHeight;

  const QuranPageData({
    required this.pageNumber,
    required this.glyphs,
    required this.imageWidth,
    required this.imageHeight,
  });

  /// Get the original image dimensions based on page number
  static ({int width, int height}) getImageDimensions(int pageNumber) {
    if (pageNumber <= 2) {
      return (width: 1014, height: 1628);
    }
    return (width: 1352, height: 2170);
  }

  /// Get all unique surahs on this page
  Set<int> get surahs => glyphs.map((g) => g.suraNumber).toSet();

  /// Get all unique ayahs for a specific surah on this page
  List<int> ayahsForSurah(int surahNumber) {
    return glyphs
        .where((g) => g.suraNumber == surahNumber)
        .map((g) => g.ayahNumber)
        .toSet()
        .toList()
      ..sort();
  }

  /// Find the ayah at a given point (in image coordinates)
  AyahGlyph? findAyahAtPoint(double x, double y) {
    for (final glyph in glyphs) {
      if (glyph.containsPoint(x, y)) {
        return glyph;
      }
    }
    return null;
  }

  /// Get all glyphs for a specific surah and ayah
  List<AyahGlyph> getGlyphsForAyah(int surahNumber, int ayahNumber) {
    return glyphs
        .where((g) => g.suraNumber == surahNumber && g.ayahNumber == ayahNumber)
        .toList();
  }
}
