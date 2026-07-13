import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/quran_navigation_models.dart';
import '../../providers/theme_provider.dart';

/// Surah card with theme support - uses SurahInfo from QuranMetadataService
class SurahCard extends StatelessWidget {
  final SurahInfo surah;
  final VoidCallback onTap;

  const SurahCard({super.key, required this.surah, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final preset = themeProvider.currentPreset;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: preset.cardBg,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Title and verse count
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surah.nameTransliteration,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: preset.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Verses ${surah.ayahCount}',
                      style: TextStyle(
                        fontSize: 13,
                        color: preset.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Arabic name image
              SizedBox(
                width: 80,
                height: 35,
                child: Image.asset(
                  surah.imagePath,
                  fit: BoxFit.contain,
                  color: preset.primary,
                  errorBuilder: (context, error, stackTrace) {
                    return Text(
                      surah.nameArabic,
                      style: TextStyle(
                        fontFamily: 'Kitab',
                        fontSize: 16,
                        color: preset.primary,
                      ),
                      textAlign: TextAlign.center,
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Number
              Text(
                surah.number.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: preset.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
