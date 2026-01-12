import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/quran_translation.dart';
import '../../services/translation_service.dart';
import '../../providers/quran_settings_provider.dart';

/// Content Settings Modal - Translation selection for Ayah and Word by Word views
class ContentSettingsModal extends StatefulWidget {
  final VoidCallback? onClose;

  const ContentSettingsModal({super.key, this.onClose});

  @override
  State<ContentSettingsModal> createState() => _ContentSettingsModalState();

  /// Show as modal bottom sheet
  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ContentSettingsModal(),
    );
  }
}

class _ContentSettingsModalState extends State<ContentSettingsModal> {
  final TranslationService _translationService = TranslationService();

  String _selectedAyahTranslation = 'ur.junagarhi';
  String _selectedWbwTranslation = 'wbw_urdu';

  List<QuranTranslation> _bundledTranslations = [];
  List<QuranTranslation> _downloadedTranslations = [];
  List<QuranTranslation> _onlineTranslations = [];

  bool _isLoadingOnline = false;
  bool _showAllOnline = false;
  Map<String, bool> _downloadingIds = {};
  int _onlineListLimit = 20;

  @override
  void initState() {
    super.initState();
    _loadTranslations();
  }

  Future<void> _loadTranslations() async {
    // Load selected translations
    _selectedAyahTranslation = await _translationService
        .getSelectedAyahTranslation();
    _selectedWbwTranslation = await _translationService
        .getSelectedWbwTranslation();

    // Load bundled
    _bundledTranslations = QuranTranslation.bundledTranslations.toList();

    // Load downloaded
    final all = await _translationService.getAllTranslations();
    _downloadedTranslations = all
        .where((t) => t.source == TranslationSource.downloaded)
        .toList();

    if (mounted) setState(() {});
  }

  Future<void> _loadOnlineTranslations() async {
    if (_isLoadingOnline) return;

    setState(() => _isLoadingOnline = true);

    final online = await _translationService.fetchOnlineTranslations();

    // Filter out bundled and downloaded
    final bundledIds = _bundledTranslations.map((t) => t.identifier).toSet();
    final downloadedIds = _downloadedTranslations
        .map((t) => t.identifier)
        .toSet();

    _onlineTranslations = online
        .where(
          (t) =>
              !bundledIds.contains(t.identifier) &&
              !downloadedIds.contains(t.identifier),
        )
        .toList();

    if (mounted) setState(() => _isLoadingOnline = false);
  }

  Future<void> _downloadTranslation(QuranTranslation translation) async {
    setState(() => _downloadingIds[translation.identifier] = true);

    final success = await _translationService.downloadTranslation(
      translation.identifier,
    );

    if (success) {
      _downloadedTranslations.add(
        QuranTranslation(
          identifier: translation.identifier,
          name: translation.name,
          englishName: translation.englishName,
          language: translation.language,
          languageName: translation.languageName,
          source: TranslationSource.downloaded,
        ),
      );
      _onlineTranslations.removeWhere(
        (t) => t.identifier == translation.identifier,
      );
    }

    if (mounted) {
      setState(() => _downloadingIds.remove(translation.identifier));
    }
  }

  Future<void> _selectAyahTranslation(String identifier) async {
    await Provider.of<QuranSettingsProvider>(
      context,
      listen: false,
    ).setAyahTranslation(identifier);
    setState(() => _selectedAyahTranslation = identifier);
  }

