import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/quran_database_service.dart';
import '../../models/quran_page_info.dart';
import '../../models/quran_script_config.dart';
import '../../services/translation_service.dart';
import '../../services/script_download_service.dart';
import '../../providers/quran_settings_provider.dart';

import 'themed_script_image.dart';

/// Widget for displaying a single Quran page with ayah highlighting
class QuranPageView extends StatefulWidget {
  final int pageNumber;
  final QuranDatabaseService dbService;
  final QuranScriptType scriptType;

  const QuranPageView({
    super.key,
    required this.pageNumber,
    required this.dbService,
    required this.scriptType,
  });

  @override
  State<QuranPageView> createState() => _QuranPageViewState();
}

class _QuranPageViewState extends State<QuranPageView> {
  QuranPageData? _pageData;
  AyahGlyph? _selectedAyah;
  Size? _imageDisplaySize;

  // For coordinate scaling
  double _scaleX = 1.0;
  double _scaleY = 1.0;

  // Image offset (for centered image in container)
  double _offsetX = 0.0;
  double _offsetY = 0.0;

  // Image path management
  String? _imagePath;
  bool _isLocalFile = false;

  @override
  void initState() {
    super.initState();
    _loadPageData();
    _loadImagePath();
  }

  Future<void> _loadImagePath() async {
    final downloadService = ScriptDownloadService();
    final pageNum = widget.pageNumber.toString().padLeft(3, '0');

    // Check if script is downloaded
    final pagesFolderPath = await downloadService.getPagesFolderPath(
      widget.scriptType,
    );

    if (pagesFolderPath != null) {
      // Use downloaded local file
      if (mounted) {
        setState(() {
          _imagePath = '$pagesFolderPath/page$pageNum.png';
          _isLocalFile = true;
        });
      }
    } else {
      // Fall back to asset (for backward compatibility)
      if (mounted) {
        setState(() {
          _imagePath = '${widget.scriptType.pagesFolder}/page$pageNum.png';
          _isLocalFile = false;
        });
      }
    }
  }

  Future<void> _loadPageData() async {
    final glyphs = await widget.dbService.getPageGlyphs(widget.pageNumber);

    // Use script-specific dimensions
    final imageWidth = widget.scriptType.getImageWidth(widget.pageNumber);
    final imageHeight = widget.scriptType.getImageHeight(widget.pageNumber);

    final pageData = QuranPageData(
      pageNumber: widget.pageNumber,
      glyphs: glyphs,
      imageWidth: imageWidth,
      imageHeight: imageHeight,
    );

    if (mounted) {
      setState(() => _pageData = pageData);
    }
  }

  void _onImageLayout(Size displaySize, Size containerSize) {
    if (_pageData == null) return;

    // Calculate scale factors
    _scaleX = displaySize.width / _pageData!.imageWidth;
    _scaleY = displaySize.height / _pageData!.imageHeight;
    _imageDisplaySize = displaySize;

    // Calculate offset for centered image
    final imageAspectRatio = _pageData!.imageWidth / _pageData!.imageHeight;
    final containerAspectRatio = containerSize.width / containerSize.height;

    if (containerAspectRatio > imageAspectRatio) {
      // Height constrained - image is centered horizontally
      _offsetX = (containerSize.width - displaySize.width) / 2;
      _offsetY = 0;
    } else {
      // Width constrained - image is centered vertically
      _offsetX = 0;
      _offsetY = (containerSize.height - displaySize.height) / 2;
    }
  }

  void _onLongPressStart(LongPressStartDetails details) {
    if (_pageData == null || _imageDisplaySize == null) return;

    // Subtract offset first, then scale to image coordinates
    final adjustedX = details.localPosition.dx - _offsetX;
    final adjustedY = details.localPosition.dy - _offsetY;

    // Convert to image coordinates
    final imageX = adjustedX / _scaleX;
    final imageY = adjustedY / _scaleY;

    // Find ayah at this position
    final ayah = _pageData!.findAyahAtPoint(imageX, imageY);

    if (ayah != null) {
      setState(() => _selectedAyah = ayah);
      _showAyahInfoModal(ayah);
    }
  }

  void _onTap() {
    // Clear selection on tap
    if (_selectedAyah != null) {
      setState(() => _selectedAyah = null);
    }
  }

