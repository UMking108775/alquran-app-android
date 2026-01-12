import 'package:flutter/material.dart';

/// Single Item for Ayah By Ayah View
class AyahByAyahItem extends StatelessWidget {
  final int surah;
  final int ayah;
  final String arabicText;
  final String translation;
  final dynamic preset;

  const AyahByAyahItem({
    super.key,
    required this.surah,
    required this.ayah,
    required this.arabicText,
    required this.translation,
    required this.preset,
  });

  bool _isRtl(String text) {
    if (text.isEmpty) return false;
    final rtlRegex = RegExp(
      r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
    );
    return rtlRegex.hasMatch(text);
  }

  @override
  Widget build(BuildContext context) {
    final isTranslationRtl = _isRtl(translation);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: preset.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: preset.textSecondary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Ayah Number and Options
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: preset.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$surah:$ayah',
                  style: TextStyle(
                    color: preset.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          // Arabic Text
          Text(
            arabicText,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: 'Kitab', // Using custom font for clear Arabic
              fontSize: 26,
              color: preset.textPrimary,
              height: 1.6,
            ),
            textDirection: TextDirection.rtl,
          ),

          const SizedBox(height: 16),

          // Translation
          Text(
            translation,
            textAlign: isTranslationRtl ? TextAlign.right : TextAlign.left,
            textDirection: isTranslationRtl
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: TextStyle(
              fontSize: 16,
              color: preset.textSecondary,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 16),

          // Footer: Options
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(
                  Icons.play_circle_outline,
                  size: 20,
                  color: preset.textSecondary,
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(Icons.copy, size: 20, color: preset.textSecondary),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(Icons.share, size: 20, color: preset.textSecondary),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
