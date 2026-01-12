import 'package:flutter/material.dart';
import '../../../models/word_by_word_entity.dart';

/// Single word item with Arabic text and translation
class WordItem extends StatelessWidget {
  final WordByWordEntity word;
  final dynamic preset;

  const WordItem({super.key, required this.word, required this.preset});

  bool _isRtl(String text) {
    if (text.isEmpty) return false;
    final rtlRegex = RegExp(
      r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
    );
    return rtlRegex.hasMatch(text);
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = _isRtl(word.translation);

    return Container(
      margin: const EdgeInsets.all(4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Arabic Text
          Text(
            word.arabicText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Kitab',
              fontSize: 22,
              color: preset.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          // Translation
          Text(
            word.translation,
            textAlign: TextAlign.center,
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
            style: TextStyle(fontSize: 12, color: preset.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Widget for displaying a single ayah in Word-by-Word view
class AyahWordByWordItem extends StatelessWidget {
  final int surah;
  final int ayah;
  final List<WordByWordEntity> words;
  final dynamic preset;

  const AyahWordByWordItem({
    super.key,
    required this.surah,
    required this.ayah,
    required this.words,
    required this.preset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: preset.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: preset.textSecondary.withValues(alpha: 0.1)),
        // Shadow removed for performance
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Header: Ayah Number Only (Buttons moved to footer)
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

          // Words Wrap
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.start,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 12,
              textDirection: TextDirection.rtl,
              children: words
                  .map((word) => WordItem(word: word, preset: preset))
                  .toList(),
            ),
          ),

          // Footer: Options
          const SizedBox(height: 16),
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
