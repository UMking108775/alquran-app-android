import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/language_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/app_bar/custom_app_bar.dart';
import '../../widgets/drawer/app_drawer.dart';

/// Settings screen with properties matching Home Screen layout
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarBackground = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final shouldShow = _scrollController.offset > 50;
    if (shouldShow != _showAppBarBackground) {
      setState(() => _showAppBarBackground = shouldShow);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final preset = themeProvider.currentPreset;

    return Scaffold(
      backgroundColor: preset.background,
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        preset: preset,
        isHome: true,
        showBackground: _showAppBarBackground,
        onMenuTap: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => const AppDrawer()));
        },
      ),
      body: Stack(
        children: [
          // Background Gradient (Fixed)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [preset.background, preset.backgroundEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // Scrollable Content
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                // Hero Spacer (Transparent area for AppBar and gradient header)
                const SizedBox(height: 80),

                // Body with curved top
                Container(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height > 100
                        ? MediaQuery.of(context).size.height - 100
                        : 0,
                  ),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: preset.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),

                      // Language Section
                      _buildLanguageSection(languageProvider, preset),

                      const SizedBox(height: 20),

                      // Appearance Section
                      _buildAppearanceSection(
                        themeProvider,
                        languageProvider,
                        preset,
                      ),

                      const SizedBox(height: 100), // Bottom padding for content
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSection(
    LanguageProvider languageProvider,
    ThemePresetData preset,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: preset.cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: preset.secondary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.language, size: 20, color: preset.primary),
              ),
              const SizedBox(width: 12),
              Text(
                languageProvider.getString(AppStrings.language),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: preset.textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: preset.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: preset.textSecondary.withValues(alpha: 0.2),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: languageProvider.currentLanguage,
                isExpanded: true,
                icon: Icon(Icons.arrow_drop_down_circle, color: preset.primary),
                dropdownColor: preset.cardBg,
                items: [
                  _buildDropdownItem(
                    AppStrings.english,
                    'English',
                    preset,
                    languageProvider,
                  ),
                  _buildDropdownItem(
                    AppStrings.urdu,
                    'اردو',
                    preset,
                    languageProvider,
                  ),
                  _buildDropdownItem(
                    AppStrings.pashto,
                    'پښتو',
                    preset,
                    languageProvider,
                  ),
                ],
                onChanged: (val) {
                  if (val != null) languageProvider.setLanguage(val);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  DropdownMenuItem<String> _buildDropdownItem(
    String code,
    String name,
    ThemePresetData preset,
    LanguageProvider langProvider,
  ) {
    final isSelected = langProvider.currentLanguage == code;
    return DropdownMenuItem(
      value: code,
      child: Text(
        name,
        style: TextStyle(
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected ? preset.primary : preset.textPrimary,
        ),
      ),
    );
  }

  Widget _buildAppearanceSection(
    ThemeProvider themeProvider,
    LanguageProvider languageProvider,
    ThemePresetData preset,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: preset.cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: preset.secondary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.palette_outlined,
                    size: 20,
                    color: preset.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  languageProvider.getString(AppStrings.appearance),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: preset.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Light Themes Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              languageProvider.getString(AppStrings.light),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: preset.textSecondary,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Light Themes List
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.emerald,
                  languageProvider.getString(AppStrings.themeEmerald),
                  preset,
                ),
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.royalGold,
                  languageProvider.getString(AppStrings.themeRoyalGold),
                  preset,
                ),
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.desertSand,
                  languageProvider.getString(AppStrings.themeDesertSand),
                  preset,
                ),
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.mistyRose,
                  languageProvider.getString(AppStrings.themeMedinaRose),
                  preset,
                ),
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.lavender,
                  languageProvider.getString(AppStrings.themeLavender),
                  preset,
                ),
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.ocean,
                  languageProvider.getString(AppStrings.themeOceanBreeze),
                  preset,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Dark Themes Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              languageProvider.getString(AppStrings.dark),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: preset.textSecondary,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Dark Themes List
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.nightJade,
                  languageProvider.getString(AppStrings.themeNightJade),
                  preset,
                ),
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.midnight,
                  languageProvider.getString(AppStrings.themeMidnight),
                  preset,
                ),
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.charcoal,
                  languageProvider.getString(AppStrings.themeCharcoal),
                  preset,
                ),
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.deepMaroon,
                  languageProvider.getString(AppStrings.themeDeepMaroon),
                  preset,
                ),
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.royalBlue,
                  languageProvider.getString(AppStrings.themeRoyalBlue),
                  preset,
                ),
                _buildCompactThemeCard(
                  themeProvider,
                  AppTheme.deepOlive,
                  languageProvider.getString(AppStrings.themeDeepOlive),
                  preset,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactThemeCard(
    ThemeProvider themeProvider,
    String themeId,
    String themeName,
    ThemePresetData currentPreset,
  ) {
    // Lookup the theme data for this card to show fully accurate preview
    final ThemePresetData previewPreset = AppTheme.getPreset(themeId);
    final isSelected = themeProvider.currentThemePreset == themeId;

    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: () => themeProvider.setThemePreset(themeId),
        child: Column(
          children: [
            // Preview Circle
            Container(
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: currentPreset.textPrimary, width: 2)
                    : Border.all(
                        color: currentPreset.textSecondary.withValues(
                          alpha: 0.1,
                        ),
                        width: 1,
                      ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      previewPreset.background,
                      previewPreset.backgroundEnd,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: previewPreset.primary,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check,
                            size: 14,
                            color: previewPreset.isDark
                                ? Colors.black87
                                : Colors.white,
                          )
                        : null,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Label
            SizedBox(
              width: 60,
              child: Text(
                themeName,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? currentPreset.textPrimary
                      : currentPreset.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
