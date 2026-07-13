import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/quran_database_service.dart';

import '../../widgets/quran/quran_page_view.dart';
import '../../models/quran_script_config.dart';
import '../../widgets/quran/word_by_word/quran_word_by_word_page.dart';
import '../../widgets/quran/content_settings_modal.dart';
import '../../providers/quran_settings_provider.dart';
import '../../widgets/quran/ayah_by_ayah/quran_ayah_by_ayah_page.dart';
import '../../controllers/auto_scroll_controller.dart';
import '../../widgets/quran/auto_scroll_controls.dart';
import '../../widgets/quran/quran_settings_sidebar.dart';

/// Quran Reader Screen with page-based Mushaf display
class QuranReaderScreen extends StatefulWidget {
  final int initialPage;
  final int? initialSurah;
  final String? surahName;

  const QuranReaderScreen({
    super.key,
    this.initialPage = 1,
    this.initialSurah,
    this.surahName,
    this.highlightSurah,
    this.highlightAyah,
  });

  final int? highlightSurah;
  final int? highlightAyah;

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  late PageController _pageController;
  late QuranDatabaseService _dbService;
  final AutoScrollController _autoScrollController = AutoScrollController();

  int _currentPage = 1;
  bool _showControls = true;
  String _currentSurahName = 'Al-Fatiha';
  bool _isLoading = true;
  // bool _showSettings = false; // This state is no longer needed for modal
  QuranScriptType? _currentScriptType;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _currentSurahName = widget.surahName ?? 'Al-Fatiha';

