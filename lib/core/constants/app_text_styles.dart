import 'package:flutter/material.dart';

/// Text styles for the app using custom Arabic fonts
class AppTextStyles {
  // Arabic Headers (Bold)
  static const TextStyle arabicHeader = TextStyle(
    fontFamily: 'BahijBadrBold',
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.5,
  );

  static const TextStyle arabicSubheader = TextStyle(
    fontFamily: 'BahijBadrBold',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.5,
  );

  // Arabic Body (Light)
  static const TextStyle arabicBody = TextStyle(
    fontFamily: 'BahijBadrLight',
    fontSize: 16,
    fontWeight: FontWeight.w300,
    height: 1.8,
  );

  static const TextStyle arabicBodySmall = TextStyle(
    fontFamily: 'BahijBadrLight',
    fontSize: 14,
    fontWeight: FontWeight.w300,
    height: 1.6,
  );

  // Quran Text
  static const TextStyle quranTextKitab = TextStyle(
    fontFamily: 'Kitab',
    fontSize: 22,
    height: 2.0,
  );

  static const TextStyle quranTextNoore = TextStyle(
    fontFamily: 'NooreHuda',
    fontSize: 24,
    height: 2.0,
  );

  // English Text
  static const TextStyle englishHeader = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
  );

  static const TextStyle englishSubheader = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  static const TextStyle englishBody = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.2,
  );

  static const TextStyle englishBodySmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.2,
  );

  static const TextStyle englishCaption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
  );
}
