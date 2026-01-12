import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'core/theme/app_theme.dart';
import 'screens/main_screen.dart';

/// Main app widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: MaterialApp(
            title: 'Al Quran',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getTheme(themeProvider.currentThemePreset),
            locale: languageProvider.locale,
            supportedLocales: const [
              Locale('en', ''),
              Locale('ur', ''),
              Locale('ps', ''),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const MainScreen(),
          ),
        );
      },
    );
  }
}
