import 'package:flutter/material.dart';

/// Para model for Juz/Para data
class Para {
  final int number;
  final String nameEnglish;
  final String nameArabic;
  final int verseCount;

  const Para({
    required this.number,
    required this.nameEnglish,
    required this.nameArabic,
    required this.verseCount,
  });

  /// Get image path for para Arabic name
  String get imagePath => 'assets/icons/surah_para_images/para_$number.png';

  static const List<Para> allParas = [
    Para(
      number: 1,
      nameEnglish: 'Alif Laam Meem',
      nameArabic: 'الٓمٓ',
      verseCount: 148,
    ),
    Para(
      number: 2,
      nameEnglish: 'Sayaqool',
      nameArabic: 'سَيَقُولُ',
      verseCount: 111,
    ),
    Para(
      number: 3,
      nameEnglish: 'Tilkar Rusul',
      nameArabic: 'تِلْكَ الرُّسُلُ',
      verseCount: 126,
    ),
    Para(
      number: 4,
      nameEnglish: 'Lan Tana Loo',
      nameArabic: 'لَن تَنَالُوا',
      verseCount: 131,
    ),
    Para(
      number: 5,
      nameEnglish: 'Wal Mohsanat',
      nameArabic: 'وَالْمُحْصَنَاتُ',
      verseCount: 124,
    ),
    Para(
      number: 6,
      nameEnglish: 'La Yuhibbullah',
      nameArabic: 'لَا يُحِبُّ اللَّهُ',
      verseCount: 110,
    ),
    Para(
      number: 7,
      nameEnglish: 'Wa Iza Samiu',
      nameArabic: 'وَإِذَا سَمِعُوا',
      verseCount: 149,
    ),
    Para(
      number: 8,
      nameEnglish: 'Wa Lau Annana',
      nameArabic: 'وَلَوْ أَنَّنَا',
      verseCount: 142,
    ),
    Para(
      number: 9,
      nameEnglish: 'Qalal Malao',
      nameArabic: 'قَالَ الْمَلَأُ',
      verseCount: 159,
    ),
    Para(
      number: 10,
      nameEnglish: 'Wa Alamu',
      nameArabic: 'وَاعْلَمُوا',
      verseCount: 127,
    ),
    Para(
      number: 11,
      nameEnglish: 'Yatazeroon',
      nameArabic: 'يَعْتَذِرُونَ',
      verseCount: 151,
    ),
    Para(
      number: 12,
      nameEnglish: 'Wa Mamin Daabbah',
      nameArabic: 'وَمَا مِن دَابَّةٍ',
      verseCount: 109,
    ),
    Para(
      number: 13,
      nameEnglish: 'Wa Ma Ubriyo',
      nameArabic: 'وَمَا أُبَرِّئُ',
      verseCount: 154,
    ),
    Para(
      number: 14,
      nameEnglish: 'Rubama',
      nameArabic: 'رُبَمَا',
      verseCount: 227,
    ),
    Para(
      number: 15,
      nameEnglish: 'Subhanallazi',
      nameArabic: 'سُبْحَانَ الَّذِي',
      verseCount: 185,
    ),
    Para(
      number: 16,
      nameEnglish: 'Qal Alam',
      nameArabic: 'قَالَ أَلَمْ',
      verseCount: 269,
    ),
    Para(
      number: 17,
      nameEnglish: 'Iqtarabo',
      nameArabic: 'اقْتَرَبَ',
      verseCount: 190,
    ),
    Para(
      number: 18,
      nameEnglish: 'Qadd Aflaha',
      nameArabic: 'قَدْ أَفْلَحَ',
      verseCount: 202,
    ),
    Para(
      number: 19,
      nameEnglish: 'Wa Qalallazina',
      nameArabic: 'وَقَالَ الَّذِينَ',
      verseCount: 339,
    ),
    Para(
      number: 20,
      nameEnglish: 'Amman Khalaq',
      nameArabic: 'أَمَّنْ خَلَقَ',
      verseCount: 171,
    ),
    Para(
      number: 21,
      nameEnglish: 'Utlu Ma Oohi',
      nameArabic: 'اتْلُ مَا أُوحِيَ',
      verseCount: 178,
    ),
    Para(
      number: 22,
      nameEnglish: 'Wa Manyaqnut',
      nameArabic: 'وَمَن يَقْنُتْ',
      verseCount: 169,
    ),
    Para(
      number: 23,
      nameEnglish: 'Wa Mali',
      nameArabic: 'وَمَا لِيَ',
      verseCount: 357,
    ),
    Para(
      number: 24,
      nameEnglish: 'Faman Azlam',
      nameArabic: 'فَمَنْ أَظْلَمُ',
      verseCount: 175,
    ),
    Para(
      number: 25,
      nameEnglish: 'Elahe Yuruddo',
      nameArabic: 'إِلَيْهِ يُرَدُّ',
      verseCount: 246,
    ),
    Para(
      number: 26,
      nameEnglish: 'Ha Meem',
      nameArabic: 'حٓمٓ',
      verseCount: 195,
    ),
    Para(
      number: 27,
      nameEnglish: 'Qala Fama Khatbukum',
      nameArabic: 'قَالَ فَمَا خَطْبُكُمْ',
      verseCount: 399,
    ),
    Para(
      number: 28,
      nameEnglish: 'Qadd Sami Allah',
      nameArabic: 'قَدْ سَمِعَ اللَّهُ',
      verseCount: 137,
    ),
    Para(
      number: 29,
      nameEnglish: 'Tabarakal Lazi',
      nameArabic: 'تَبَارَكَ الَّذِي',
      verseCount: 431,
    ),
    Para(number: 30, nameEnglish: 'Amma', nameArabic: 'عَمَّ', verseCount: 564),
  ];
}