    _pageController = PageController(initialPage: _currentPage - 1);
    final settings = Provider.of<QuranSettingsProvider>(context, listen: false);
    _currentScriptType = settings.scriptType;
    _initializeDatabase();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _autoScrollController.dispose();
    super.dispose();
  }

  // --- Initializers ---

  Future<void> _initializeDatabase() async {
    setState(() => _isLoading = true);
    _dbService = QuranDatabaseService();

    final settings = Provider.of<QuranSettingsProvider>(context, listen: false);
    await _dbService.initialize();
    await _dbService.switchScript(settings.scriptType);

    // Adjust page if current page exceeds new script's total pages
    int newPage = _currentPage;
    if (_currentPage > settings.scriptType.totalPages) {
      newPage = settings.scriptType.totalPages;
    }

    // Only recreate controller if page changed or initially
    if (_pageController.initialPage != newPage - 1) {
      _pageController.dispose();
      _pageController = PageController(initialPage: newPage - 1);
    }

    if (mounted) {
      setState(() {
        _currentScriptType = settings.scriptType;
        _currentPage = newPage;
        _isLoading = false;
      });
      _updateCurrentSurah();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = Provider.of<QuranSettingsProvider>(context);
    if (_currentScriptType != settings.scriptType) {
      _currentScriptType = settings.scriptType;
      _initializeDatabase();
    }
  }

  // --- Event Handlers ---

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index + 1;
    });
    _updateCurrentSurah();
  }

  Future<void> _updateCurrentSurah() async {
    try {
      final pageData = await _dbService.getPageData(_currentPage);
      if (pageData.glyphs.isNotEmpty) {
        final surahNum = pageData.glyphs.first.suraNumber;
        final name = _dbService.getSurahName(surahNum);
        if (mounted) {
          setState(() => _currentSurahName = name);
        }
      }
    } catch (e) {
      // Silently handle if script database not available
      debugPrint('Could not get page data: $e');
    }
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _openSettings() {
    // We'll show the sidebar as a drawer or modal
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => Consumer<QuranSettingsProvider>(
        builder: (context, settings, child) => QuranSettingsSidebar(
          currentViewMode: settings.viewMode,
          currentScriptType: settings.scriptType,
          onViewModeChanged: settings.setViewMode,
          onScriptTypeChanged: settings.setScriptType,
          onClose: () => Navigator.of(modalContext).pop(),
        ),
      ),
    );
  }

  // This method is no longer needed as settings are shown via modal
  // void _closeSettings() {
  //   setState(() => _showSettings = false);
  // }

  int _getParaForPage(int page) {
    // Mock mapping - need real data or DB query in real implementation
    // Using loose approximation for demo
    return ((page - 1) ~/ 20) + 1;
  }

  // --- Builders ---

  // Duplicates removed

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final settings = Provider.of<QuranSettingsProvider>(context);
    final preset = themeProvider.currentPreset;

    final activeScript = _currentScriptType ?? settings.scriptType;
    final activeViewMode = settings.viewMode;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: preset.surface,
        body: Center(child: CircularProgressIndicator(color: preset.primary)),
      );
    }

    return Scaffold(
      backgroundColor: preset.surface,
      body: Stack(
        children: [
          // Main content
          GestureDetector(
            onTap: _toggleControls,
            child: Stack(
              children: [
                // Page View for all view modes
                PageView.builder(
                  controller: _pageController,
                  itemCount: activeScript.totalPages,
                  reverse: true, // RTL for Arabic
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final pageNumber = index + 1;

                    if (activeViewMode == QuranViewMode.wordByWord) {
                      return QuranWordByWordPage(
                        pageNumber: pageNumber,
                        dbService: _dbService,
                        scriptType: activeScript,
                        autoScrollController: _autoScrollController,
                        highlightSurah: pageNumber == widget.initialPage
                            ? widget.highlightSurah
                            : null,
                        highlightAyah: pageNumber == widget.initialPage
                            ? widget.highlightAyah
                            : null,
                      );
                    } else if (activeViewMode == QuranViewMode.ayahByAyah) {
                      return QuranAyahByAyahPage(
                        pageNumber: pageNumber,
                        dbService: _dbService,
                        autoScrollController: _autoScrollController,
                        highlightSurah: pageNumber == widget.initialPage
                            ? widget.highlightSurah
                            : null,
                        highlightAyah: pageNumber == widget.initialPage
                            ? widget.highlightAyah
                            : null,
                      );
                    }

                    return QuranPageView(
                      pageNumber: pageNumber,
                      dbService: _dbService,
                      scriptType: activeScript,
                    );
                  },
                ),

                // Floating AutoScroll Controls
                AutoScrollControls(
                  controller: _autoScrollController,
                  preset: preset,
                ),

                // Top App Bar (animated visibility)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  top: _showControls ? 0 : -100,
                  left: 0,
                  right: 0,
                  child: _buildAppBar(preset),
                ),

                // Bottom Navigation (animated visibility)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  bottom: _showControls ? 0 : -80,
                  left: 0,
                  right: 0,
                  child: _buildBottomBar(preset),
                ),

                // Minimal page info (shows when bars are hidden)
                // Top left - Para name
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  top: _showControls ? -50 : 8,
                  left: 12,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _showControls ? 0 : 1,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: preset.surface.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Para ${_getParaForPage(_currentPage)}',
                        style: TextStyle(
                          color: preset.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),

                // Top right - Surah name
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  top: _showControls ? -50 : 8,
                  right: 12,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _showControls ? 0 : 1,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: preset.surface.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _currentSurahName,
                        style: TextStyle(
                          color: preset.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom center - Page number
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  bottom: _showControls ? -50 : 8,
                  left: 0,
                  right: 0,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _showControls ? 0 : 1,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: preset.surface.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Page $_currentPage',
                          style: TextStyle(
                            color: preset.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Settings overlay removed (using modal now)
        ],
      ),
    );
  }

  Widget _buildAppBar(dynamic preset) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        left: 8,
        right: 8,
        bottom: 8,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [preset.background, preset.backgroundEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.arrow_back, color: preset.textPrimary),
          ),

          // Surah info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _currentSurahName,
                  style: TextStyle(
                    color: preset.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Page $_currentPage • Para ${_getParaForPage(_currentPage)}',
                  style: TextStyle(color: preset.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),

          // Settings button
          IconButton(
            onPressed: _openSettings,
            icon: Image.asset(
              'assets/icons/adjust.png',
              width: 24,
              height: 24,
              color: preset.textPrimary,
              errorBuilder: (c, e, s) =>
                  Icon(Icons.tune, color: preset.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(dynamic preset) {
    final settings = Provider.of<QuranSettingsProvider>(context);
    final isPageMode =
        settings.viewMode ==
        QuranViewMode
            .pageView; // Assuming simple page view doesn't support list autoscroll yet

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 8,
        left: 16,
        right: 16,
        top: 12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [preset.background, preset.backgroundEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBottomBarItem(
            iconPath: 'assets/icons/content.png',
            label: 'Content',
            preset: preset,
            onTap: () => ContentSettingsModal.show(context),
          ),
          ListenableBuilder(
            listenable: _autoScrollController,
            builder: (context, _) {
              final isActive = _autoScrollController.isActive;
              return _buildBottomBarItem(
                iconPath: 'assets/icons/auto-scroll.png',
                label: 'Auto scroll',
                preset: preset,
                isActive: isActive,
                isDisabled: isPageMode,
                onTap: () {
                  if (!isPageMode) {
                    _autoScrollController.toggle();
                  }
                },
              );
            },
          ),
          _buildBottomBarItem(
            iconPath: 'assets/icons/play_audio.png',
            label: 'Play Audio',
            preset: preset,
            onTap: () {},
          ),
          _buildBottomBarItem(
            iconPath: 'assets/icons/plainer.png',
            label: 'Planner',
            preset: preset,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBarItem({
    required String iconPath,
    required String label,
    required dynamic preset,
    required VoidCallback onTap,
    bool isActive = false,
    bool isDisabled = false,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Opacity(
        opacity: isDisabled ? 0.4 : 1.0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              iconPath,
              width: 24,
              height: 24,
              color: isActive ? preset.primary : preset.textPrimary,
              errorBuilder: (c, e, s) => Icon(
                Icons.circle,
                color: isActive ? preset.primary : preset.textPrimary,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? preset.primary : preset.textPrimary,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
