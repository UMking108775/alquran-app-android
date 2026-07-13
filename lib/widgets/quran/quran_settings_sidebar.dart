import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/quran_script_config.dart';
import '../../services/script_download_service.dart';
import 'themed_script_image.dart';

/// Settings sidebar for Quran reader with download functionality
class QuranSettingsSidebar extends StatefulWidget {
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
  State<QuranSettingsSidebar> createState() => _QuranSettingsSidebarState();
}

class _QuranSettingsSidebarState extends State<QuranSettingsSidebar> {
  final ScriptDownloadService _downloadService = ScriptDownloadService();
  final Map<QuranScriptType, bool> _downloadedStatus = {};
  final Map<QuranScriptType, double> _downloadProgress = {};
  final Map<QuranScriptType, bool> _isDownloading = {};

  @override
  void initState() {
    super.initState();
    _checkDownloadStatus();
  }

  Future<void> _checkDownloadStatus() async {
    for (final script in QuranScriptType.values) {
      final isDownloaded = await _downloadService.isScriptDownloaded(script);
      if (mounted) {
        setState(() {
          _downloadedStatus[script] = isDownloaded;
        });
      }
    }
  }

  Future<void> _downloadScript(QuranScriptType script) async {
    setState(() {
      _isDownloading[script] = true;
      _downloadProgress[script] = 0.0;
    });

    try {
      await _downloadService.downloadScript(script, (progress) {
        if (mounted) {
          setState(() {
            _downloadProgress[script] = progress;
          });
        }
      });

      if (mounted) {
        setState(() {
          _downloadedStatus[script] = true;
          _isDownloading[script] = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDownloading[script] = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteScript(QuranScriptType script) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Script?'),
        content: Text(
          'This will delete ${script.displayName} and free up ${script.downloadSizeMB.toStringAsFixed(0)} MB of storage.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _downloadService.deleteScript(script);
      if (mounted) {
        setState(() {
          _downloadedStatus[script] = false;
        });
      }
    }
  }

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
                    onPressed: widget.onClose,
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
                      'Page View (Downloaded)',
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
                        if (widget.currentViewMode != QuranViewMode.pageView)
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
                      opacity: widget.currentViewMode == QuranViewMode.pageView
                          ? 1.0
                          : 0.5,
                      child: IgnorePointer(
                        ignoring:
                            widget.currentViewMode != QuranViewMode.pageView,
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
    final isSelected = widget.currentViewMode == mode;

    return GestureDetector(
      onTap: () => widget.onViewModeChanged(mode),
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
    final isSelected = widget.currentScriptType == script;
    final isDownloaded = _downloadedStatus[script] ?? false;
    final isDownloading = _isDownloading[script] ?? false;
    final progress = _downloadProgress[script] ?? 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Radio button style title with download status
        GestureDetector(
          onTap: isDownloaded ? () => widget.onScriptTypeChanged(script) : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected && isDownloaded
                  ? preset.primary.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected && isDownloaded
                    ? preset.primary
                    : preset.textSecondary.withValues(alpha: 0.3),
                width: isSelected && isDownloaded ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Radio circle
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDownloaded
                              ? (isSelected
                                    ? preset.primary
                                    : preset.textSecondary)
                              : preset.textSecondary.withValues(alpha: 0.3),
                          width: 2,
                        ),
                      ),
                      child: isSelected && isDownloaded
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
                    // Script name and info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                script.displayName,
                                style: TextStyle(
                                  color: isDownloaded
                                      ? preset.textPrimary
                                      : preset.textSecondary,
                                  fontSize: 14,
                                  fontWeight: isSelected && isDownloaded
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (isDownloaded)
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 16,
                                ),
                            ],
                          ),
                          Text(
                            '${script.totalPages} pages • ${script.downloadSizeMB.toStringAsFixed(0)} MB',
                            style: TextStyle(
                              color: preset.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Download/Delete button
                    if (!isDownloaded && !isDownloading)
                      ElevatedButton.icon(
                        onPressed: () => _downloadScript(script),
                        icon: const Icon(Icons.download, size: 16),
                        label: const Text('Download'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: preset.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                    if (isDownloaded && !isDownloading)
                      IconButton(
                        onPressed: () => _deleteScript(script),
                        icon: Icon(
                          Icons.delete_outline,
                          color: preset.textSecondary,
                          size: 20,
                        ),
                        tooltip: 'Delete script',
                      ),
                  ],
                ),
                // Download progress
                if (isDownloading) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: preset.textSecondary.withValues(
                        alpha: 0.2,
                      ),
                      valueColor: AlwaysStoppedAnimation<Color>(preset.primary),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    progress < 0.8
                        ? 'Downloading... ${(progress * 100 / 0.8).toStringAsFixed(0)}%'
                        : 'Extracting...',
                    style: TextStyle(color: preset.textSecondary, fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Preview image
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected && isDownloaded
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
                child: Icon(Icons.image, color: preset.textSecondary, size: 32),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