  Future<String?> _fetchTranslation(int surah, int ayah) async {
    final service = TranslationService();
    final translationId = await service.getSelectedAyahTranslation();
    return await service.getAyahTranslationText(translationId, surah, ayah);
  }

  Future<String?> _fetchTafsir(int surah, int ayah) async {
    final settings = Provider.of<QuranSettingsProvider>(context, listen: false);
    final tafsirId = settings.selectedTafsirId;

    if (tafsirId == null) return null;

    final service = settings.tafsirService;
    return await service.getTafsirForAyah(surah, ayah, tafsirId);
  }

  bool _isRtl(String text) {
    if (text.isEmpty) return false;
    final rtlRegex = RegExp(
      r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
    );
    return rtlRegex.hasMatch(text);
  }

  Future<void> _showAyahInfoModal(AyahGlyph ayah) async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final preset = themeProvider.currentPreset;

    // Get Arabic text
    final ayahText = await widget.dbService.getAyahText(
      ayah.suraNumber,
      ayah.ayahNumber,
    );
    final surahName = widget.dbService.getSurahName(ayah.suraNumber);

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: preset.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: preset.textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              // Surah name and ayah number
              Text(
                surahName,
                style: TextStyle(
                  color: preset.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Ayah ${ayah.ayahNumber}',
                style: TextStyle(color: preset.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 16),

              // Arabic text
              if (ayahText != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: preset.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        ayahText.text,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          color: preset.textPrimary,
                          fontSize: 24,
                          fontFamily: 'Kitab',
                          height: 2,
                        ),
                      ),

                      const SizedBox(height: 16),
                      Divider(color: preset.primary.withValues(alpha: 0.2)),
                      const SizedBox(height: 16),

                      // Translation
                      FutureBuilder<String?>(
                        future: _fetchTranslation(
                          ayah.suraNumber,
                          ayah.ayahNumber,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            );
                          }

                          if (snapshot.hasData && snapshot.data != null) {
                            return Text(
                              snapshot.data!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: preset.textPrimary,
                                fontSize: 16,
                                height: 1.5,
                              ),
                            );
                          }

