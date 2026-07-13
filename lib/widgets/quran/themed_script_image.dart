import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/quran_script_config.dart';

/// Image widget that handles script-specific theming logic.
/// Inverts colors for dark mode for non-colored scripts (like standard Mushaf).
/// Preserves original colors for Tajweed script.
/// Supports both asset and local file paths.
class ThemedScriptImage extends StatelessWidget {
  final String imagePath;
  final QuranScriptType scriptType;
  final bool isDarkMode;
  final bool isLocalFile;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final Widget? errorBuilder;
  final ImageFrameBuilder? frameBuilder;

  const ThemedScriptImage({
    super.key,
    required this.imagePath,
    required this.scriptType,
    required this.isDarkMode,
    this.isLocalFile = false,
    this.fit,
    this.width,
    this.height,
    this.errorBuilder,
    this.frameBuilder,
  });

  @override
  Widget build(BuildContext context) {
    // Build the appropriate image widget based on source
    Widget image;

    if (isLocalFile) {
      // Load from local file system (downloaded scripts)
      image = Image.file(
        File(imagePath),
        fit: fit,
        width: width,
        height: height,
        errorBuilder: errorBuilder != null ? (c, e, s) => errorBuilder! : null,
        frameBuilder: frameBuilder,
      );
    } else {
      // Load from assets (bundled scripts)
      image = Image.asset(
        imagePath,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: errorBuilder != null ? (c, e, s) => errorBuilder! : null,
        frameBuilder: frameBuilder,
      );
    }

    // For dark mode, invert colors to make black text white
    // This applies to all scripts including Tajweed (colors will be inverted too)
    // invert colors in dark mode to make text white
    if (isDarkMode) {
      return ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          -1.0,
          0.0,
          0.0,
          0.0,
          255.0,
          0.0,
          -1.0,
          0.0,
          0.0,
          255.0,
          0.0,
          0.0,
          -1.0,
          0.0,
          255.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
        ]),
        child: image,
      );
    }

    return image;
  }
}
