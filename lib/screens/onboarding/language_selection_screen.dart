import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';
import '../../core/constants/app_strings.dart';
import '../../widgets/buttons/custom_button.dart';
import 'theme_selection_screen.dart';

/// Language selection screen (first onboarding screen)
class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({Key? key}) : super(key: key);

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? _selectedLanguage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),

              // Logo
              Center(child: Image.asset('assets/logo/logo.png', height: 80)),

              const SizedBox(height: 40),

              // Title
              const Center(
                child: Text(
                  'Select Your Language',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 48),

              // Language options
              _buildLanguageOption(
                'English',
                AppStrings.english,
                Icons.language,
              ),
              const SizedBox(height: 16),

              _buildLanguageOption('اردو', AppStrings.urdu, Icons.language),
              const SizedBox(height: 16),

              _buildLanguageOption('پښتو', AppStrings.pashto, Icons.language),

              const Spacer(),

              // Continue button
              CustomButton(
                text: 'Continue',
                onPressed: _selectedLanguage != null ? _onContinue : () {},
                backgroundColor: _selectedLanguage != null
                    ? const Color(0xFF4FD1C5)
                    : Colors.grey,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
    String label,
    String languageCode,
    IconData icon,
  ) {
    final isSelected = _selectedLanguage == languageCode;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedLanguage = languageCode;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF4FD1C5).withValues(alpha: 0.1)
              : Colors.grey.withValues(alpha: 0.05),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF4FD1C5)
                : Colors.grey.withValues(alpha: 0.3),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF4FD1C5)
                    : Colors.grey.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? const Color(0xFF4FD1C5) : Colors.black87,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF4FD1C5),
                size: 28,
              ),
          ],
        ),
      ),
    );
  }

  void _onContinue() {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    languageProvider.setLanguage(_selectedLanguage!);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const ThemeSelectionScreen()),
    );
  }
}
