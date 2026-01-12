import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../services/quran_database_service.dart';
import '../../../../providers/quran_settings_provider.dart';
import '../../../../services/translation_service.dart';
import 'ayah_by_ayah_item.dart';

import 'dart:async';
import '../../../controllers/auto_scroll_controller.dart';

class QuranAyahByAyahPage extends StatefulWidget {
  final int pageNumber;
  final QuranDatabaseService dbService;
  final AutoScrollController? autoScrollController;

  const QuranAyahByAyahPage({
    super.key,
    required this.pageNumber,
    required this.dbService,
    this.autoScrollController,
  });

  @override
  State<QuranAyahByAyahPage> createState() => _QuranAyahByAyahPageState();
}

class _QuranAyahByAyahPageState extends State<QuranAyahByAyahPage>
    with AutomaticKeepAliveClientMixin {
  late Future<List<AyahByAyahData>> _dataFuture;
  final ScrollController _scrollController = ScrollController();
  String? _currentTranslationId;
  Timer? _autoScrollTimer;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    widget.autoScrollController?.addListener(_onAutoScrollChanged);
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    widget.autoScrollController?.removeListener(_onAutoScrollChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onAutoScrollChanged() {
    final controller = widget.autoScrollController;
    if (controller == null || !mounted) return;

    if (controller.isActive) {
      _startAutoScroll();
    } else {
      _stopAutoScroll();
    }
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 50), (
      timer,
    ) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (!_scrollController.hasClients) return;

      final currentOffset = _scrollController.offset;
      final maxOffset = _scrollController.position.maxScrollExtent;
      final speed = widget.autoScrollController?.speed ?? 1.0;
      final step = speed * 2; // Pixels per 50ms

      if (currentOffset >= maxOffset) {
        timer.cancel();
        widget.autoScrollController?.setActive(false);
      } else {
        _scrollController.jumpTo(currentOffset + step);
      }
    });
  }

  void _stopAutoScroll() {
    _autoScrollTimer?.cancel();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = Provider.of<QuranSettingsProvider>(context);

    if (_currentTranslationId != settings.ayahTranslationId) {
      _currentTranslationId = settings.ayahTranslationId;
      _dataFuture = _loadPageData();
    }
  }

  Future<List<AyahByAyahData>> _loadPageData() async {
    // 1. Get Page Info (glyphs) to know which ayahs are on this page
    final pageData = await widget.dbService.getPageData(widget.pageNumber);
    if (pageData.glyphs.isEmpty) return [];

    // 2. Extract unique Surah/Ayah pairs
    final uniqueAyahs = <String, Map<String, int>>{};
    for (final glyph in pageData.glyphs) {
      final key = '${glyph.suraNumber}:${glyph.ayahNumber}';
      if (!uniqueAyahs.containsKey(key)) {
        uniqueAyahs[key] = {
          'surah': glyph.suraNumber,
          'ayah': glyph.ayahNumber,
        };
      }
    }

    // 3. Prepare Batch Keys
    final keys = uniqueAyahs.values.toList();

    // 4. Batch Load Arabic Text
    final arabicTexts = await widget.dbService.getAyahTextForAyahs(keys);
    final arabicTextMap = {
      for (var t in arabicTexts) '${t.sura}:${t.ayah}': t.text,
    };

    // 5. Batch Load Translation
    final translationService =
        TranslationService(); // Helper to get translation text
    final translationId = _currentTranslationId ?? 'ur.junagarhi'; // Default

    final result = <AyahByAyahData>[];

    for (final keyMap in keys) {
      final s = keyMap['surah']!;
      final a = keyMap['ayah']!;
      final key = '$s:$a';

      final arabic = arabicTextMap[key] ?? '';

      // Fetch Translation
      String translation = '';
      try {
        translation = await translationService.getAyahTranslationText(
          translationId,
          s,
          a,
        );
      } catch (e) {
        translation = 'Translation not available';
      }

      result.add(AyahByAyahData(s, a, arabic, translation));
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final preset = themeProvider.currentPreset;

    return FutureBuilder<List<AyahByAyahData>>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: preset.primary),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              "No content",
              style: TextStyle(color: preset.textSecondary),
            ),
          );
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.only(
            top: 80,
            bottom: 80, // Content padding for bars
            left: 16,
            right: 16,
          ),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final item = snapshot.data![index];
            return AyahByAyahItem(
              surah: item.surah,
              ayah: item.ayah,
              arabicText: item.arabicText,
              translation: item.translation,
              preset: preset,
            );
          },
        );
      },
    );
  }
}

class AyahByAyahData {
  final int surah;
  final int ayah;
  final String arabicText;
  final String translation;

  AyahByAyahData(this.surah, this.ayah, this.arabicText, this.translation);
}
