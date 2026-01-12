import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../core/constants/app_colors.dart';

/// Hero section component - full width with rounded bottom corners
/// Respects current theme colors
class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final preset = themeProvider.currentPreset;

    return Container(
      width: double.infinity,
      height: 300,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [preset.background, preset.backgroundEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none, // Allow children to overflow
        children: [
          // Left side - Prayer info
          Positioned(
            left: 20,
            top: 75,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Now',
                  style: TextStyle(
                    color: preset.textPrimary.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
                Text(
                  'SUNRISE',
                  style: TextStyle(
                    color: preset.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Upcoming',
                  style: TextStyle(
                    color: preset.textPrimary.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
                Text(
                  'DUHUR',
                  style: TextStyle(
                    color: preset.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '12:21 pm',
                  style: TextStyle(
                    color: preset.textPrimary.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Center - Man reading Quran
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/herosection_man_icon.svg',
                height: 130,
                fit: BoxFit.contain,
                placeholderBuilder: (context) => const SizedBox(),
              ),
            ),
          ),

          // Right side - Weather/Date
          Positioned(
            right: 20,
            top: 75,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '30',
                      style: TextStyle(
                        color: preset.textPrimary,
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 2, bottom: 4),
                      child: Icon(
                        Icons.wb_sunny,
                        color: AppColors.warning,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Rajab, 1443',
                  style: TextStyle(
                    color: preset.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Wed 22-02-2022',
                  style: TextStyle(
                    color: preset.textPrimary.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
