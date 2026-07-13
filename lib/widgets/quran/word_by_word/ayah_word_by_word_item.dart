import 'package:flutter/material.dart';
import '../../../models/word_by_word_entity.dart';

/// Single word item with Arabic text and translation
class WordItem extends StatelessWidget {
  final WordByWordEntity word;
  final dynamic preset;
  final bool showSeparator;

  const WordItem({
    super.key,
    required this.word,
    required this.preset,
    this.showSeparator = true,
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
    final isRtl = _isRtl(word.translation);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      textDirection: TextDirection.rtl,
      children: [
        // Word content wrapped in IntrinsicWidth to bound width
        IntrinsicWidth(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.end, // Right align all children
              children: [
                // Arabic Text
                Text(
                  word.arabicText,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: 'Kitab',
                    fontSize: 22,
                    color: preset.textPrimary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                // Translation - right aligned to match Arabic
                Text(
                  word.translation,
                  textAlign: TextAlign.right,
                  textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
                  style: TextStyle(fontSize: 11, color: preset.textSecondary),
                ),
              ],
            ),
          ),
        ),
        // Vertical separator line
        if (showSeparator)
          Container(
            width: 1,
            height: 55,
            color: preset.textSecondary.withValues(alpha: 0.15),
          ),
      ],
    );
  }
}

/// Widget for displaying a single ayah in Word-by-Word view
class AyahWordByWordItem extends StatelessWidget {
  final int surah;
  final int ayah;
  final List<WordByWordEntity> words;
  final dynamic preset;
  final bool isHighlight;
  final String? fullTranslation;
  final String? tafsir;

  const AyahWordByWordItem({
    super.key,
    required this.surah,
    required this.ayah,
    required this.words,
    required this.preset,
    this.isHighlight = false,
    this.fullTranslation,
    this.tafsir,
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
    Widget buildCard(
      Color backgroundColor,
      Color borderColor,
      double borderWidth,
    ) {
      // Build the full translation from words if not provided
      final translation =
          fullTranslation ?? words.map((w) => w.translation).join(' ');
      final isTranslationRtl = _isRtl(translation);

      return Container(
        margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Ayah Number (no divider below)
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

            const SizedBox(height: 16),

            // Words Wrap - with separators
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.start,
                spacing: 0,
                runSpacing: 12,
                textDirection: TextDirection.rtl,
                children: List.generate(words.length, (index) {
                  final isLast = index == words.length - 1;
                  return WordItem(
                    word: words[index],
                    preset: preset,
                    showSeparator: !isLast, // No separator on last word
                  );
                }),
              ),
            ),

            // Full Translation Section
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: preset.textSecondary.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    translation,
                    textAlign: isTranslationRtl
                        ? TextAlign.right
                        : TextAlign.left,
                    textDirection: isTranslationRtl
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 15,
                      color: preset.textSecondary,
                      height: 1.5,
                    ),
                  ),

                  // Tafsir Section
                  if (tafsir != null && tafsir!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Theme(
                      data: Theme.of(
                        context,
                      ).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        title: Text(
                          'Tafsir (Commentary)',
                          style: TextStyle(
                            color: preset.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: EdgeInsets.zero,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.only(top: 8, bottom: 8),
                            child: Text(
                              tafsir!,
                              textAlign: (tafsir != null && _isRtl(tafsir!))
                                  ? TextAlign.right
                                  : TextAlign.left,
                              textDirection: (tafsir != null && _isRtl(tafsir!))
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              style: TextStyle(
                                fontSize: 15,
                                color: preset.textSecondary.withValues(
                                  alpha: 0.9,
                                ),
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Footer: Options
            const SizedBox(height: 12),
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
                  icon: Icon(
                    Icons.share,
                    size: 20,
                    color: preset.textSecondary,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (isHighlight) {
      // Animate the card's background from highlight color to surface
      return TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 1.0, end: 0.0),
        duration: const Duration(seconds: 3),
        curve: Curves.easeOut,
        builder: (context, value, _) {
          final bgColor = Color.lerp(
            preset.surface,
            preset.primary.withValues(alpha: 0.25),
            value,
          )!;
          final borderColor = Color.lerp(
            preset.textSecondary.withValues(alpha: 0.1),
            preset.primary.withValues(alpha: 0.5),
            value,
          )!;
          return buildCard(bgColor, borderColor, value > 0.3 ? 2 : 1);
        },
      );
    }

    return buildCard(
      preset.surface,
      preset.textSecondary.withValues(alpha: 0.1),
      1,
    );
  }
}
