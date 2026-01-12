import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/quran_script_config.dart';
import 'themed_script_image.dart';

/// Settings sidebar for Quran reader
class QuranSettingsSidebar extends StatelessWidget {
  final QuranViewMode currentViewMode;
  final QuranScriptType currentScriptType;
  final Function(QuranViewMode) onViewModeChanged;
  final Function(QuranScriptType) onScriptTypeChanged;
  final VoidCallback onClose;

  const QuranSettingsSidebar({
    super.key,
    required this.currentViewMode,
    required this.currentScriptType,
    required this.onViewModeChanged,
    required this.onScriptTypeChanged,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final preset = themeProvider.currentPreset;

    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      height: double.infinity,
      decoration: BoxDecoration(
        color: preset.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quran Settings',
                    style: TextStyle(
                      color: preset.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: onClose,
                    icon: Icon(Icons.close, color: preset.textPrimary),
                  ),
                ],
              ),
            ),

            Divider(color: preset.textSecondary.withValues(alpha: 0.2)),

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // View Mode Section
                    Text(
                      'View Mode',
                      style: TextStyle(
                        color: preset.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildViewModeOption(
                      context,
                      'Page View',
                      QuranViewMode.pageView,
                      preset,
                    ),
                    _buildViewModeOption(
                      context,
                      'Word by Word',
                      QuranViewMode.wordByWord,
                      preset,
                    ),
                    _buildViewModeOption(
                      context,
                      'Ayah by Ayah',
                      QuranViewMode.ayahByAyah,
                      preset,
                    ),

                    const SizedBox(height: 24),

                    // Script Type Section
                    Row(
                      children: [
                        Text(
                          'Script Type',
                          style: TextStyle(
                            color: preset.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (currentViewMode != QuranViewMode.pageView)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: preset.textSecondary.withValues(
                                alpha: 0.2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Page View Only',
                              style: TextStyle(
                                color: preset.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Script options - full width, one per line
                    Opacity(
                      opacity: currentViewMode == QuranViewMode.pageView
                          ? 1.0
                          : 0.5,
                      child: IgnorePointer(
                        ignoring: currentViewMode != QuranViewMode.pageView,
                        child: Column(
                          children: QuranScriptType.values.map((script) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildScriptOption(
                                context,
                                script,
                                preset,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewModeOption(
    BuildContext context,
    String label,
    QuranViewMode mode,
    dynamic preset,
  ) {
    final isSelected = currentViewMode == mode;

    return GestureDetector(
      onTap: () => onViewModeChanged(mode),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? preset.primary.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? preset.primary
                : preset.textSecondary.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? preset.primary : preset.textSecondary,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: preset.primary,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: preset.textPrimary,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.check_circle,
                  color: preset.primary,
                  size: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScriptOption(
    BuildContext context,
    QuranScriptType script,
    dynamic preset,
  ) {
    final isSelected = currentScriptType == script;

    return GestureDetector(
      onTap: () => onScriptTypeChanged(script),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Radio button style title
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? preset.primary.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? preset.primary
                    : preset.textSecondary.withValues(alpha: 0.3),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                // Radio circle
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? preset.primary : preset.textSecondary,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: preset.primary,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                // Script name and pages
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        script.displayName,
                        style: TextStyle(
                          color: preset.textPrimary,
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                      Text(
                        '${script.totalPages} pages',
                        style: TextStyle(
                          color: preset.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, color: preset.primary, size: 18),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Preview image - responsive fit
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? preset.primary.withValues(alpha: 0.5)
                    : preset.textSecondary.withValues(alpha: 0.15),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: ThemedScriptImage(
                imagePath: script.previewImagePath,
                scriptType: script,
                isDarkMode: Provider.of<ThemeProvider>(context).isDarkMode,
                fit: BoxFit.contain,
                width: double.infinity,
                errorBuilder: Container(
                  height: 80,
                  color: preset.textSecondary.withValues(alpha: 0.1),
                  child: Icon(
                    Icons.image,
                    color: preset.textSecondary,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
