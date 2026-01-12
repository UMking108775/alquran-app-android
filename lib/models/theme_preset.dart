/// Model for theme preset configuration
class ThemePreset {
  final String id;
  final String nameKey;
  final bool isDark;

  const ThemePreset({
    required this.id,
    required this.nameKey,
    required this.isDark,
  });

  static const ThemePreset emerald = ThemePreset(
    id: 'emerald',
    nameKey: 'themeEmerald',
    isDark: false,
  );

  static const ThemePreset royalGold = ThemePreset(
    id: 'royalGold',
    nameKey: 'themeRoyalGold',
    isDark: false,
  );

  static const ThemePreset desertSand = ThemePreset(
    id: 'desertSand',
    nameKey: 'themeDesertSand',
    isDark: false,
  );

  static const ThemePreset nightJade = ThemePreset(
    id: 'nightJade',
    nameKey: 'themeNightJade',
    isDark: true,
  );

  static const ThemePreset midnight = ThemePreset(
    id: 'midnight',
    nameKey: 'themeMidnight',
    isDark: true,
  );

  static const ThemePreset charcoal = ThemePreset(
    id: 'charcoal',
    nameKey: 'themeCharcoal',
    isDark: true,
  );

  static const List<ThemePreset> allPresets = [
    emerald,
    royalGold,
    desertSand,
    nightJade,
    midnight,
    charcoal,
  ];

  static ThemePreset? fromId(String id) {
    try {
      return allPresets.firstWhere((preset) => preset.id == id);
    } catch (e) {
      return null;
    }
  }
}