                          return Text(
                            'Translation not available',
                            style: TextStyle(
                              color: preset.textSecondary,
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                            ),
                          );
                        },
                      ),

                      // Tafsir
                      FutureBuilder<String?>(
                        future: _fetchTafsir(ayah.suraNumber, ayah.ayahNumber),
                        builder: (context, snapshot) {
                          if (snapshot.hasData && snapshot.data != null) {
                            final tafsirText = snapshot.data!;
                            final isTafsirRtl = _isRtl(tafsirText);

                            return Column(
                              children: [
                                const SizedBox(height: 16),
                                Divider(
                                  color: preset.primary.withValues(alpha: 0.2),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Tafsir (Commentary)',
                                  style: TextStyle(
                                    color: preset.primary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  tafsirText,
                                  textAlign: isTafsirRtl
                                      ? TextAlign.right
                                      : TextAlign.left,
                                  textDirection: isTafsirRtl
                                      ? TextDirection.rtl
                                      : TextDirection.ltr,
                                  style: TextStyle(
                                    color: preset.textSecondary,
                                    fontSize: 15,
                                    height: 1.6,
                                  ),
                                ),
                              ],
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildActionButton(
                    icon: Icons.copy,
                    label: 'Copy',
                    preset: preset,
                    onTap: () {
                      // TODO: Copy to clipboard
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 24),
                  _buildActionButton(
                    icon: Icons.share,
                    label: 'Share',
                    preset: preset,
                    onTap: () {
                      // TODO: Share
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required dynamic preset,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: preset.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: preset.primary, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: preset.primary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final preset = themeProvider.currentPreset;

    // Show loading while image path is being determined
    if (_imagePath == null) {
      return Center(child: CircularProgressIndicator(color: preset.primary));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onLongPressStart: _onLongPressStart,
          onTap: _onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Page image
              Center(
                child: ThemedScriptImage(
                  imagePath: _imagePath!,
                  scriptType: widget.scriptType,
                  isDarkMode: themeProvider.isDarkMode,
                  isLocalFile: _isLocalFile,
                  fit: BoxFit.contain,
                  frameBuilder:
                      (context, child, frame, wasSynchronouslyLoaded) {
                        if (frame != null) {
                          // Calculate display size after image loads
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            final renderBox =
                                context.findRenderObject() as RenderBox?;
                            if (renderBox != null && _pageData != null) {
                              // Get actual display dimensions
                              final imageAspectRatio =
                                  _pageData!.imageWidth /
                                  _pageData!.imageHeight;
                              final containerAspectRatio =
                                  constraints.maxWidth / constraints.maxHeight;

                              Size displaySize;
                              if (containerAspectRatio > imageAspectRatio) {
                                // Height constrained
                                final displayHeight = constraints.maxHeight;
                                final displayWidth =
                                    displayHeight * imageAspectRatio;
                                displaySize = Size(displayWidth, displayHeight);
                              } else {
                                // Width constrained
                                final displayWidth = constraints.maxWidth;
                                final displayHeight =
                                    displayWidth / imageAspectRatio;
                                displaySize = Size(displayWidth, displayHeight);
                              }

                              _onImageLayout(
                                displaySize,
                                Size(
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                ),
                              );
                            }
                          });
                        }
                        return child;
                      },
                  errorBuilder: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: preset.textSecondary,
                          size: 48,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Page ${widget.pageNumber}',
                          style: TextStyle(color: preset.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Ayah highlight overlay
              if (_selectedAyah != null && _pageData != null)
                Positioned.fill(
                  child: CustomPaint(
                    painter: AyahHighlightPainter(
                      ayah: _selectedAyah!,
                      pageData: _pageData!,
                      allGlyphs: _pageData!.getGlyphsForAyah(
                        _selectedAyah!.suraNumber,
                        _selectedAyah!.ayahNumber,
                      ),
                      scaleX: _scaleX,
                      scaleY: _scaleY,
                      highlightColor: preset.primary.withValues(alpha: 0.15),
                      containerSize: Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Custom painter for highlighting ayah bounds
/// Merges glyphs on the same line into single rectangles
class AyahHighlightPainter extends CustomPainter {
  final AyahGlyph ayah;
  final QuranPageData pageData;
  final List<AyahGlyph> allGlyphs;
  final double scaleX;
  final double scaleY;
  final Color highlightColor;
  final Size containerSize;

  AyahHighlightPainter({
    required this.ayah,
    required this.pageData,
    required this.allGlyphs,
    required this.scaleX,
    required this.scaleY,
    required this.highlightColor,
    required this.containerSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = highlightColor
      ..style = PaintingStyle.fill;

    // Calculate offset to center the highlight on the image
    final imageAspectRatio = pageData.imageWidth / pageData.imageHeight;
    final containerAspectRatio = containerSize.width / containerSize.height;

    double offsetX = 0;
    double offsetY = 0;

    if (containerAspectRatio > imageAspectRatio) {
      // Height constrained - image is centered horizontally
      final displayWidth = containerSize.height * imageAspectRatio;
      offsetX = (containerSize.width - displayWidth) / 2;
    } else {
      // Width constrained - image is centered vertically
      final displayHeight = containerSize.width / imageAspectRatio;
      offsetY = (containerSize.height - displayHeight) / 2;
    }

    // Group glyphs by line number and merge into single rectangles per line
    final Map<int, List<AyahGlyph>> glyphsByLine = {};
    for (final glyph in allGlyphs) {
      glyphsByLine.putIfAbsent(glyph.lineNumber, () => []).add(glyph);
    }

    // Draw merged rectangle for each line
    for (final lineGlyphs in glyphsByLine.values) {
      if (lineGlyphs.isEmpty) continue;

      // Find bounding box for all glyphs on this line
      int minX = lineGlyphs.first.minX;
      int maxX = lineGlyphs.first.maxX;
      int minY = lineGlyphs.first.minY;
      int maxY = lineGlyphs.first.maxY;

      for (final glyph in lineGlyphs) {
        if (glyph.minX < minX) minX = glyph.minX;
        if (glyph.maxX > maxX) maxX = glyph.maxX;
        if (glyph.minY < minY) minY = glyph.minY;
        if (glyph.maxY > maxY) maxY = glyph.maxY;
      }

      final rect = Rect.fromLTRB(
        offsetX + minX * scaleX,
        offsetY + minY * scaleY,
        offsetX + maxX * scaleX,
        offsetY + maxY * scaleY,
      );

      // Draw rounded rectangle for smoother look
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant AyahHighlightPainter oldDelegate) {
    return oldDelegate.ayah != ayah ||
        oldDelegate.scaleX != scaleX ||
        oldDelegate.scaleY != scaleY;
  }
}
