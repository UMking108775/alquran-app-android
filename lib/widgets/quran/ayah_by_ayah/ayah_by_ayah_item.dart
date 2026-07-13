import 'package:flutter/material.dart';

/// Single Item for Ayah By Ayah View
class AyahByAyahItem extends StatelessWidget {
  final int surah;
  final int ayah;
  final String arabicText;
  final String translation;
  final dynamic preset;
  final String? tafsir;
  final bool isHighlight;

  const AyahByAyahItem({
    super.key,
    required this.surah,
    required this.ayah,
    required this.arabicText,
    required this.translation,
    required this.preset,
    this.isHighlight = false,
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
    final isTranslationRtl = _isRtl(translation);
    final isTafsirRtl = tafsir != null && _isRtl(tafsir!);

    Widget buildCard(
      Color backgroundColor,
      Color borderColor,
      double borderWidth,
    ) {
      return Container(
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Ayah Number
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
                fontFamily: 'Kitab',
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
                        textAlign: isTafsirRtl
                            ? TextAlign.right
                            : TextAlign.left,
                        textDirection: isTafsirRtl
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 15,
                          color: preset.textSecondary.withValues(alpha: 0.9),
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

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
