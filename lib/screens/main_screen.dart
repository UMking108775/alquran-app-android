import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/bottom_nav/custom_bottom_nav.dart';
import 'home/home_screen.dart';
import 'tools/tools_screen.dart';
import 'settings/settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentNavIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const Scaffold(
      body: Center(child: Text("Planner - Coming Soon")),
    ), // Placeholder
    const ToolsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // We need to pass the current theme to the bottom nav background if needed
    // But CustomBottomNav handles its own theme.
    // However, the main Scaffold background should probably match the current tab?
    // Or we let the child Scaffolds handle their backgrounds.
    // Since we use IndexedStack, the child Scaffolds are instantiated.

    return Scaffold(
      body: IndexedStack(index: _currentNavIndex, children: _screens),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() {
            _currentNavIndex = index;
          });
        },
      ),
    );
  }
}
