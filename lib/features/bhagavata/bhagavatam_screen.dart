import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/temple_theme.dart';
import '../../services/audio/bhagavatam_speech_engine.dart';
import '../../services/preferences/preferences_service.dart';
import '../../services/wisdom/srimad_bhagavatam_service.dart';
import '../../widgets/highlighted_chant_text.dart';

/// Full Sacred Explorer & Reciter for Srimad Bhagavatam (12 Skandhas, 335 Adhyayas).
/// Features authentic conjunction (Sandhi/Samasa) speech synthesis, emotional Bhava intonation,
/// continuous Parayana mode, speed control, complete Adhyaya catalog, and persisted preferences.
class BhagavatamScreen extends StatefulWidget {
  final int initialSkandha;
  final int? initialAdhyaya;

  const BhagavatamScreen({
    super.key,
    this.initialSkandha = 1,
    this.initialAdhyaya,
  });

  @override
  State<BhagavatamScreen> createState() => _BhagavatamScreenState();
}

class _BhagavatamScreenState extends State<BhagavatamScreen> with SingleTickerProviderStateMixin {
  late int _selectedSkandhaNumber;
  late final TabController _tabController;
  final BhagavatamSpeechEngine _speechEngine = BhagavatamSpeechEngine.instance;
  String? _currentlyPlayingId;
  bool _isContinuousParayana = false;
  bool _isMemorizeMode = false;
  int? _activeChantSegment;
  bool _isChantRepeatGap = false;
  double _chantRateMultiplier = 1.0;
  bool _showAdhyayasList = false;
  BhagavatamAdhyaya? _activeAdhyaya;
  bool _isLoadingChapter = false;
  List<BhagavatamShloka> _chapterShlokas = [];
  int _visibleChapterLimit = 15;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  static String _tr(String key, String lang) {
    final isKn = lang == 'kn';
    final isTe = lang == 'te';
    final isHi = lang == 'hi' || lang == 'mr';
    final isTa = lang == 'ta';
    final isMl = lang == 'ml';

    switch (key) {
      case 'appbar_title':
        if (isKn) return 'ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾಪುರಾಣ';
        if (isTe) return 'శ్రీమద్భాగవత మహాపురాణము';
        if (isHi) return 'श्रीमद्भागवत महापुराण';
        if (isTa) return 'ஸ்ரீமத் பாகவத மகாபுராணம்';
        if (isMl) return 'ശ്രീമദ്ഭാഗവത മഹാപുരാണം';
        return 'Śrīmad Bhāgavata Mahāpurāṇa';
      case 'appbar_sub':
        if (isKn) return 'ದ್ವಾದಶ ಸ್ಕಂಧಗಳು • ೩೩೫ ಅಧ್ಯಾಯಗಳು • ೧೮,೦೦೦ ಶ್ಲೋಕಗಳು';
        if (isTe) return 'ద్వాదశ స్కంధములు • 335 అధ్యాయాలు • 18,000 శ్లోకాలు';
        if (isHi) return 'द्वादश स्कन्ध • ३३५ अध्याय • १८,००० श्लोक';
        if (isTa) return '12 ஸ்கந்தங்கள் • 335 அத்தியாயங்கள் • 18,000 சுலோகங்கள்';
        if (isMl) return '12 സ്കന്ധങ്ങൾ • 335 അധ്യായങ്ങൾ • 18,000 ശ്ലോകങ്ങൾ';
        return '12 Cantos • 335 Chapters • 18,000 Verses';
      case 'verses_suffix':
        if (isKn) return 'ಶ್ಲೋಕಗಳು';
        if (isTe) return 'శ్లోకాలు';
        if (isHi) return 'श्लोक';
        if (isTa) return 'சுலோகங்கள்';
        if (isMl) return 'ശ്ലോകങ്ങൾ';
        return 'Verses';
      case 'chapters_suffix':
        if (isKn) return 'ಅಧ್ಯಾಯಗಳು';
        if (isTe) return 'అధ్యాయాలు';
        if (isHi) return 'अध्याय';
        if (isTa) return 'அத்தியாயங்கள்';
        if (isMl) return 'അധ്യായങ്ങൾ';
        return 'Chapters';
      case 'search_hint':
        if (isKn) return 'ಅಧ್ಯಾಯ, ಪ್ರಸಂಗ ಅಥವಾ ಶ್ಲೋಕ ಹುಡುಕಿ...';
        if (isTe) return 'అధ్యాయం, ప్రసంగం లేదా శ్లోకం వెతకండి...';
        if (isHi) return 'अध्याय, प्रसंग या श्लोक खोजें...';
        if (isTa) return 'அத்தியாயம் அல்லது சுலோகம் தேடுங்கள்...';
        if (isMl) return 'അധ്യായം അല്ലെങ്കിൽ ശ്ലോകം തിരയുക...';
        return 'Search chapter, topic, or verse...';
      case 'tab_verses':
        if (isKn) return 'ಪವಿತ್ರ ಶ್ಲೋಕಗಳು';
        if (isTe) return 'పవిత్ర శ్లోకాలు';
        if (isHi) return 'पावन श्लोक';
        if (isTa) return 'புனித சுலோகங்கள்';
        if (isMl) return 'പാവന ശ്ലോകങ്ങൾ';
        return 'Parayana Verses';
      case 'tab_chapters':
        if (isKn) return 'ಸಮಸ್ತ ಅಧ್ಯಾಯಗಳು';
        if (isTe) return 'అన్ని అధ్యాయాలు';
        if (isHi) return 'समस्त अध्याय';
        if (isTa) return 'அனைத்து அத்தியாயங்கள்';
        if (isMl) return 'എല്ലാ അധ്യായങ്ങളും';
        return 'All Chapters';
      case 'chant_all':
        if (isKn) return 'ನಿರಂತರ ಪಾರಾಯಣ';
        if (isTe) return 'నిరంతర పారాయణం';
        if (isHi) return 'निरंतर पारायण';
        if (isTa) return 'தொடர் பாராயணம்';
        if (isMl) return 'നിരന്തര പാരായണം';
        return 'Chant All';
      case 'stop_parayana':
        if (isKn) return 'ಪಾರಾಯಣ ನಿಲ್ಲಿಸಿ';
        if (isTe) return 'పారాయణం ఆపండి';
        if (isHi) return 'पारायण रोकें';
        return 'Stop Parayana';
      case 'parayana_badge':
        if (isKn) return 'ಪಾರಾಯಣ';
        if (isTe) return 'పారాయణం';
        if (isHi) return 'पारायण';
        return 'Parayana';
      case 'meaning_title':
        if (isKn) return 'ದೈವಿಕ ಭಾವಾರ್ಥ';
        if (isTe) return 'దివ్య భావార్ధము';
        if (isHi) return 'दिव्य भावार्थ';
        if (isTa) return 'தெய்வீக பொருள்';
        if (isMl) return 'ദിവ്യ സാരം';
        return 'Sacred Meaning';
      case 'listen_meaning':
        if (isKn) return 'ಭಾವಾರ್ಥ ಆಲಿಸಿ';
        if (isTe) return 'భావార్ధం వినండి';
        if (isHi) return 'भावार्थ सुनें';
        if (isTa) return 'பொருளைக் கேளுங்கள்';
        if (isMl) return 'അർത്ഥം കേൾക്കുക';
        return 'Listen Meaning';
      case 'stop':
        if (isKn) return 'ನಿಲ್ಲಿಸಿ';
        if (isTe) return 'ఆపండి';
        if (isHi) return 'रोकें';
        return 'Stop';
      case 'chant_verse':
        if (isKn) return 'ಶ್ಲೋಕ ಪಠಣ ಆಲಿಸಿ (ಸಂಧಿ ಶುದ್ಧ)';
        if (isTe) return 'శ్లోక పఠనం వినండి (సంధి శుద్ధ)';
        if (isHi) return 'श्लोक पठन सुनें (संधि शुद्ध)';
        if (isTa) return 'சுலோகம் கேளுங்கள் (வேத ஒலி)';
        if (isMl) return 'ശ്ലോക പാരായണം കേൾക്കുക';
        return 'Chant Verse (Vedic Meter)';
      case 'stop_chant':
        if (isKn) return 'ಪಠಣ ನಿಲ್ಲಿಸಿ';
        if (isTe) return 'పఠనం ఆపండి';
        if (isHi) return 'पठन रोकें';
        return 'Stop Recitation';
      case 'copied':
        if (isKn) return 'ಭಾಗವತ ಶ್ಲೋಕ ನಕಲಿಸಲಾಗಿದೆ';
        if (isTe) return 'భాగవత శ్లోకం కాపీ చేయబడింది';
        if (isHi) return 'भागवत श्लोक कॉपी किया गया';
        return 'Bhagavatam verse copied to clipboard';
      case 'chapter_upcoming':
        if (isKn) return 'ವಿವರಗಳು ಶೀಘ್ರದಲ್ಲೇ ಲಭ್ಯವಾಗಲಿವೆ';
        if (isTe) return 'వివరాలు త్వరలో అందుబాటులో ఉంటాయి';
        if (isHi) return 'विवरण शीघ्र ही उपलब्ध होगा';
        return 'Detailed verses will be added soon';
      case 'back_chapters':
        if (isKn) return 'ಎಲ್ಲಾ ಅಧ್ಯಾಯಗಳಿಗೆ ಹಿಂತಿರುಗಿ';
        if (isTe) return 'అన్ని అధ్యాయాలకు తిరిగి వెళ్ళండి';
        if (isHi) return 'सभी अध्यायों पर लौटें';
        return 'Back to All Chapters';
      case 'loading_chapter':
        if (isKn) return 'ಅಧ್ಯಾಯದ ಶ್ಲೋಕಗಳನ್ನು ತರಲಾಗುತ್ತಿದೆ...';
        if (isTe) return 'అధ్యాయం శ్లోకాలను లోడ్ చేస్తోంది...';
        if (isHi) return 'अध्याय के श्लोक लोड हो रहे हैं...';
        return 'Loading chapter verses...';
      case 'load_more':
        if (isKn) return 'ಇನ್ನಷ್ಟು ಶ್ಲೋಕಗಳನ್ನು ತೋರಿಸಿ';
        if (isTe) return 'మరిన్ని శ్లోకాలు చూపు';
        if (isHi) return 'और श्लोक दिखाएं';
        return 'Load More Verses';
      case 'retry_chapter':
        if (isKn) return 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ (Retry)';
        if (isTe) return 'మళ్ళీ ప్రయత్నించండి';
        if (isHi) return 'पुनः प्रयास करें';
        return 'Retry Loading Verses';
      case 'browse_chapters':
        if (isKn) return 'ಎಲ್ಲಾ ಅಧ್ಯಾಯಗಳನ್ನು ಓದಿ';
        if (isTe) return 'అన్ని అధ్యాయాలను చదవండి';
        if (isHi) return 'सभी अध्याय पढ़ें';
        return 'Browse Chapters & Verses';
      case 'quick_nav_title':
        if (isKn) return '✨ ಪ್ರಸಿದ್ಧ ಪಾರಾಯಣ ಪ್ರಕರಣಗಳು';
        if (isTe) return '✨ ప్రసిద్ధ పారాయణ ఘట్టాలు';
        if (isHi) return '✨ प्रसिद्ध पारायण प्रसंग';
        if (isTa) return '✨ முக்கிய பாராயண பகுதிகள்';
        if (isMl) return '✨ പ്രധാന പാരായണ ഭാഗങ്ങൾ';
        return '✨ Celebrated Parayana Sections';
      case 'no_matches':
        if (isKn) return 'ಹುಡುಕಾಟಕ್ಕೆ ಹೊಂದುವ ಶ್ಲೋಕ ಅಥವಾ ಅಧ್ಯಾಯ ಕಂಡುಬಂದಿಲ್ಲ.';
        if (isTe) return 'శోధనకు సరిపోయే శ్లోకం లేదా అధ్యాయం కనుగొనబడలేదు.';
        if (isHi) return 'खोज से मेल खाता कोई श्लोक या अध्याय नहीं मिला।';
        return 'No matching verse or chapter found in this Canto.';
      case 'now_chanting':
        if (isKn) return 'ಈಗ ಪಠಿಸಲಾಗುತ್ತಿದೆ';
        if (isTe) return 'ఇప్పుడు పఠిస్తున్నారు';
        if (isHi) return 'अभी पाठ हो रहा है';
        return 'Now Chanting';
      default:
        return '';
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedSkandhaNumber = widget.initialSkandha.clamp(1, 12);
    _tabController = TabController(
      length: 12,
      vsync: this,
      initialIndex: _selectedSkandhaNumber - 1,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final newSkandha = _tabController.index + 1;
        if (_selectedSkandhaNumber != newSkandha) {
          setState(() {
            _selectedSkandhaNumber = newSkandha;
            _activeAdhyaya = null;
            _chapterShlokas = [];
            _isLoadingChapter = false;
            _visibleChapterLimit = 15;
          });
          if (mounted) {
            context.read<PreferencesService>().setBhagavatamLastSkandha(newSkandha);
          }
        }
      }
    });
    _speechEngine.init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final prefs = context.read<PreferencesService>();
      final lang = prefs.getSelectedLanguage();
      if (widget.initialAdhyaya != null) {
        final chapters = SrimadBhagavatamService.getAdhyayasForSkandha(_selectedSkandhaNumber);
        final match = chapters.where((a) => a.adhyaya == widget.initialAdhyaya).toList();
        if (match.isNotEmpty) {
          _openAdhyaya(match.first, lang);
          return;
        }
      }
      prefs.setBhagavatamLastSkandha(_selectedSkandhaNumber);
    });
  }

  @override
  void dispose() {
    _isContinuousParayana = false;
    _tabController.dispose();
    _speechEngine.stop();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _stopAudio() async {
    _isContinuousParayana = false;
    await _speechEngine.stop();
    if (mounted) {
      setState(() {
        _currentlyPlayingId = null;
        _activeChantSegment = null;
        _isChantRepeatGap = false;
      });
    }
  }

  Future<void> _toggleChantVerse(
    BhagavatamShloka shloka,
    String lang, {
    List<BhagavatamShloka>? parayanaQueue,
  }) async {
    if (_currentlyPlayingId == shloka.id && parayanaQueue == null) {
      await _stopAudio();
      return;
    }

    setState(() {
      _currentlyPlayingId = shloka.id;
      _activeChantSegment = 0;
      _isChantRepeatGap = false;
    });
    await _speechEngine.chantVerse(
      id: shloka.id,
      verseText: shloka.getVerse(lang),
      targetLang: lang,
      rateMultiplier: _chantRateMultiplier,
      repeatCount: _isMemorizeMode ? 2 : 1,
      repeatPauseMs: _isMemorizeMode ? 2200 : 0,
      onSegmentChanged: (segIdx, _, __, isGap) {
        if (!mounted || _currentlyPlayingId != shloka.id) return;
        setState(() {
          _activeChantSegment = segIdx;
          _isChantRepeatGap = isGap;
        });
      },
      onComplete: () {
        if (!mounted) return;
        if (_isContinuousParayana && parayanaQueue != null) {
          final currentIdx = parayanaQueue.indexWhere((s) => s.id == shloka.id);
          if (currentIdx != -1 && currentIdx + 1 < parayanaQueue.length) {
            _toggleChantVerse(
              parayanaQueue[currentIdx + 1],
              lang,
              parayanaQueue: parayanaQueue,
            );
            return;
          }
        }
        setState(() {
          _isContinuousParayana = false;
          _currentlyPlayingId = null;
          _activeChantSegment = null;
          _isChantRepeatGap = false;
        });
      },
    );
  }

  Future<void> _toggleContinuousParayana(
    List<BhagavatamShloka> verses,
    String lang,
  ) async {
    if (_isContinuousParayana) {
      await _stopAudio();
      return;
    }
    if (verses.isEmpty) return;
    _isContinuousParayana = true;
    await _toggleChantVerse(verses.first, lang, parayanaQueue: verses);
  }

  Future<void> _openAdhyaya(BhagavatamAdhyaya adhyaya, String lang) async {
    HapticFeedback.lightImpact();
    _isContinuousParayana = false;
    if (_currentlyPlayingId != null) {
      _speechEngine.stop();
    }
    if (mounted) {
      context.read<PreferencesService>().setBhagavatamLastSkandha(
            adhyaya.skandha,
            adhyayaNumber: adhyaya.adhyaya,
          );
    }
    setState(() {
      _currentlyPlayingId = null;
      _activeAdhyaya = adhyaya;
      _showAdhyayasList = false;
      _chapterShlokas = List<BhagavatamShloka>.from(adhyaya.shlokas);
      _visibleChapterLimit = 15;
      _isLoadingChapter = true;
    });

    final loaded = await SrimadBhagavatamService.fetchAdhyayaShlokas(
      skandha: adhyaya.skandha,
      adhyaya: adhyaya.adhyaya,
    );

    if (!mounted ||
        _activeAdhyaya?.skandha != adhyaya.skandha ||
        _activeAdhyaya?.adhyaya != adhyaya.adhyaya) {
      return;
    }

    setState(() {
      _chapterShlokas = loaded.isNotEmpty ? loaded : List<BhagavatamShloka>.from(adhyaya.shlokas);
      _isLoadingChapter = false;
    });

    if (lang != 'en' && lang != 'sa' && _chapterShlokas.isNotEmpty) {
      _localizeVisibleBatch(adhyaya, lang, endIdx: _visibleChapterLimit);
    }
  }

  Future<void> _localizeVisibleBatch(
    BhagavatamAdhyaya adhyaya,
    String lang, {
    required int endIdx,
  }) async {
    final limit = endIdx.clamp(0, _chapterShlokas.length);
    for (int i = 0; i < limit; i++) {
      if (!mounted ||
          _activeAdhyaya?.skandha != adhyaya.skandha ||
          _activeAdhyaya?.adhyaya != adhyaya.adhyaya) {
        return;
      }
      final current = _chapterShlokas[i];
      if (current.meaningByLang.containsKey(lang) && current.meaningByLang[lang]!.isNotEmpty) {
        continue;
      }
      final localized = await SrimadBhagavatamService.localizeShlokaMeaning(current, lang);
      if (!mounted ||
          _activeAdhyaya?.skandha != adhyaya.skandha ||
          _activeAdhyaya?.adhyaya != adhyaya.adhyaya) {
        return;
      }
      if (localized != current && i < _chapterShlokas.length && _chapterShlokas[i].id == current.id) {
        setState(() {
          _chapterShlokas[i] = localized;
        });
      }
    }
  }

  Future<void> _toggleNarrateMeaning(BhagavatamShloka shloka, String lang) async {
    final meaningId = '${shloka.id}_meaning';
    if (_currentlyPlayingId == meaningId) {
      await _stopAudio();
      return;
    }

    _isContinuousParayana = false;
    setState(() => _currentlyPlayingId = meaningId);
    final localizedShloka = (lang != 'en' && lang != 'sa' && (shloka.meaningByLang[lang]?.isEmpty ?? true))
        ? await SrimadBhagavatamService.localizeShlokaMeaning(shloka, lang)
        : shloka;
    if (!mounted || _currentlyPlayingId != meaningId) return;

    if (localizedShloka != shloka && _activeAdhyaya != null) {
      final idx = _chapterShlokas.indexWhere((s) => s.id == shloka.id);
      if (idx != -1) {
        setState(() => _chapterShlokas[idx] = localizedShloka);
      }
    }

    await _speechEngine.narrateMeaning(
      id: shloka.id,
      meaningText: localizedShloka.getMeaning(lang),
      targetLang: lang,
      rateMultiplier: _chantRateMultiplier,
      onComplete: () {
        if (mounted) setState(() => _currentlyPlayingId = null);
      },
    );
  }

  String _formatShareText(BhagavatamShloka shloka, String lang) {
    final localizedVerse = shloka.getVerse(lang);
    final localizedSection = localizedVerse != shloka.sanskrit ? '\n$localizedVerse\n' : '';
    return '📜 ${shloka.getReference(lang)}\n'
        '${shloka.significance != null ? "✨ ${shloka.significance}\n" : ""}\n'
        '${shloka.sanskrit}\n'
        '$localizedSection\n'
        '📖 ${_tr('meaning_title', lang)}:\n${shloka.getMeaning(lang)}\n\n'
        '— ${_tr('appbar_title', lang)} • Bhakti';
  }

  void _copyShloka(BhagavatamShloka shloka, String lang) {
    Clipboard.setData(ClipboardData(text: _formatShareText(shloka, lang)));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_tr('copied', lang)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareShloka(BhagavatamShloka shloka, String lang) {
    Share.share(_formatShareText(shloka, lang));
  }

  void _cycleChantSpeed() {
    HapticFeedback.selectionClick();
    setState(() {
      if (_chantRateMultiplier < 0.95) {
        _chantRateMultiplier = 1.0;
      } else if (_chantRateMultiplier < 1.1) {
        _chantRateMultiplier = 1.15;
      } else {
        _chantRateMultiplier = 0.85;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesService>();
    final currentLang = prefs.getSelectedLanguage();
    final fontSizeScale = prefs.getScriptureFontScale();
    final templeTheme = TempleTheme.fromId(prefs.getTempleThemeId());
    final currentSkandha = SrimadBhagavatamService.getSkandha(_selectedSkandhaNumber)!;
    final allSkandhaShlokas = SrimadBhagavatamService.getShlokasForSkandha(_selectedSkandhaNumber);
    final activeVerseSource = _activeAdhyaya != null ? _chapterShlokas : allSkandhaShlokas;
    final filteredShlokas = SrimadBhagavatamService.filterShlokas(
      activeVerseSource,
      _searchQuery,
      currentLang,
    );
    final skandhaAdhyayas = SrimadBhagavatamService.getAdhyayasForSkandha(_selectedSkandhaNumber);

    final filteredAdhyayas = _searchQuery.isEmpty
        ? skandhaAdhyayas
        : skandhaAdhyayas.where((a) {
            final t = a.getTitle(currentLang).toLowerCase();
            final th = a.getTheme(currentLang).toLowerCase();
            final q = _searchQuery.toLowerCase();
            return t.contains(q) || th.contains(q) || '${a.adhyaya}'.contains(q);
          }).toList();

    final dropdownValue = const ['kn', 'te', 'hi', 'ta', 'ml', 'mr', 'en'].contains(currentLang)
        ? currentLang
        : 'en';

    return Scaffold(
      backgroundColor: const Color(0xFFFBF8F2),
      appBar: AppBar(
        backgroundColor: templeTheme.primaryColor,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _tr('appbar_title', currentLang),
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _tr('appbar_sub', currentLang),
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFFFFE082),
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Font Size',
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            icon: Icon(
              fontSizeScale > 1.1 ? Icons.format_size_rounded : Icons.text_fields_rounded,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () {
              final nextScale = fontSizeScale == 1.0
                  ? 1.18
                  : fontSizeScale < 1.25
                      ? 1.32
                      : 1.0;
              prefs.setScriptureFontScale(nextScale);
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 10, left: 2),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.22),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white30, width: 0.8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: dropdownValue,
                isDense: true,
                dropdownColor: const Color(0xFF380710),
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white, size: 18),
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                items: const [
                  DropdownMenuItem(value: 'kn', child: Text('ಕನ್ನಡ')),
                  DropdownMenuItem(value: 'te', child: Text('తెలుగు')),
                  DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                  DropdownMenuItem(value: 'ta', child: Text('தமிழ்')),
                  DropdownMenuItem(value: 'ml', child: Text('മലയാളം')),
                  DropdownMenuItem(value: 'mr', child: Text('मराठी')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: (newLang) {
                  if (newLang != null) {
                    prefs.setSelectedLanguage(newLang);
                    if (_activeAdhyaya != null && newLang != 'en' && _chapterShlokas.isNotEmpty) {
                      _localizeVisibleBatch(
                        _activeAdhyaya!,
                        newLang,
                        endIdx: _visibleChapterLimit,
                      );
                    }
                  }
                },
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFFFFD700),
          indicatorWeight: 3.2,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          tabs: List.generate(12, (index) {
            final sNum = index + 1;
            final label = currentLang == 'kn'
                ? 'ಸ್ಕಂಧ $sNum'
                : currentLang == 'te'
                    ? 'స్కంధం $sNum'
                    : (currentLang == 'hi' || currentLang == 'mr')
                        ? 'स्कन्ध $sNum'
                        : 'Canto $sNum';
            return Tab(text: label);
          }),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 40),
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSkandhaHeroCard(currentSkandha, currentLang, templeTheme, fontSizeScale),
            const SizedBox(height: 12),
            // Search & Adhyaya/Shloka Filter Bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5DDD0), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                style: const TextStyle(fontSize: 13, color: Color(0xFF2C1810)),
                decoration: InputDecoration(
                  hintText: _tr('search_hint', currentLang),
                  hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Color(0xFF8B1E1E)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // View Toggle
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: !_showAdhyayasList ? const Color(0xFFFFF3E0) : Colors.white,
                      side: BorderSide(
                        color: !_showAdhyayasList ? const Color(0xFFB8860B) : const Color(0xFFD4C8B0),
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                    ),
                    onPressed: () => setState(() {
                      _showAdhyayasList = false;
                      _activeAdhyaya = null;
                    }),
                    icon: const Icon(Icons.menu_book_rounded, size: 16, color: Color(0xFF8B1E1E)),
                    label: Text(
                      _tr('tab_verses', currentLang),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF8B1E1E)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _showAdhyayasList ? const Color(0xFFFFF3E0) : Colors.white,
                      side: BorderSide(
                        color: _showAdhyayasList ? const Color(0xFFB8860B) : const Color(0xFFD4C8B0),
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                    ),
                    onPressed: () => setState(() {
                      _showAdhyayasList = true;
                      _activeAdhyaya = null;
                    }),
                    icon: const Icon(Icons.format_list_bulleted_rounded, size: 16, color: Color(0xFF8B1E1E)),
                    label: Text(
                      '${_tr('tab_chapters', currentLang)} (${currentSkandha.totalAdhyayas})',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF8B1E1E)),
                    ),
                  ),
                ),
              ],
            ),
            // Continuous Parayana + Chanting Speed Control Bar
            if (!_showAdhyayasList && filteredShlokas.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _isContinuousParayana ? const Color(0xFF7A1426) : const Color(0xFFFFFBF2),
                        foregroundColor: _isContinuousParayana ? Colors.white : const Color(0xFF7A1426),
                        side: const BorderSide(color: Color(0xFFD4AF37), width: 1.1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      onPressed: () => _toggleContinuousParayana(filteredShlokas, currentLang),
                      icon: Icon(
                        _isContinuousParayana ? Icons.stop_circle_rounded : Icons.playlist_play_rounded,
                        size: 18,
                      ),
                      label: Text(
                        _isContinuousParayana
                            ? _tr('stop_parayana', currentLang)
                            : '${_tr('chant_all', currentLang)} (${filteredShlokas.length})',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ActionChip(
                    backgroundColor: _isMemorizeMode ? const Color(0xFFE8F5E9) : const Color(0xFFFFF9ED),
                    side: BorderSide(
                      color: _isMemorizeMode ? const Color(0xFF2E7D32) : const Color(0xFFD4AF37),
                      width: 1,
                    ),
                    avatar: Icon(
                      Icons.repeat_rounded,
                      size: 14,
                      color: _isMemorizeMode ? const Color(0xFF1B5E20) : const Color(0xFF8B1E1E),
                    ),
                    label: Text(
                      '2x',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _isMemorizeMode ? const Color(0xFF1B5E20) : const Color(0xFF8B1E1E),
                      ),
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _isMemorizeMode = !_isMemorizeMode);
                    },
                  ),
                  const SizedBox(width: 6),
                  ActionChip(
                    backgroundColor: const Color(0xFFFFF9ED),
                    side: const BorderSide(color: Color(0xFFD4AF37), width: 1),
                    avatar: const Icon(Icons.speed_rounded, size: 15, color: Color(0xFF8B1E1E)),
                    label: Text(
                      '${_chantRateMultiplier}x',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF8B1E1E)),
                    ),
                    onPressed: _cycleChantSpeed,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            if (_showAdhyayasList) ...[
              if (filteredAdhyayas.isEmpty)
                _buildEmptySearchCard(currentLang)
              else
                ...filteredAdhyayas.map(
                  (adhyaya) => _buildAdhyayaCard(adhyaya, currentLang),
                ),
            ] else if (_activeAdhyaya != null) ...[
              _buildActiveAdhyayaHeader(_activeAdhyaya!, currentLang),
              const SizedBox(height: 10),
              if (_isLoadingChapter)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE0C475)),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF8B1E1E)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _tr('loading_chapter', currentLang),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B1818),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (filteredShlokas.isNotEmpty) ...[
                ...filteredShlokas.take(_visibleChapterLimit).map(
                      (shloka) => _buildShlokaCard(shloka, currentLang, fontSizeScale),
                    ),
                if (filteredShlokas.length > _visibleChapterLimit)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFF8E7),
                          side: const BorderSide(color: Color(0xFFD4AF37)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        onPressed: () {
                          final nextLimit = (_visibleChapterLimit + 20).clamp(0, filteredShlokas.length);
                          setState(() => _visibleChapterLimit = nextLimit);
                          if (currentLang != 'en' && currentLang != 'sa') {
                            _localizeVisibleBatch(_activeAdhyaya!, currentLang, endIdx: nextLimit);
                          }
                        },
                        icon: const Icon(Icons.expand_more_rounded, color: Color(0xFF8B1E1E)),
                        label: Text(
                          '${_tr('load_more', currentLang)} (${filteredShlokas.length - _visibleChapterLimit})',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF8B1E1E),
                          ),
                        ),
                      ),
                    ),
                  ),
              ] else if (!_isLoadingChapter) ...[
                _buildChapterOfflineFallbackCard(_activeAdhyaya!, currentSkandha, currentLang),
              ],
            ] else ...[
              if (filteredShlokas.isNotEmpty) ...[
                ...filteredShlokas.map(
                  (shloka) => _buildShlokaCard(shloka, currentLang, fontSizeScale),
                ),
              ] else if (_searchQuery.isNotEmpty) ...[
                _buildEmptySearchCard(currentLang),
              ] else ...[
                _buildSkandhaInfoOverview(currentSkandha, currentLang),
              ],
            ],
            const SizedBox(height: 20),
            _buildCelebratedParayanaNav(currentLang),
          ],
        ),
          ),
        ),
      ),
      bottomNavigationBar: _currentlyPlayingId != null
          ? _buildNowChantingBar(filteredShlokas, currentLang, templeTheme)
          : null,
    );
  }

  Widget _buildNowChantingBar(
    List<BhagavatamShloka> verses,
    String lang,
    TempleTheme theme,
  ) {
    final cleanId = _currentlyPlayingId?.replaceAll('_meaning', '') ?? '';
    final isMeaning = _currentlyPlayingId?.endsWith('_meaning') ?? false;
    final matching = verses.where((v) => v.id == cleanId).toList();
    final refLabel = matching.isNotEmpty ? matching.first.getReference(lang) : _tr('now_chanting', lang);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: theme.primaryColor,
          border: const Border(top: BorderSide(color: Color(0xFFD4AF37), width: 1.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.graphic_eq_rounded, color: Color(0xFFFFD700), size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMeaning ? _tr('meaning_title', lang) : _tr('now_chanting', lang),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFFE082),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    refLabel,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: _cycleChantSpeed,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFFFE082),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(44, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('${_chantRateMultiplier}x', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 6),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: const Color(0xFF2C0409),
                elevation: 0,
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: _stopAudio,
              icon: const Icon(Icons.stop_rounded, size: 16),
              label: Text(
                _tr('stop', lang),
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySearchCard(String lang) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8DDC0)),
      ),
      child: Text(
        _tr('no_matches', lang),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13, color: Color(0xFF6B584C), fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildSkandhaHeroCard(
    BhagavatamSkandha skandha,
    String lang,
    TempleTheme theme,
    double fontSizeScale,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.primaryColor,
            theme.primaryColor.withOpacity(0.85),
            const Color(0xFF2C0409),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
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
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37).withOpacity(0.24),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFD700), width: 1),
                  ),
                  child: Text(
                    skandha.sanskritName,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFE082),
                      letterSpacing: 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${skandha.totalVerses} ${_tr('verses_suffix', lang)}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            skandha.getName(lang),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            skandha.getTheme(lang),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFFD54F),
            ),
          ),
          const SizedBox(height: 10),
          const Divider(color: Colors.white24, thickness: 0.8),
          const SizedBox(height: 6),
          Text(
            skandha.getSummary(lang),
            style: TextStyle(
              fontSize: 12.5 * fontSizeScale,
              color: Colors.white.withOpacity(0.92),
              height: 1.48,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdhyayaCard(BhagavatamAdhyaya adhyaya, String lang) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8DCB8), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE0C475), width: 1),
            ),
            child: Center(
              child: Text(
                '${adhyaya.adhyaya}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B1E1E),
                ),
              ),
            ),
          ),
          title: Text(
            adhyaya.getTitle(lang),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C1810),
            ),
          ),
          subtitle: Text(
            adhyaya.getTheme(lang),
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF7A4A1E),
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: adhyaya.isFeaturedParayana
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _tr('parayana_badge', lang),
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF8B1E1E)),
                  ),
                )
              : const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Color(0xFF8B1E1E)),
          onTap: () => _openAdhyaya(adhyaya, lang),
        ),
      ),
    );
  }

  Widget _buildActiveAdhyayaHeader(BhagavatamAdhyaya adhyaya, String lang) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() {
              _activeAdhyaya = null;
              _showAdhyayasList = true;
            }),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_back_rounded, size: 16, color: Color(0xFF8B1E1E)),
                const SizedBox(width: 4),
                Text(
                  _tr('back_chapters', lang),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8B1E1E),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            adhyaya.getTitle(lang),
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3B060F),
            ),
          ),
          if (adhyaya.getTheme(lang).isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              adhyaya.getTheme(lang),
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF7A4A1E),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChapterOfflineFallbackCard(
    BhagavatamAdhyaya adhyaya,
    BhagavatamSkandha skandha,
    String lang,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8DDC0), width: 1.2),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 30, color: Color(0xFFB8860B)),
          const SizedBox(height: 8),
          Text(
            adhyaya.getTitle(lang),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF380710)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            skandha.getSummary(lang),
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF4A3B32), height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF8B1E1E),
              side: const BorderSide(color: Color(0xFFD4AF37)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => _openAdhyaya(adhyaya, lang),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: Text(_tr('retry_chapter', lang)),
          ),
        ],
      ),
    );
  }

  Widget _buildShlokaCard(BhagavatamShloka shloka, String lang, double fontSizeScale) {
    final isChanting = _currentlyPlayingId == shloka.id;
    final isNarrating = _currentlyPlayingId == '${shloka.id}_meaning';
    final isActive = isChanting || isNarrating;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive ? const Color(0xFFD4AF37) : const Color(0xFFE8DCB8),
          width: isActive ? 2.0 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isActive ? const Color(0xFFD4AF37) : const Color(0xFFB8860B)).withOpacity(isActive ? 0.22 : 0.08),
            blurRadius: isActive ? 14 : 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFFFF3D6) : const Color(0xFFFFF9ED),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: const Border(bottom: BorderSide(color: Color(0xFFF0E0C0), width: 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    shloka.getReference(lang),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B1E1E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (shloka.significance != null) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5E6CC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        shloka.significance!,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B1818),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFF8E7), Color(0xFFFFEDD0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE0C475), width: 1.2),
                  ),
                  child: HighlightedChantText(
                    text: shloka.sanskrit,
                    textAlign: TextAlign.center,
                    activeSegmentIndex: isChanting ? _activeChantSegment : null,
                    isRepeatGap: _isChantRepeatGap,
                    style: TextStyle(
                      fontSize: 14.5 * fontSizeScale,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF3B060F),
                      fontFamily: 'serif',
                      height: 1.6,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                if (lang != 'sa' &&
                    shloka.verseByLang.containsKey(lang) &&
                    shloka.verseByLang[lang] != shloka.sanskrit) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCF9F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE8E0D0), width: 0.8),
                    ),
                    child: HighlightedChantText(
                      text: shloka.verseByLang[lang]!,
                      textAlign: TextAlign.center,
                      activeSegmentIndex: isChanting ? _activeChantSegment : null,
                      isRepeatGap: _isChantRepeatGap,
                      style: TextStyle(
                        fontSize: 13.5 * fontSizeScale,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF7C2D12),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(12),
                    border: const Border(
                      left: BorderSide(color: Color(0xFFC8932C), width: 3.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.menu_book_rounded, size: 14, color: Color(0xFF8B1E1E)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _tr('meaning_title', lang),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF8B1E1E),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: InkWell(
                              onTap: () => _toggleNarrateMeaning(shloka, lang),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isNarrating ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
                                      size: 14,
                                      color: const Color(0xFF8B1E1E),
                                    ),
                                    const SizedBox(width: 3),
                                    Flexible(
                                      child: Text(
                                        isNarrating ? _tr('stop', lang) : _tr('listen_meaning', lang),
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF8B1E1E),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SelectableText(
                        shloka.getMeaning(lang),
                        style: TextStyle(
                          fontSize: 13 * fontSizeScale,
                          color: const Color(0xFF2C1810),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isChanting ? const Color(0xFFB8860B) : const Color(0xFF7A1426),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: const Size(0, 38),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          _isContinuousParayana = false;
                          _toggleChantVerse(shloka, lang);
                        },
                        icon: Icon(
                          isChanting ? Icons.stop_rounded : Icons.record_voice_over_rounded,
                          size: 16,
                        ),
                        label: Text(
                          isChanting ? _tr('stop_chant', lang) : _tr('chant_verse', lang),
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Copy',
                      icon: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF6B1818)),
                      onPressed: () => _copyShloka(shloka, lang),
                    ),
                    IconButton(
                      tooltip: 'Share',
                      icon: const Icon(Icons.share_rounded, size: 18, color: Color(0xFF6B1818)),
                      onPressed: () => _shareShloka(shloka, lang),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkandhaInfoOverview(BhagavatamSkandha skandha, String lang) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8DDC0), width: 1.2),
      ),
      child: Column(
        children: [
          const Icon(Icons.temple_hindu_rounded, size: 36, color: Color(0xFFB8860B)),
          const SizedBox(height: 10),
          Text(
            '${skandha.getName(lang)} • ${skandha.totalAdhyayas} ${_tr('chapters_suffix', lang)}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF380710),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            skandha.getSummary(lang),
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF4A3B32),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7A1426),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => setState(() => _showAdhyayasList = true),
            icon: const Icon(Icons.format_list_bulleted_rounded, size: 16),
            label: Text('${_tr('browse_chapters', lang)} (${skandha.totalAdhyayas})'),
          ),
        ],
      ),
    );
  }

  Widget _buildCelebratedParayanaNav(String lang) {
    final isKn = lang == 'kn';
    final celebrations = [
      {'title': isKn ? 'ಚತುಶ್ಶ್ಲೋಕೀ ಭಾಗವತ' : 'Chatushloki', 'skandha': 2},
      {'title': isKn ? 'ಗಜೇಂದ್ರ ಮೋಕ್ಷ' : 'Gajendra Moksha', 'skandha': 8},
      {'title': isKn ? 'ಗೋಪೀ ಗೀತೆ' : 'Gopi Gita', 'skandha': 10},
      {'title': isKn ? 'ಕುಂತೀ ಸ್ತುತಿ' : 'Kunti Stuti', 'skandha': 1},
      {'title': isKn ? 'ಭೀಷ್ಮ ಸ್ತುತಿ' : 'Bhishma Stuti', 'skandha': 1},
      {'title': isKn ? 'ಧ್ರುವ ಸ್ತುತಿ' : 'Dhruva Stuti', 'skandha': 4},
      {'title': isKn ? 'ಉದ್ಧವ ಗೀತೆ' : 'Uddhava Gita', 'skandha': 11},
      {'title': isKn ? 'ಕಲಿ ಸಂಕೀರ್ತನ' : 'Nama Sankirtana', 'skandha': 12},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('quick_nav_title', lang),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF380710),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: celebrations.map((c) {
            final targetSkandha = c['skandha'] as int;
            return ActionChip(
              backgroundColor: const Color(0xFFFFF9ED),
              side: const BorderSide(color: Color(0xFFD4AF37), width: 1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              avatar: const Icon(Icons.auto_stories_rounded, size: 14, color: Color(0xFF8B1E1E)),
              label: Text(
                c['title'] as String,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B1E1E),
                ),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                _tabController.animateTo(targetSkandha - 1);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
