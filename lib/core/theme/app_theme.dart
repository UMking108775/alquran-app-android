import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Theme preset data class with all colors needed
class ThemePresetData {
  final String id;
  final String name;
  final bool isDark;
  final Color primary;
  final Color secondary;
  final Color background;
  final Color backgroundEnd;
  final Color surface;
  final Color cardBg;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;

  const ThemePresetData({
    required this.id,
    required this.name,
    required this.isDark,
    required this.primary,
    required this.secondary,
    required this.background,
    required this.backgroundEnd,
    required this.surface,
    required this.cardBg,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
  });
}

/// Theme configurations for all 6 presets
class AppTheme {
  // Theme preset names
  static const String emerald = 'emerald';
  static const String royalGold = 'royalGold';
  static const String desertSand = 'desertSand';
  static const String nightJade = 'nightJade';
  static const String midnight = 'midnight';
  static const String charcoal = 'charcoal';
  static const String mistyRose = 'mistyRose';
  static const String lavender = 'lavender';
  static const String ocean = 'ocean';
  static const String deepMaroon = 'deepMaroon';
  static const String royalBlue = 'royalBlue';
  static const String deepOlive = 'deepOlive';

  /// All theme presets data
  static final Map<String, ThemePresetData> presets = {
    emerald: const ThemePresetData(
      id: emerald,
      name: 'Emerald',
      isDark: false,
      primary: AppColors.emeraldPrimary,
      secondary: AppColors.emeraldSecondary,
      background: AppColors.emeraldBackground,
      backgroundEnd: AppColors.emeraldBackgroundEnd,
      surface: AppColors.emeraldSurface,
      cardBg: AppColors.emeraldCardBg,
      accent: AppColors.emeraldAccent,
      textPrimary: AppColors.textPrimary,
      textSecondary: AppColors.textSecondary,
    ),
    royalGold: const ThemePresetData(
      id: royalGold,
      name: 'Royal Gold',
      isDark: false,
      primary: AppColors.goldPrimary,
      secondary: AppColors.goldSecondary,
      background: AppColors.goldBackground,
      backgroundEnd: AppColors.goldBackgroundEnd,
      surface: AppColors.goldSurface,
      cardBg: AppColors.goldCardBg,
      accent: AppColors.goldAccent,
      textPrimary: AppColors.textPrimary,
      textSecondary: AppColors.textSecondary,
    ),
    desertSand: const ThemePresetData(
      id: desertSand,
      name: 'Desert Sand',
      isDark: false,
      primary: AppColors.sandPrimary,
      secondary: AppColors.sandSecondary,
      background: AppColors.sandBackground,
      backgroundEnd: AppColors.sandBackgroundEnd,
      surface: AppColors.sandSurface,
      cardBg: AppColors.sandCardBg,
      accent: AppColors.sandAccent,
      textPrimary: AppColors.textPrimary,
      textSecondary: AppColors.textSecondary,
    ),
    nightJade: const ThemePresetData(
      id: nightJade,
      name: 'Night Jade',
      isDark: true,
      primary: AppColors.nightJadePrimary,
      secondary: AppColors.nightJadeSecondary,
      background: AppColors.nightJadeBackground,
      backgroundEnd: AppColors.nightJadeBackgroundEnd,
      surface: AppColors.nightJadeSurface,
      cardBg: AppColors.nightJadeCardBg,
      accent: AppColors.nightJadeAccent,
      textPrimary: AppColors.textDarkPrimary,
      textSecondary: AppColors.textDarkSecondary,
    ),
    midnight: const ThemePresetData(
      id: midnight,
      name: 'Midnight',
      isDark: true,
      primary: AppColors.midnightPrimary,
      secondary: AppColors.midnightSecondary,
      background: AppColors.midnightBackground,
      backgroundEnd: AppColors.midnightBackgroundEnd,
      surface: AppColors.midnightSurface,
      cardBg: AppColors.midnightCardBg,
      accent: AppColors.midnightAccent,
      textPrimary: AppColors.textDarkPrimary,
      textSecondary: AppColors.textDarkSecondary,
    ),
    charcoal: const ThemePresetData(
      id: charcoal,
      name: 'Charcoal',
      isDark: true,
      primary: AppColors.charcoalPrimary,
      secondary: AppColors.charcoalSecondary,
      background: AppColors.charcoalBackground,
      backgroundEnd: AppColors.charcoalBackgroundEnd,
      surface: AppColors.charcoalSurface,
      cardBg: AppColors.charcoalCardBg,
      accent: AppColors.charcoalAccent,
      textPrimary: AppColors.textDarkPrimary,
      textSecondary: AppColors.textDarkSecondary,
    ),
    mistyRose: const ThemePresetData(
      id: mistyRose,
      name: 'Medina Rose',
      isDark: false,
      primary: AppColors.rosePrimary,
      secondary: AppColors.roseSecondary,
      background: AppColors.roseBackground,
      backgroundEnd: AppColors.roseBackgroundEnd,
      surface: AppColors.roseSurface,
      cardBg: AppColors.roseCardBg,
      accent: AppColors.roseAccent,
      textPrimary: AppColors.textPrimary,
      textSecondary: AppColors.textSecondary,
    ),
    lavender: const ThemePresetData(
      id: lavender,
      name: 'Lavender',
      isDark: false,
      primary: AppColors.lavenderPrimary,
      secondary: AppColors.lavenderSecondary,
      background: AppColors.lavenderBackground,
      backgroundEnd: AppColors.lavenderBackgroundEnd,
      surface: AppColors.lavenderSurface,
      cardBg: AppColors.lavenderCardBg,
      accent: AppColors.lavenderAccent,
      textPrimary: AppColors.textPrimary,
      textSecondary: AppColors.textSecondary,
    ),
    ocean: const ThemePresetData(
      id: ocean,
      name: 'Ocean Breeze',
      isDark: false,
      primary: AppColors.oceanPrimary,
      secondary: AppColors.oceanSecondary,
      background: AppColors.oceanBackground,
      backgroundEnd: AppColors.oceanBackgroundEnd,
      surface: AppColors.oceanSurface,
      cardBg: AppColors.oceanCardBg,
      accent: AppColors.oceanAccent,
      textPrimary: AppColors.textPrimary,
      textSecondary: AppColors.textSecondary,
    ),
    deepMaroon: const ThemePresetData(
      id: deepMaroon,
      name: 'Deep Maroon',
      isDark: true,
      primary: AppColors.maroonPrimary,
      secondary: AppColors.maroonSecondary,
      background: AppColors.maroonBackground,
      backgroundEnd: AppColors.maroonBackgroundEnd,
      surface: AppColors.maroonSurface,
      cardBg: AppColors.maroonCardBg,
      accent: AppColors.maroonAccent,
      textPrimary: AppColors.textDarkPrimary,
      textSecondary: AppColors.textDarkSecondary,
    ),
    royalBlue: const ThemePresetData(
      id: royalBlue,
      name: 'Royal Blue',
      isDark: true,
      primary: AppColors.royalBluePrimary,
      secondary: AppColors.royalBlueSecondary,
      background: AppColors.royalBlueBackground,
      backgroundEnd: AppColors.royalBlueBackgroundEnd,
      surface: AppColors.royalBlueSurface,
      cardBg: AppColors.royalBlueCardBg,
      accent: AppColors.royalBlueAccent,
      textPrimary: AppColors.textDarkPrimary,
      textSecondary: AppColors.textDarkSecondary,
    ),
    deepOlive: const ThemePresetData(
      id: deepOlive,
      name: 'Deep Olive',
      isDark: true,
      primary: AppColors.olivePrimary,
      secondary: AppColors.oliveSecondary,
      background: AppColors.oliveBackground,
      backgroundEnd: AppColors.oliveBackgroundEnd,
      surface: AppColors.oliveSurface,
      cardBg: AppColors.oliveCardBg,
      accent: AppColors.oliveAccent,
      textPrimary: AppColors.textDarkPrimary,
      textSecondary: AppColors.textDarkSecondary,
    ),
  };

