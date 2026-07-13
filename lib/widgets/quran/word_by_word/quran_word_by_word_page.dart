import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../services/quran_database_service.dart';
import '../../../../providers/quran_settings_provider.dart';
import '../../../../services/translation_service.dart';

import '../../../../models/word_by_word_entity.dart';
import '../../../../models/quran_script_config.dart';
import 'ayah_word_by_word_item.dart';

import 'dart:async';
import '../../../controllers/auto_scroll_controller.dart';

class QuranWordByWordPage extends StatefulWidget {
  final int pageNumber;
  final QuranDatabaseService dbService;
  final QuranScriptType scriptType;
  final AutoScrollController? autoScrollController;
  final int? highlightSurah;
  final int? highlightAyah;

  const QuranWordByWordPage({
    super.key,
    required this.pageNumber,
    required this.dbService,
    required this.scriptType,
    this.autoScrollController,
    this.highlightSurah,
    this.highlightAyah,
  });

  @override
  State<QuranWordByWordPage> createState() => _QuranWordByWordPageState();
}

class _QuranWordByWordPageState extends State<QuranWordByWordPage>
    with AutomaticKeepAliveClientMixin {
  late Future<List<AyahWordByWordData>> _dataFuture;
  final ScrollController _scrollController = ScrollController();

  String? _currentWbwId;
  String? _currentAyahTranslationId;
  String? _currentTafsirId;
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
      final step = speed * 2;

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

    // Initial load or update when setting changes
    if (_currentWbwId != settings.wbwTranslationId ||
        _currentAyahTranslationId != settings.ayahTranslationId ||
        _currentTafsirId != settings.selectedTafsirId) {
      _currentWbwId = settings.wbwTranslationId;
      _currentAyahTranslationId = settings.ayahTranslationId;
      _currentTafsirId = settings.selectedTafsirId;
      _dataFuture = _loadPageData();
    }
  }

  // Helper to access settings quickly
  QuranSettingsProvider get settings =>
      Provider.of<QuranSettingsProvider>(context, listen: false);

  Future<List<AyahWordByWordData>> _loadPageData() async {
    // 1. Get Page Info
    final ayahs = await widget.dbService.getAyahsForPage(widget.pageNumber);
    if (ayahs.isEmpty) return [];

    // 2. Extract unique Surah/Ayah pairs
    final uniqueAyahs = <String, AyahKey>{};
    for (final ayah in ayahs) {
      final key = '${ayah.sura}:${ayah.ayah}';
      if (!uniqueAyahs.containsKey(key)) {
        uniqueAyahs[key] = AyahKey(ayah.sura, ayah.ayah);
      }
    }

    // 3. Get selected WBW translation language
    final wbwId = _currentWbwId ?? 'wbw_urdu';
    String column = 'ur'; // Default
    if (wbwId == 'wbw_english') column = 'en';
    if (wbwId == 'wbw_bangla') column = 'bn';
    if (wbwId == 'wbw_indonesian') column = 'in';

    // 4. Batch load words for all ayahs
    final keys = uniqueAyahs.values
        .map((k) => {'surah': k.surah, 'ayah': k.ayah})
        .toList();

    final allWordsRaw = await widget.dbService.getWordsForAyahs(keys);

    // Group words by Ayah
    final wordsByAyah = <String, List<WordByWordEntity>>{};
    for (final map in allWordsRaw) {
      final s = map['sura'] as int;
      final a = map['ayah'] as int;
      final key = '$s:$a';
      if (!wordsByAyah.containsKey(key)) wordsByAyah[key] = [];
      wordsByAyah[key]!.add(WordByWordEntity.fromMap(map, column));
    }

    // Services
    final translationService = TranslationService();
    final tafsirService = settings.tafsirService;
    final translationId = _currentAyahTranslationId ?? 'ur.junagarhi';
    final tafsirId = _currentTafsirId;

    // 5. Build result list
    final result = <AyahWordByWordData>[];

    for (final ayahKey in uniqueAyahs.values) {
      final key = '${ayahKey.surah}:${ayahKey.ayah}';
      final words = wordsByAyah[key] ?? [];

      // Fetch Full Translation
      String fullTranslation = '';
      try {
        fullTranslation = await translationService.getAyahTranslationText(
          translationId,
          ayahKey.surah,
          ayahKey.ayah,
        );
      } catch (e) {
        fullTranslation = 'Translation not available';
      }

      // Fetch Tafsir if enabled
      String? tafsir;
      if (tafsirId != null) {
        try {
          tafsir = await tafsirService.getTafsirForAyah(
            ayahKey.surah,
            ayahKey.ayah,
            tafsirId,
          );
        } catch (e) {
          debugPrint('Error fetching tafsir: $e');
        }
      }

      result.add(
        AyahWordByWordData(
          ayahKey.surah,
          ayahKey.ayah,
          words,
          fullTranslation,
          tafsir,
        ),
      );
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final preset = themeProvider.currentPreset;

    return FutureBuilder<List<AyahWordByWordData>>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: preset.primary),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "No content",
                  style: TextStyle(color: preset.textSecondary),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _dataFuture = _loadPageData();
                    });
                  },
                  child: Text("Retry", style: TextStyle(color: preset.primary)),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.only(top: 80, bottom: 80),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final item = snapshot.data![index];
            final isHighlight =
                widget.highlightSurah == item.surah &&
                widget.highlightAyah == item.ayah;

            return AyahWordByWordItem(
              surah: item.surah,
              ayah: item.ayah,
              words: item.words,
              preset: preset,
              isHighlight: isHighlight,
              fullTranslation: item.fullTranslation,
              tafsir: item.tafsir,
            );
          },
        );
      },
    );
  }
}

class AyahKey {
  final int surah;
  final int ayah;
  AyahKey(this.surah, this.ayah);
}

class AyahWordByWordData {
  final int surah;
  final int ayah;
  final List<WordByWordEntity> words;
  final String? fullTranslation;
  final String? tafsir;

  AyahWordByWordData(
    this.surah,
    this.ayah,
    this.words, [
    this.fullTranslation,
    this.tafsir,
  ]);
}