  Future<void> _selectWbwTranslation(String identifier) async {
    await Provider.of<QuranSettingsProvider>(
      context,
      listen: false,
    ).setWbwTranslation(identifier);
    setState(() => _selectedWbwTranslation = identifier);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final preset = themeProvider.currentPreset;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: preset.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: preset.textSecondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Content Settings',
              style: TextStyle(
                color: preset.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Divider(color: preset.textSecondary.withValues(alpha: 0.2)),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ayah Translation Section
                  _buildSectionHeader('Ayah Translation', preset),
                  const SizedBox(height: 8),
                  _buildSelectedTranslation(
                    _getTranslationName(_selectedAyahTranslation),
                    preset,
                  ),
                  const SizedBox(height: 12),

                  // Bundled translations
                  _buildSubHeader('Offline Translations', preset),
                  ...(_bundledTranslations.map(
                    (t) => _buildTranslationTile(
                      t,
                      isSelected: t.identifier == _selectedAyahTranslation,
                      onTap: () => _selectAyahTranslation(t.identifier),
                      preset: preset,
                    ),
                  )),

                  // Downloaded translations
                  if (_downloadedTranslations.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _buildSubHeader('Downloaded', preset),
                    ...(_downloadedTranslations.map(
                      (t) => _buildTranslationTile(
                        t,
                        isSelected: t.identifier == _selectedAyahTranslation,
                        onTap: () => _selectAyahTranslation(t.identifier),
                        preset: preset,
                      ),
                    )),
                  ],

                  // Online translations
                  const SizedBox(height: 8),
                  _buildOnlineSection(preset),

                  const SizedBox(height: 24),
                  Divider(color: preset.textSecondary.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),

                  // Word By Word Section
                  _buildSectionHeader('Word By Word', preset),
                  const SizedBox(height: 8),
                  _buildSelectedTranslation(
                    _getWbwTranslationName(_selectedWbwTranslation),
                    preset,
                  ),
                  const SizedBox(height: 12),

                  ...(QuranTranslation.wordByWordTranslations.map(
                    (t) => _buildTranslationTile(
                      t,
                      isSelected: t.identifier == _selectedWbwTranslation,
                      onTap: () => _selectWbwTranslation(t.identifier),
                      preset: preset,
                    ),
                  )),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, dynamic preset) {
    return Text(
      title,
      style: TextStyle(
        color: preset.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildSubHeader(String title, dynamic preset) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: preset.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildSelectedTranslation(String name, dynamic preset) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: preset.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: preset.primary),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: preset.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                color: preset.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationTile(
    QuranTranslation translation, {
    required bool isSelected,
    required VoidCallback onTap,
    required dynamic preset,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? preset.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? preset.primary
                : preset.textSecondary.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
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
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: preset.primary,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    translation.englishName,
                    style: TextStyle(
                      color: preset.textPrimary,
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  Text(
                    translation.languageName,
                    style: TextStyle(color: preset.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            if (translation.source == TranslationSource.bundled)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: preset.textSecondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Offline',
                  style: TextStyle(color: preset.textSecondary, fontSize: 10),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOnlineSection(dynamic preset) {
    if (!_showAllOnline && _onlineTranslations.isEmpty) {
      return TextButton.icon(
        onPressed: () {
          setState(() => _showAllOnline = true);
          _loadOnlineTranslations();
        },
        icon: Icon(
          Icons.cloud_download_outlined,
          color: preset.primary,
          size: 18,
        ),
        label: Text(
          'Browse More Translations',
          style: TextStyle(color: preset.primary, fontSize: 13),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSubHeader('Available Online', preset),

        if (_isLoadingOnline)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: CircularProgressIndicator(color: preset.primary),
            ),
          )
        else
          ...(_onlineTranslations
              .take(_onlineListLimit)
              .map((t) => _buildOnlineTranslationTile(t, preset))),

        if (_onlineTranslations.length > _onlineListLimit)
          TextButton(
            onPressed: () {
              setState(() => _onlineListLimit += 50);
            },
            child: Text(
              'Show ${_onlineTranslations.length - _onlineListLimit} more...',
              style: TextStyle(color: preset.primary, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildOnlineTranslationTile(
    QuranTranslation translation,
    dynamic preset,
  ) {
    final isDownloading = _downloadingIds[translation.identifier] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: preset.textSecondary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  translation.englishName,
                  style: TextStyle(color: preset.textPrimary, fontSize: 13),
                ),
                Text(
                  '${translation.name} · ${translation.language}',
                  style: TextStyle(color: preset.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          if (isDownloading)
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: preset.primary,
              ),
            )
          else
            IconButton(
              onPressed: () => _downloadTranslation(translation),
              icon: Icon(
                Icons.download_outlined,
                color: preset.primary,
                size: 20,
              ),
              constraints: const BoxConstraints(),
              padding: EdgeInsets.zero,
            ),
        ],
      ),
    );
  }

  String _getTranslationName(String identifier) {
    // Check bundled
    for (final t in _bundledTranslations) {
      if (t.identifier == identifier)
        return '${t.englishName} - ${t.languageName}';
    }
    // Check downloaded
    for (final t in _downloadedTranslations) {
      if (t.identifier == identifier)
        return '${t.englishName} - ${t.languageName}';
    }
    return identifier;
  }

  String _getWbwTranslationName(String identifier) {
    for (final t in QuranTranslation.wordByWordTranslations) {
      if (t.identifier == identifier) return t.englishName;
    }
    return identifier;
  }
}
