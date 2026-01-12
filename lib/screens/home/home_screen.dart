import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/para.dart';
import '../../models/surah.dart';
import '../../core/constants/app_strings.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/hero_section/hero_section.dart';
import '../../widgets/search/search_field.dart';
import '../../widgets/quick_links/quick_links.dart';
import '../../widgets/cards/para_card.dart';
import '../../widgets/cards/surah_card.dart';
import '../../widgets/drawer/app_drawer.dart';
import '../../widgets/app_bar/custom_app_bar.dart';
import '../quran/quran_reader_screen.dart';
import '../../services/quran_database_service.dart';

/// Home screen - matching UI design exactly with theme support
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTabIndex = 0; // 0 = By Parah, 1 = By Surah
  final ScrollController _scrollController = ScrollController();

  // Use ValueNotifier to avoid rebuilding entire widget tree on scroll
  final ValueNotifier<bool> _showAppBarBackground = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _showAppBarBackground.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Trigger at 1 pixel scroll (> 0) for instant response
    final shouldShow = _scrollController.offset > 0;
    if (shouldShow != _showAppBarBackground.value) {
      _showAppBarBackground.value = shouldShow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final preset = themeProvider.currentPreset;

    return Scaffold(
      backgroundColor: preset.surface,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ValueListenableBuilder<bool>(
          valueListenable: _showAppBarBackground,
          builder: (context, showBackground, _) {
            return CustomAppBar(
              preset: preset,
              isHome: true,
              showBackground: showBackground,
              onMenuTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const AppDrawer()),
                );
              },
            );
          },
        ),
      ),
      body: Stack(
        children: [
          // Main scrollable content
          _buildBody(preset, languageProvider),

          // Floating Continue Reading button
          Positioned(
            right: 20,
            bottom: 20,
            child: GestureDetector(
              onTap: () {
                // TODO: Continue reading
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: preset.primary,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: preset.primary.withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  languageProvider.getString(AppStrings.continueReading),
                  style: TextStyle(
                    color: preset.isDark ? Colors.black87 : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ThemePresetData preset, LanguageProvider languageProvider) {
    return CustomScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Hero section with search field overlapping on top
        SliverToBoxAdapter(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Hero section as base
              const HeroSection(),
              // Search field positioned at bottom of hero, ON TOP
              Positioned(
                bottom: -25,
                left: 0,
                right: 0,
                child: SearchField(
                  hintText: languageProvider.getString(AppStrings.searchHere),
                  onChanged: (v) {},
                  onVoiceSearch: () {},
                ),
              ),
            ],
          ),
        ),

        // Spacer for search field overflow
        const SliverToBoxAdapter(child: SizedBox(height: 30)),

        // Body section - with surface background
        SliverToBoxAdapter(
          child: Container(
            decoration: BoxDecoration(color: preset.surface),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),

                // Quick Links
                QuickLinks(
                  title: languageProvider.getString(AppStrings.quickLinks),
                  links: const [
                    'Ayatul Kursi',
                    'Surah Yasin',
                    'Al-Mulk',
                    'Al-Kahf',
                  ],
                  onLinkTap: (link) {},
                ),

                const SizedBox(height: 16),

                // Tabs
                _buildTabs(languageProvider, preset),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),

        // List items rendered lazily with SliverList
        _selectedTabIndex == 0
            ? SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final para = Para.allParas[index];
                  return Container(
                    color: preset.surface,
                    child: RepaintBoundary(
                      child: ParaCard(
                        para: para,
                        onTap: () {
                          final dbService = QuranDatabaseService();
                          final startPage = dbService.getPageForPara(
                            para.number,
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => QuranReaderScreen(
                                initialPage: startPage,
                                surahName: para.nameEnglish,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }, childCount: Para.allParas.length),
              )
            : SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final surah = Surah.allSurahs[index];
                  return Container(
                    color: preset.surface,
                    child: RepaintBoundary(
                      child: SurahCard(
                        surah: surah,
                        onTap: () async {
                          final dbService = QuranDatabaseService();
                          await dbService.initialize();
                          final startPage = await dbService.getPageForSurah(
                            surah.number,
                          );
                          if (context.mounted) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => QuranReaderScreen(
                                  initialPage: startPage ?? 1,
                                  initialSurah: surah.number,
                                  surahName: surah.nameTransliteration,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  );
                }, childCount: Surah.allSurahs.length),
              ),

        // Bottom padding
        SliverToBoxAdapter(
          child: Container(color: preset.surface, height: 100),
        ),
      ],
    );
  }

  Widget _buildTabs(LanguageProvider languageProvider, ThemePresetData preset) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildTabButton(
            text: languageProvider.getString(AppStrings.byParah),
            isSelected: _selectedTabIndex == 0,
            onTap: () => setState(() => _selectedTabIndex = 0),
            preset: preset,
          ),
          const SizedBox(width: 24),
          _buildTabButton(
            text: languageProvider.getString(AppStrings.bySurah),
            isSelected: _selectedTabIndex == 1,
            onTap: () => setState(() => _selectedTabIndex = 1),
            preset: preset,
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
    required ThemePresetData preset,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? preset.textPrimary : preset.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: 60,
            decoration: BoxDecoration(
              color: isSelected ? preset.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
