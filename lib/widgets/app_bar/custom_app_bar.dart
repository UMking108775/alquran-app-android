import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final ThemePresetData preset;
  final bool isHome;
  final VoidCallback? onMenuTap;
  final bool showBackground;

  const CustomAppBar({
    super.key,
    required this.preset,
    this.isHome = false,
    this.onMenuTap,
    this.showBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: showBackground ? 1.0 : 0.0,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [preset.background, preset.backgroundEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: showBackground
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
        ),
      ),
      leading: isHome
          ? IconButton(
              icon: Image.asset(
                'assets/icons/menu_humberger.png',
                width: 24,
                height: 24,
                color: preset.textPrimary,
                errorBuilder: (c, e, s) =>
                    Icon(Icons.menu, color: preset.textPrimary),
              ),
              onPressed: onMenuTap,
            )
          : BackButton(
              color: preset.textPrimary,
              onPressed: () => Navigator.of(context).pop(),
            ),
      title: Image.asset(
        'assets/logo/logo.png',
        height: 40,
        errorBuilder: (c, e, s) => Text(
          'القرآن الكريم',
          style: TextStyle(
            fontFamily: 'Kitab',
            fontSize: 24,
            color: preset.textPrimary,
          ),
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF6E05E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              'assets/icons/proicon.png',
              width: 20,
              height: 20,
              color: Colors.white,
              errorBuilder: (c, e, s) =>
                  const Icon(Icons.bookmark, color: Colors.white, size: 20),
            ),
          ),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
