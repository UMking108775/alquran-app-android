import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';

/// Search field - floating style at hero section bottom with theme support
class SearchField extends StatelessWidget {
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onVoiceSearch;

  const SearchField({
    super.key,
    required this.hintText,
    this.onChanged,
    this.onVoiceSearch,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final preset = themeProvider.currentPreset;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: preset.cardBg,
        borderRadius: BorderRadius.circular(35),
        border: Border.all(
          color: preset.secondary.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Search icon
          Image.asset(
            'assets/icons/search_icon.png',
            width: 22,
            height: 22,
            color: preset.textSecondary,
            errorBuilder: (c, e, s) =>
                Icon(Icons.search, color: preset.textSecondary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: TextStyle(fontSize: 15, color: preset.textPrimary),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(color: preset.textSecondary, fontSize: 15),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          // Mic icon
          InkWell(
            onTap: onVoiceSearch,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Image.asset(
                'assets/icons/mice.png',
                width: 22,
                height: 22,
                color: preset.textSecondary,
                errorBuilder: (c, e, s) =>
                    Icon(Icons.mic, color: preset.textSecondary, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
