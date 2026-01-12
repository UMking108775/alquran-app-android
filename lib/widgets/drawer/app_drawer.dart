import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/language_provider.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../screens/settings/settings_screen.dart';

class AppDrawer extends StatelessWidget {
  final int currentIndex;

  const AppDrawer({super.key, this.currentIndex = 0});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final preset = themeProvider.currentPreset;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [preset.background, preset.backgroundEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header - Fixed at top
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Islam Pro',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: preset.textPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.close,
                          color: preset.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),

                      // Navigation Label
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          languageProvider.getString(AppStrings.navigation),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                            color: preset.textSecondary.withValues(alpha: 0.7),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Primary Navigation
                      _buildMenuItem(
                        context: context,
                        iconPath: 'assets/icons/Home.png',
                        title: languageProvider.getString(AppStrings.home),
                        isSelected: currentIndex == 0,
                        preset: preset,
                        onTap: () {
                          Navigator.pop(context);
                          if (currentIndex != 0) {
                            // Navigate to Home
                          }
                        },
                      ),
                      _buildMenuItem(
                        context: context,
                        iconPath: 'assets/icons/plainer.png',
                        title: languageProvider.getString(AppStrings.planner),
                        isSelected: currentIndex == 1,
                        preset: preset,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                      _buildMenuItem(
                        context: context,
                        iconPath: 'assets/icons/tools.png',
                        title: languageProvider.getString(AppStrings.tools),
                        isSelected: currentIndex == 2,
                        preset: preset,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                      _buildMenuItem(
                        context: context,
                        iconPath: 'assets/icons/settings.png',
                        title: languageProvider.getString(AppStrings.settings),
                        isSelected: currentIndex == 3,
                        preset: preset,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Divider
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Divider(
                          color: preset.textSecondary.withValues(alpha: 0.1),
                          thickness: 1,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Others Navigation Label
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          languageProvider.getString(
                            AppStrings.othersNavigation,
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                            color: preset.textSecondary.withValues(alpha: 0.7),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Secondary Navigation
                      _buildSecondaryMenuItem(
                        context: context,
                        icon: Icons.verified_outlined,
                        title: languageProvider.getString(AppStrings.goForPro),
                        preset: preset,
                        onTap: () {},
                      ),
                      _buildSecondaryMenuItem(
                        context: context,
                        icon: Icons.share_outlined,
                        title: languageProvider.getString(AppStrings.shareApp),
                        preset: preset,
                        onTap: () {},
                      ),
                      _buildSecondaryMenuItem(
                        context: context,
                        icon: Icons.star_border,
                        title: languageProvider.getString(AppStrings.rateApp),
                        preset: preset,
                        onTap: () {},
                      ),
                      _buildSecondaryMenuItem(
                        context: context,
                        icon: Icons.info_outline,
                        title: languageProvider.getString(AppStrings.aboutUs),
                        preset: preset,
                        onTap: () {},
                      ),
                      _buildSecondaryMenuItem(
                        context: context,
                        icon: Icons.gavel_outlined,
                        title: languageProvider.getString(AppStrings.legals),
                        preset: preset,
                        onTap: () {},
                      ),

                      const SizedBox(height: 40),

                      // Version
                      Center(
                        child: Text(
                          '${languageProvider.getString(AppStrings.version)} 1.0.0',
                          style: TextStyle(
                            fontSize: 14,
                            color: preset.textSecondary.withValues(alpha: 0.6),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required String iconPath,
    required String title,
    required bool isSelected,
    required ThemePresetData preset,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: isSelected
          ? BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            )
          : null,
      child: ListTile(
        onTap: onTap,
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Image.asset(
          iconPath,
          width: 22,
          height: 22,
          color: preset.textPrimary,
          errorBuilder: (c, e, s) =>
              Icon(Icons.error, color: preset.textPrimary, size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: preset.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required ThemePresetData preset,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 36, vertical: 0),
      leading: Icon(icon, size: 24, color: preset.textPrimary),
      title: Transform.translate(
        offset: const Offset(-16, 0),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: preset.textPrimary,
          ),
        ),
      ),
    );
  }
}
