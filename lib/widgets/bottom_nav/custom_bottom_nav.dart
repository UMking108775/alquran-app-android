import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../core/theme/app_theme.dart';

import '../../providers/language_provider.dart';
import '../../core/constants/app_strings.dart';

/// Custom bottom navigation bar - respects theme colors and language
class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final preset = themeProvider.currentPreset;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [preset.background, preset.backgroundEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                icon: 'assets/icons/Home.png',
                label: languageProvider.getString(AppStrings.home),
                preset: preset,
              ),
              _buildNavItem(
                index: 1,
                icon: 'assets/icons/plainer.png',
                label: languageProvider.getString(AppStrings.planner),
                preset: preset,
              ),
              _buildNavItem(
                index: 2,
                icon: 'assets/icons/tools.png',
                label: languageProvider.getString(AppStrings.tools),
                preset: preset,
              ),
              _buildNavItem(
                index: 3,
                icon: 'assets/icons/settings.png',
                label: languageProvider.getString(AppStrings.settings),
                preset: preset,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String icon,
    required String label,
    required ThemePresetData preset,
  }) {
    final isSelected = currentIndex == index;
    // Colors adapt to theme
    final selectedColor = preset.primary;
    final unselectedColor = preset.textSecondary;

    return InkWell(
      onTap: () => onTap(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            icon,
            width: 24,
            height: 24,
            color: isSelected ? selectedColor : unselectedColor,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                _getIconFallback(index),
                size: 24,
                color: isSelected ? selectedColor : unselectedColor,
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? selectedColor : unselectedColor,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconFallback(int index) {
    switch (index) {
      case 0:
        return Icons.home;
      case 1:
        return Icons.calendar_today;
      case 2:
        return Icons.build;
      case 3:
        return Icons.settings;
      default:
        return Icons.circle;
    }
  }
}
