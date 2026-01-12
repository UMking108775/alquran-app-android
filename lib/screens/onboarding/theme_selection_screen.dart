import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/language_provider.dart';
import '../../models/theme_preset.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/shared_prefs.dart';
import '../../widgets/buttons/custom_button.dart';
import '../home/home_screen.dart';

/// Theme selection screen (second onboarding screen)
class ThemeSelectionScreen extends StatefulWidget {
  const ThemeSelectionScreen({Key? key}) : super(key: key);

  @override
  State<ThemeSelectionScreen> createState() => _ThemeSelectionScreenState();
}

class _ThemeSelectionScreenState extends State<ThemeSelectionScreen> {
  String _selectedTheme = 'emerald';

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              // Title
              Center(
                child: Text(
                  languageProvider.getString(AppStrings.selectTheme),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Light themes section
              const Text(
                'Light',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildThemeOption(
                      ThemePreset.emerald,
                      AppColors.emeraldPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildThemeOption(
                      ThemePreset.royalGold,
                      AppColors.goldPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildThemeOption(
                      ThemePreset.desertSand,
                      AppColors.sandPrimary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Dark themes section
              const Text(
                'Dark',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildThemeOption(
                      ThemePreset.nightJade,
                      AppColors.nightJadePrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildThemeOption(
                      ThemePreset.midnight,
                      AppColors.midnightPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildThemeOption(
                      ThemePreset.charcoal,
                      AppColors.charcoalPrimary,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Get Started button
              CustomButton(
                text: languageProvider.getString(AppStrings.getStarted),
                onPressed: _onGetStarted,
                backgroundColor: const Color(0xFF4FD1C5),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeOption(ThemePreset preset, Color color) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isSelected = _selectedTheme == preset.id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTheme = preset.id;
        });
      },
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: 3,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isSelected)
                    const Icon(
                      Icons.check_circle,
                      color: Colors.white,
                      size: 32,
                    ),
                  const SizedBox(height: 4),
                  Text(
                    languageProvider.getString(
                      _getThemeStringMap(preset.nameKey),
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, String> _getThemeStringMap(String key) {
    switch (key) {
      case 'themeEmerald':
        return AppStrings.themeEmerald;
      case 'themeRoyalGold':
        return AppStrings.themeRoyalGold;
      case 'themeDesertSand':
        return AppStrings.themeDesertSand;
      case 'themeNightJade':
        return AppStrings.themeNightJade;
      case 'themeMidnight':
        return AppStrings.themeMidnight;
      case 'themeCharcoal':
        return AppStrings.themeCharcoal;
      default:
        return AppStrings.themeEmerald;
    }
  }

  void _onGetStarted() async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    await themeProvider.setThemePreset(_selectedTheme);
    await SharedPrefsHelper.setFirstLaunchCompleted();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }
}
