/// Entity representing a single word in Word-by-Word view
class WordByWordEntity {
  final int surah;
  final int ayah;
  final int wordPosition;
  final String arabicText;
  final String translation;

  const WordByWordEntity({
    required this.surah,
    required this.ayah,
    required this.wordPosition,
    required this.arabicText,
    required this.translation,
  });

  factory WordByWordEntity.fromMap(
    Map<String, dynamic> map,
    String translationKey,
  ) {
    return WordByWordEntity(
      surah: map['sura'] as int,
      ayah: map['ayah'] as int,
      wordPosition: map['word'] as int,
      arabicText: map['ar'] as String? ?? '',
      translation: map[translationKey] as String? ?? '',
    );
  }
}
