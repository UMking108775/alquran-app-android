import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../core/theme/app_theme.dart';

/// Quick links component for horizontal scrollable chips with theme support
class QuickLinks extends StatelessWidget {
  final String title;
  final List<String> links;
  final Function(String) onLinkTap;

  const QuickLinks({
    super.key,
    required this.title,
    required this.links,
    required this.onLinkTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final preset = themeProvider.currentPreset;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: preset.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: links.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return _QuickLinkChip(
                title: links[index],
                onTap: () => onLinkTap(links[index]),
                preset: preset,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuickLinkChip extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final ThemePresetData preset;

  const _QuickLinkChip({
    required this.title,
    required this.onTap,
    required this.preset,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: preset.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: preset.textSecondary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: preset.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