  /// Get preset data
  static ThemePresetData getPreset(String themePreset) {
    return presets[themePreset] ?? presets[emerald]!;
  }

  /// Get ThemeData for a specific preset
  static ThemeData getTheme(String themePreset) {
    final preset = getPreset(themePreset);

    return ThemeData(
      useMaterial3: true,
      brightness: preset.isDark ? Brightness.dark : Brightness.light,
      primaryColor: preset.primary,
      scaffoldBackgroundColor: preset.background,
      colorScheme: preset.isDark
          ? ColorScheme.dark(
              primary: preset.primary,
              secondary: preset.accent,
              surface: preset.surface,
              error: AppColors.error,
            )
          : ColorScheme.light(
              primary: preset.primary,
              secondary: preset.accent,
              surface: preset.surface,
              error: AppColors.error,
            ),
      textTheme: _getTextTheme(preset.isDark),
      appBarTheme: AppBarTheme(
        backgroundColor: preset.background,
        elevation: 0,
        iconTheme: IconThemeData(color: preset.textPrimary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: preset.primary,
        selectedItemColor: preset.surface,
        unselectedItemColor: preset.textSecondary,
        type: BottomNavigationBarType.fixed,
      ),
      cardTheme: CardThemeData(
        color: preset.cardBg,
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
  }

  /// Check if theme is dark
  static bool isDark(String themePreset) {
    return getPreset(themePreset).isDark;
  }

  // Get text theme based on brightness
  static TextTheme _getTextTheme(bool isDark) {
    final Color textColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.textPrimary;
    final Color secondaryColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textSecondary;

    return TextTheme(
      displayLarge: AppTextStyles.englishHeader.copyWith(color: textColor),
      displayMedium: AppTextStyles.englishSubheader.copyWith(color: textColor),
      bodyLarge: AppTextStyles.englishBody.copyWith(color: textColor),
      bodyMedium: AppTextStyles.englishBodySmall.copyWith(color: textColor),
      labelLarge: AppTextStyles.englishCaption.copyWith(color: secondaryColor),
    );
  }
}
