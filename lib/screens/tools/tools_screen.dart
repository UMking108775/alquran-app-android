import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../providers/theme_provider.dart';
import '../../providers/language_provider.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_bar/custom_app_bar.dart';
import '../../widgets/drawer/app_drawer.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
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
        isHome: true, // Show Menu icon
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

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            // Ayat of the Day Card
                            _buildAyatOfTheDayCard(preset, languageProvider),

                            const SizedBox(height: 16),

                            // Qibla Finder Card
                            _buildQiblaFinderCard(preset, languageProvider),

                            const SizedBox(height: 8),

                            // Tools Grid
                            _buildToolsGrid(preset, languageProvider),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 100,
                      ), // Bottom padding for nav bar area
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

  Widget _buildAyatOfTheDayCard(
    ThemePresetData preset,
    LanguageProvider languageProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: preset
            .cardBg, // Using cardBg to distinguish from surface if needed, or surface if matching
        // The surface is main BG of this container. Cards should use cardBg or just surface with shadow.
        // In SettingsScreen, we used cardBg.
        // Here, we can defaults to surface but since the BODY is surface, we need contrast?
        // Wait, SettingsScreen body is surface. Cards inside are cardBg.
        // ThemePresetData has cardBg.
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    languageProvider.getString(AppStrings.ayatOfTheDay),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: preset.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Surah #111, Ayah [3]',
                    style: TextStyle(fontSize: 14, color: preset.textSecondary),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildCircleIcon(Icons.share, preset),
                  const SizedBox(width: 8),
                  _buildCircleIcon(Icons.play_arrow, preset),
                  const SizedBox(width: 8),
                  Icon(Icons.keyboard_arrow_down, color: preset.textSecondary),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircleIcon(IconData icon, ThemePresetData preset) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: preset.primary, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _buildQiblaFinderCard(
    ThemePresetData preset,
    LanguageProvider languageProvider,
  ) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: preset.cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decoration (circle/gradient) if needed
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: preset.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      languageProvider.getString(AppStrings.qiblaFinder),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: preset.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      languageProvider.getString(AppStrings.findQiblaDirection),
                      style: TextStyle(
                        fontSize: 12,
                        color: preset.textSecondary,
                      ),
                    ),
                  ],
                ),
                // Compass Image
                Image.asset(
                  'assets/icons/tools_icons/compass.png',
                  width: 50,
                  height: 50,
                  color: preset.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolsGrid(
    ThemePresetData preset,
    LanguageProvider languageProvider,
  ) {
    final tools = [
      {
        'name': AppStrings.kalma,
        'icon': 'assets/icons/tools_icons/kalma.svg',
        'isSvg': true,
      },
      {
        'name': AppStrings.fourQul,
        'icon': 'assets/icons/tools_icons/4kul.svg',
        'isSvg': true,
      },
      {
        'name': AppStrings.seratUnNabi,
        'icon': 'assets/icons/tools_icons/seeratulnabi.png',
        'isSvg': false,
      },
      {
        'name': AppStrings.supplications,
        'icon': 'assets/icons/tools_icons/supplication.svg',
        'isSvg': true,
      },
      {
        'name': AppStrings.calendar,
        'icon': 'assets/icons/tools_icons/calendar.png',
        'isSvg': false,
      },
      {
        'name': AppStrings.nearbyMosque,
        'icon': 'assets/icons/tools_icons/nearbymosque.svg',
        'isSvg': true,
      },
      {
        'name': AppStrings.tasbeeh,
        'icon': 'assets/icons/tools_icons/tasbeeh.svg',
        'isSvg': true,
      },
      {
        'name': AppStrings.allahNames,
        'icon': 'assets/icons/tools_icons/allahnames.svg',
        'isSvg': true,
      },
      {
        'name': AppStrings.prophetNames,
        'icon': 'assets/icons/tools_icons/prophet_names.png',
        'isSvg': false,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: tools.length,
      itemBuilder: (context, index) {
        final tool = tools[index];
        final name = languageProvider.getString(
          tool['name'] as Map<String, String>,
        );
        final iconPath = tool['icon'] as String;
        final isSvg = tool['isSvg'] as bool;

        return Container(
          decoration: BoxDecoration(
            color: preset.cardBg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              isSvg
                  ? SvgPicture.asset(
                      iconPath,
                      width: 32,
                      height: 32,
                      colorFilter: ColorFilter.mode(
                        preset.primary,
                        BlendMode.srcIn,
                      ),
                    )
                  : Image.asset(
                      iconPath,
                      width: 32,
                      height: 32,
                      color: preset.primary,
                    ),

              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: preset.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
