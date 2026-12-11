import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Spiritual mood / emotion of the verse for authentic devotional modulation.
enum BhavaEmotion {
  /// Reverent prayer of surrender (e.g. Kunti Stuti, Gajendra Moksha, Bhishma Stuti)
  sharanagati,

  /// Profound spiritual knowledge & philosophical truth (e.g. Chatushloki, Gita)
  tattvaJnana,

  /// Ecstatic divine love & sweetness (e.g. Gopi Gita, Venu Gita, Krishna Leela)
  madhuryaAnanda,

  /// Triumphant praise & glory of the Holy Name (e.g. Kali Yuga Sankirtana, Phala Shruti)
  sankirtanaMahima,
}

/// Delivery style guiding base speed, pitch contour, and punctuation cadence.
enum SpeechStyle {
  /// Measured rhythmic recitation of Sanskrit/regional shlokas, vachanas & kirtanas
  chant,

  /// Warm, unhurried storytelling explanation designed for elders & easy comprehension
  meaning,

  /// Natural, attentive conversational guide for Q&A and AI assistance
  conversational,
}

/// A single expressive spoken clause with its own human intonation and breath pause.
@immutable
class SpeechSegment {
  final String text;
  final double pitch;
  final double rate;
  final int pauseAfterMs;
  final String boundary;

  const SpeechSegment({
    required this.text,
    required this.pitch,
    required this.rate,
    required this.pauseAfterMs,
    this.boundary = '',
  });
}

/// Unified human-like sacred & conversational speech engine for the Bhakti app.
/// Handles neural/premium OS voice selection, punctuation-driven breath pauses,
/// question/exclamation/invocation intonation, Sandhi smoothing, and Bhava modulation
/// across Gita, Srimad Bhagavatam, Daily Shloka, and Bhakti AI voice contexts.
class BhagavatamSpeechEngine {
  static final BhagavatamSpeechEngine instance = BhagavatamSpeechEngine._internal();
  BhagavatamSpeechEngine._internal();

  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;
  bool _iosAudioConfigured = false;
  String? _currentlyPlayingId;
  VoidCallback? _onComplete;
  Future<void> Function()? _pauseBackgroundMusicHook;

  int _speechSessionId = 0;
  Completer<void>? _sessionCancelCompleter;
  Timer? _pauseTimer;
  Completer<void>? _pauseCompleter;

  List<Map<String, String>>? _cachedOsVoices;
  final Map<String, Map<String, String>?> _selectedVoiceByLocale = {};

  @visibleForTesting
  void resetVoiceCacheForTest() {
    _cachedOsVoices = null;
    _selectedVoiceByLocale.clear();
  }

  /// Registers a callback that pauses active background music when speech begins.
  void setPauseBackgroundMusicHook(Future<void> Function()? hook) {
    _pauseBackgroundMusicHook = hook;
  }

  static const Map<String, String> _ttsLangMap = {
    'kn': 'kn-IN',
    'te': 'te-IN',
    'hi': 'hi-IN',
    'ta': 'ta-IN',
    'ml': 'ml-IN',
    'mr': 'mr-IN',
    'en': 'en-IN',
    'sa': 'sa-IN',
  };

  static const List<String> _sacredInvocationWords = [
    // Kannada
    'ಶ್ರೀಕೃಷ್ಣ',
    'ಶ್ರೀಕೃಷ್ಣಾ',
    'ಹೇ ಅರ್ಜುನಾ',
    'ಹೇ ಅರ್ಜುನ',
    'ಹೇ ಪಾರ್ಥ',
    'ಹೇ ಕೌಂತೇಯ',
    'ಹೇ ಭಾರತ',
    'ಭಗವಂತ',
    'ಭಗವಂತನೇ',
    'ಪರಮಾತ್ಮ',
    'ಪರಮಾತ್ಮನೇ',
    'ನಾರಾಯಣ',
    'ನಾರಾಯಣನೇ',
    'ಕೂಡಲಸಂಗಮದೇವಾ',
    'ಪುರಂದರ ವಿಠಲ',
    'ರಾಜನ್',
    'ರಾಜನೇ',
    'ಹೇ ಜಗದ್ಗುರು',
    'ಓ ಬ್ರಹ್ಮದೇವ',
    // Hindi / Marathi / Sanskrit
    'श्रीकृष्ण',
    'हे अर्जुन',
    'हे पार्थ',
    'हे भक्तों',
    'भगवान',
    'परमात्मा',
    'नारायण',
    'हे राजन्',
    // Telugu
    'శ్రీకృష్ణా',
    'ఓ అర్జునా',
    'భగవంతుడా',
    'నారాయణా',
    // Tamil
    'கிருஷ்ணா',
    'அர்ஜுனா',
    'பகவானே',
    // Malayalam
    'ഭഗവാനേ',
    'കൃഷ്ണാ',
    'അർജ്ജുനാ',
    // English
    'O Supreme Lord',
    'O Arjuna',
    'O Partha',
    'O Lord',
    'O King',
    'Dear devotee',
  ];

  static const List<String> _emphasisMarkers = [
    // Kannada
    'ಮಾತ್ರ',
    'ಎಂದಿಗೂ',
    'ಆದರೆ',
    'ಹಾಗೆಯೇ',
    'ನಿಜವಾಗಿಯೂ',
    'ಕೇವಲ',
    'ಶೋಕಿಸಬೇಡ',
    'ಏಕೆಂದರೆ',
    'ಯಾವಾಗೆಲ್ಲಾ',
    'ಆಗ',
    'ಪರಮ',
    'ಶಾಶ್ವತ',
    // Hindi / Marathi
    'केवल',
    'कभी नहीं',
    'परन्तु',
    'लेकिन',
    'इसलिए',
    'शोक मत',
    'हमेशा',
    // Telugu
    'మాత్రమే',
    'ఎన్నడూ',
    'కానీ',
    // Tamil
    'மட்டுமே',
    'எப்போதும்',
    'ஆனால்',
    // Malayalam
    'മാത്രമേ',
    'ഒരിക്കലും',
    'എന്നാൽ',
    // English
    'only',
    'never',
    'always',
    'however',
    'therefore',
    'truly',
    'do not grieve',
    'eternal',
  ];

  /// Maps app language code to BCP-47 TTS voice locale.
  static String resolveTtsLanguage(String targetLang, {bool isChant = false}) {
    if (isChant && targetLang == 'sa') return 'sa-IN';
    return _ttsLangMap[targetLang] ?? (isChant ? 'sa-IN' : 'en-IN');
  }

  Future<void> init() async {
    if (_isInitialized) return;
    _tts.setCompletionHandler(() {
      // Multi-segment loop manages _onComplete once the whole utterance sequence ends.
    });
    _tts.setCancelHandler(() {
      _completeSessionCancel();
    });
    _tts.setErrorHandler((_) {
      _completeSessionCancel();
    });

    try {
      await _tts.setVolume(1.0);
    } catch (_) {}
    try {
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {}

    if (!kIsWeb && !_iosAudioConfigured) {
      try {
        if (Platform.isIOS) {
          await _tts.setSharedInstance(true);
          await _tts.autoStopSharedSession(false);
          await _tts.setIosAudioCategory(
            IosTextToSpeechAudioCategory.playback,
            [
              IosTextToSpeechAudioCategoryOptions.duckOthers,
            ],
            IosTextToSpeechAudioMode.spokenAudio,
          );
          _iosAudioConfigured = true;
        }
      } catch (e) {
        debugPrint('[BhagavatamSpeechEngine] iOS audio session notice: $e');
      }
    }

    _isInitialized = true;
  }

  bool isPlaying(String id) => _currentlyPlayingId == id;

  void _completeSessionCancel() {
    if (_sessionCancelCompleter != null && !_sessionCancelCompleter!.isCompleted) {
      _sessionCancelCompleter!.complete();
    }
  }

  void _cancelActivePause() {
    _pauseTimer?.cancel();
    _pauseTimer = null;
    if (_pauseCompleter != null && !_pauseCompleter!.isCompleted) {
      _pauseCompleter!.complete();
    }
    _pauseCompleter = null;
  }

  Future<bool> _waitBreathPause(int milliseconds, int sessionId) async {
    if (milliseconds <= 0 || sessionId != _speechSessionId) {
      return sessionId == _speechSessionId;
    }
    _cancelActivePause();
    final completer = Completer<void>();
    _pauseCompleter = completer;
    _pauseTimer = Timer(Duration(milliseconds: milliseconds), () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    await completer.future;
    return sessionId == _speechSessionId;
  }

  Future<void> stop() async {
    _speechSessionId++;
    _onComplete = null;
    _currentlyPlayingId = null;
    _cancelActivePause();
    _completeSessionCancel();
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('[BhagavatamSpeechEngine] Stop notice: $e');
    }
  }

  /// Phonetically cleans and enhances Sanskrit / regional shlokas:
  /// 1. Strips trailing verse numbering (॥१-५॥, ॥೧-೩೩॥) so numbers aren't spoken mid-chant
  /// 2. Softens Avagraha (ಽ / ऽ)
  /// 3. Softens word-final visarga (ः / ಃ) for natural aspiration
  /// 4. Preserves Yati / Caesura breaks at dandas (।, ॥) and lines (\n)
  static String prepareSacredChantText(String rawText, {String lang = 'kn'}) {
    String text = rawText;

    // 1. Remove trailing verse numbering e.g. ॥१-५॥, ॥೧-೩೩॥, ॥1-5॥
    text = text.replaceAll(RegExp(r'[॥।|]\s*[\d೧-೯०-९\-]+\s*[॥।|]'), '॥');
    text = text.replaceAll(RegExp(r'[\d೧-೯०-९]+-[\d೧-೯०-९]+'), '');

    // 2. Smooth Avagraha (ಽ / ऽ)
    text = text.replaceAll('ಽ', '.. ');
    text = text.replaceAll('ऽ', '.. ');

    // 3. Soften visarga before whitespace/danda so TTS breathes naturally instead of clipping
    text = text.replaceAllMapped(RegExp(r'([ःಃ])(?=\s|$|[।॥,])'), (m) => '${m.group(1)} ');

    // 4. Insert measured breath pauses at dandas (Yati / Caesura)
    text = text.replaceAll('॥', '... \n');
    text = text.replaceAll('।', ', \n');

    // 5. Clean consecutive whitespace
    text = text.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    return text;
  }

  /// Prepares prose meaning text with natural devotional cadence across languages.
  static String prepareMeaningText(String rawMeaning, {String lang = 'kn'}) {
    String text = rawMeaning;

    for (final word in _sacredInvocationWords) {
      text = text.replaceAll('$word ', '$word, ');
      text = text.replaceAll('$word! ', '$word, ');
    }

    // Keep semicolons as clear clause breaks rather than flattening them away
    text = text.replaceAll(RegExp(r'\s*•\s*'), ', ');
    text = text.replaceAll(RegExp(r'\s*[—–]\s*'), ', ');
    text = text.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    return text;
  }

  /// Cleans markdown and formatting artifacts before conversational or narrative TTS.
  static String _cleanForSpeech(String rawText, {required SpeechStyle style}) {
    String text = rawText;

    // Strip verse reference numbers like ॥1-5॥ or || 2.47 ||
    text = text.replaceAll(RegExp(r'[॥।|]{1,2}\s*[\d೧-೯०-९]+[\.\-:][\d೧-೯०-९]+\s*[॥।|]{1,2}'), '॥');
    text = text.replaceAll(RegExp(r'[\d೧-೯०-९]+-[\d೧-೯०-९]+'), '');

    if (style == SpeechStyle.chant) {
      // In actual spoken audio, silent Avagraha (ಽ/ऽ) must flow within the word
      // instead of becoming ".." which forces Apple AVSpeechSynthesizer into an awkward stop.
      text = text.replaceAll('ಽ', '');
      text = text.replaceAll('ऽ', '');
      text = text.replaceAll('.. ', '');
      text = text.replaceAll('..', '');
      text = text.replaceAllMapped(RegExp(r'([ःಃ])(?=\s|$|[।॥,])'), (m) => '${m.group(1)} ');
    }

    // Add gentle vocative pauses ONLY after standalone sacred invocations followed by whitespace
    for (final word in _sacredInvocationWords) {
      text = text.replaceAllMapped(
        RegExp('${RegExp.escape(word)}(?=\\s+[^,;:.!?।॥])'),
        (m) => '${m.group(0)},',
      );
    }

    if (style == SpeechStyle.conversational) {
      // Remove markdown bold/italic/code/header markers so AI never reads "asterisk"
      text = text.replaceAll(RegExp(r'```[\s\S]*?```'), ' ');
      text = text.replaceAll(RegExp(r'[*_`#>~]+'), ' ');
      text = text.replaceAll(RegExp(r'^\s*[-•●▪◦]\s*', multiLine: true), '');
    }

    text = text.replaceAll(RegExp(r'\s*[•●]\s*'), ', ');
    text = text.replaceAll(RegExp(r'\s+[—–]\s+'), ' — ');
    text = text.replaceAll(RegExp(r'\n{2,}'), '\n');
    text = text.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    return text;
  }

  /// Splits text into expressive human-paced speech segments aligned to real punctuation
  /// (`,`, `;`, `:`, `—`, `.`, `?`, `!`, `।`, `॥`, and line breaks).
  static List<SpeechSegment> buildHumanSpeechSegments(
    String rawText, {
    required String lang,
    required SpeechStyle style,
    BhavaEmotion bhava = BhavaEmotion.tattvaJnana,
    double rateMultiplier = 1.0,
  }) {
    final cleaned = _cleanForSpeech(rawText, style: style);
    if (cleaned.isEmpty) return const [];

    // Resolve natural human baseline rate & warm pitch per style and emotional bhava.
    double baseRate;
    double basePitch;

    switch (style) {
      case SpeechStyle.chant:
        switch (bhava) {
          case BhavaEmotion.sharanagati:
            baseRate = 0.40;
            basePitch = 0.97;
            break;
          case BhavaEmotion.tattvaJnana:
            baseRate = 0.42;
            basePitch = 0.99;
            break;
          case BhavaEmotion.madhuryaAnanda:
            baseRate = 0.43;
            basePitch = 1.03;
            break;
          case BhavaEmotion.sankirtanaMahima:
            baseRate = 0.44;
            basePitch = 1.02;
            break;
        }
        break;
      case SpeechStyle.meaning:
        switch (bhava) {
          case BhavaEmotion.sharanagati:
            baseRate = 0.44;
            basePitch = 1.00;
            break;
          case BhavaEmotion.tattvaJnana:
            baseRate = 0.45;
            basePitch = 1.01;
            break;
          case BhavaEmotion.madhuryaAnanda:
            baseRate = 0.46;
            basePitch = 1.03;
            break;
          case BhavaEmotion.sankirtanaMahima:
            baseRate = 0.47;
            basePitch = 1.03;
            break;
        }
        break;
      case SpeechStyle.conversational:
        baseRate = 0.47;
        basePitch = 1.02;
        break;
    }

    // Match clauses ending with explicit punctuation or line breaks, while keeping decimals like 2.47 intact.
    final clausePattern = RegExp(
      r'((?:[^\n,;:\.?!।॥—]|(?<=\d)\.(?=\d))+?)(\s*(?:॥|।|\.\.\.|(?<!\d)\.(?!\d)|[?!,;:\n—]+|$))',
      unicode: true,
    );

    final rawChunks = <_RawClause>[];
    for (final match in clausePattern.allMatches(cleaned)) {
      final body = (match.group(1) ?? '').trim();
      final punct = (match.group(2) ?? '').trim();
      if (body.isEmpty) continue;
      // Ignore pure non-word noise
      if (!RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(body)) continue;
      rawChunks.add(_RawClause(body, punct));
    }

    if (rawChunks.isEmpty) {
      return [
        SpeechSegment(
          text: cleaned,
          pitch: basePitch.clamp(0.84, 1.25),
          rate: (baseRate * rateMultiplier).clamp(0.32, 0.72),
          pauseAfterMs: 0,
        ),
      ];
    }

    // Merge tiny orphan fragments (< 4 chars that are not strong punctuation/invocations)
    final merged = <_RawClause>[];
    for (final chunk in rawChunks) {
      if (merged.isNotEmpty &&
          chunk.text.length <= 3 &&
          !chunk.boundary.contains('?') &&
          !chunk.boundary.contains('!') &&
          !chunk.boundary.contains('॥')) {
        final prev = merged.removeLast();
        merged.add(_RawClause('${prev.text} ${chunk.text}', chunk.boundary));
      } else {
        merged.add(chunk);
      }
    }

    final total = merged.length;
    final segments = <SpeechSegment>[];

    for (var i = 0; i < total; i++) {
      final chunk = merged[i];
      final isFirst = i == 0;
      final isLast = i == total - 1;
      final boundary = chunk.boundary;
      final phraseLower = chunk.text.toLowerCase();

      double pitchDelta = 0.0;
      double rateDelta = 0.0;

      final isInvocation = _sacredInvocationWords.any(
        (w) => chunk.text.contains(w),
      );
      final hasEmphasis = _emphasisMarkers.any(
        (m) => phraseLower.contains(m.toLowerCase()),
      );

      if (boundary.contains('?')) {
        // Natural upward inquisitive contour
        pitchDelta += 0.06;
        rateDelta -= 0.015;
      } else if (boundary.contains('!')) {
        // Expressive heartfelt warmth / wonder
        pitchDelta += 0.05;
        rateDelta -= 0.02;
      } else if (boundary.contains('॥') || boundary.contains('.') || isLast) {
        // Gentle descending resolution cadence at full stop / conclusion
        pitchDelta -= 0.03;
        rateDelta -= 0.025;
      } else if (boundary.contains('।') || boundary.contains('\n')) {
        // Half-verse poise before caesura breath
        pitchDelta += isFirst ? 0.025 : 0.01;
        rateDelta -= 0.015;
      } else if (boundary.contains(',') ||
          boundary.contains(';') ||
          boundary.contains(':') ||
          boundary.contains('—')) {
        // Mid-thought gentle lift signaling continuation (avoids robotic monotone drop)
        pitchDelta += 0.02;
        rateDelta += (i.isOdd ? -0.005 : 0.005);
      }

      if (isInvocation) {
        pitchDelta += 0.03;
        rateDelta -= 0.025;
      } else if (hasEmphasis) {
        pitchDelta += 0.015;
        rateDelta -= 0.025;
      }

      int pauseMs = 0;
      if (!isLast) {
        if (boundary.contains('॥')) {
          pauseMs = 650;
        } else if (boundary.contains('?')) {
          pauseMs = 560;
        } else if (boundary.contains('.')) {
          pauseMs = 520;
        } else if (boundary.contains('!')) {
          pauseMs = 460;
        } else if (boundary.contains('।') || boundary.contains('\n')) {
          pauseMs = style == SpeechStyle.chant ? 440 : 400;
        } else if (boundary.contains(';') ||
            boundary.contains(':') ||
            boundary.contains('—')) {
          pauseMs = 360;
        } else if (boundary.contains(',')) {
          pauseMs = isInvocation ? 320 : 270;
        } else {
          pauseMs = 220;
        }
      }

      // Append safe soft punctuation hint inside the phrase for native prosody
      // (without dandas `।`/`॥` which confuse Indian iOS/Android voices).
      String speakableText = chunk.text;
      if (boundary.contains('?')) {
        speakableText = '$speakableText?';
      } else if (boundary.contains('!')) {
        speakableText = '$speakableText!';
      }

      final segmentPitch = (basePitch + pitchDelta).clamp(0.82, 1.25);
      final segmentRate = ((baseRate + rateDelta) * rateMultiplier).clamp(0.30, 0.72);

      segments.add(
        SpeechSegment(
          text: speakableText,
          pitch: segmentPitch,
          rate: segmentRate,
          pauseAfterMs: pauseMs,
          boundary: boundary,
        ),
      );
    }

    return segments;
  }

  /// Detects appropriate Bhava (spiritual emotion) from verse content and context.
  static BhavaEmotion detectBhava(String referenceOrText) {
    final lower = referenceOrText.toLowerCase();

    if (lower.contains('kunti') ||
        lower.contains('ಕುಂತೀ') ||
        lower.contains('कुन्ती') ||
        lower.contains('gajendra') ||
        lower.contains('ಗಜೇಂದ್ರ') ||
        lower.contains('गजेन्द्र') ||
        lower.contains('bhishma') ||
        lower.contains('ಭೀಷ್ಮ') ||
        lower.contains('भीष्म') ||
        lower.contains('prahlada') ||
        lower.contains('ಪ್ರಹ್ಲಾದ') ||
        lower.contains('प्रह्लाद') ||
        lower.contains('dhruva') ||
        lower.contains('ಧ್ರುವ') ||
        lower.contains('ಶರಣ') ||
        lower.contains('शरण')) {
      return BhavaEmotion.sharanagati;
    }

    if (lower.contains('gopi') ||
        lower.contains('ಗೋಪೀ') ||
        lower.contains('गोपी') ||
        lower.contains('venu') ||
        lower.contains('ವೇಣು') ||
        lower.contains('damodara') ||
        lower.contains('ದಾಮೋದರ') ||
        lower.contains('krishna janma') ||
        lower.contains('ಕೃಷ್ಣ ಜನನ') ||
        lower.contains('ಪ್ರೀತಿ') ||
        lower.contains('प्रेम')) {
      return BhavaEmotion.madhuryaAnanda;
    }

    if (lower.contains('kaler') ||
        lower.contains('ಕಲಿ') ||
        lower.contains('कलि') ||
        lower.contains('phala') ||
        lower.contains('ಫಲಶ್ರುತಿ') ||
        lower.contains('फलश्रुति') ||
        lower.contains('ajamila') ||
        lower.contains('ಅಜಾಮಿಳ')) {
      return BhavaEmotion.sankirtanaMahima;
    }

    return BhavaEmotion.tattvaJnana;
  }

  /// Detects the actual script when `'sa-IN'` is unavailable on OS (e.g. iOS).
  static String _fallbackLocaleForScript(String preferredLocale, String text) {
    if (RegExp(r'[\u0C80-\u0CFF]').hasMatch(text)) return 'kn-IN';
    if (RegExp(r'[\u0C00-\u0C7F]').hasMatch(text)) return 'te-IN';
    if (RegExp(r'[\u0B80-\u0BFF]').hasMatch(text)) return 'ta-IN';
    if (RegExp(r'[\u0D00-\u0D7F]').hasMatch(text)) return 'ml-IN';
    if (RegExp(r'[\u0900-\u097F]').hasMatch(text)) return 'hi-IN';
    return preferredLocale == 'sa-IN' ? 'hi-IN' : preferredLocale;
  }

  /// Queries OS voices once and selects the highest quality (Premium > Enhanced > Neural)
  /// voice matching [preferredLocale] so iOS/Android doesn't stay on a robotic default.
  Future<void> _selectLanguageAndBestVoice(String preferredLocale, String sampleText) async {
    final resolvedLocale = preferredLocale == 'sa-IN'
        ? _fallbackLocaleForScript(preferredLocale, sampleText)
        : preferredLocale;

    if (_selectedVoiceByLocale.containsKey(resolvedLocale)) {
      final cachedVoice = _selectedVoiceByLocale[resolvedLocale];
      if (cachedVoice != null) {
        try {
          await _tts.setVoice(cachedVoice);
          return;
        } catch (_) {}
      }
      await _tts.setLanguage(resolvedLocale);
      return;
    }

    try {
      _cachedOsVoices ??= await _loadNormalizedVoices();
      final voices = _cachedOsVoices ?? const [];

      if (voices.isNotEmpty) {
        final langPrefix = resolvedLocale.split('-').first.toLowerCase();
        final targetLower = resolvedLocale.toLowerCase();

        final candidates = voices.where((v) {
          final locale = (v['locale'] ?? '').toLowerCase().replaceAll('_', '-');
          return locale == targetLower || locale.startsWith('$langPrefix-');
        }).toList();

        if (candidates.isNotEmpty) {
          candidates.sort((a, b) => _scoreVoice(b, targetLower) - _scoreVoice(a, targetLower));
          final best = candidates.first;
          final voicePayload = <String, String>{
            if ((best['name'] ?? '').isNotEmpty) 'name': best['name']!,
            if ((best['locale'] ?? '').isNotEmpty) 'locale': best['locale']!,
            if ((best['identifier'] ?? '').isNotEmpty) 'identifier': best['identifier']!,
          };
          _selectedVoiceByLocale[resolvedLocale] = voicePayload;
          await _tts.setVoice(voicePayload);
          return;
        }
      }
    } catch (e) {
      debugPrint('[BhagavatamSpeechEngine] Voice selection notice: $e');
    }

    _selectedVoiceByLocale[resolvedLocale] = null;
    await _tts.setLanguage(resolvedLocale);
  }

  Future<List<Map<String, String>>> _loadNormalizedVoices() async {
    final dynamic raw = await _tts.getVoices;
    if (raw is! List) return const [];
    final list = <Map<String, String>>[];
    for (final item in raw) {
      if (item is Map) {
        list.add({
          'name': item['name']?.toString() ?? '',
          'locale': item['locale']?.toString() ?? '',
          'quality': item['quality']?.toString() ?? '',
          'identifier': item['identifier']?.toString() ?? '',
        });
      }
    }
    return list;
  }

  static int _scoreVoice(Map<String, String> voice, String targetLower) {
    int score = 0;
    final quality = (voice['quality'] ?? '').toLowerCase();
    final name = (voice['name'] ?? '').toLowerCase();
    final id = (voice['identifier'] ?? '').toLowerCase();
    final locale = (voice['locale'] ?? '').toLowerCase().replaceAll('_', '-');

    if (quality.contains('premium')) score += 300;
    if (quality.contains('enhanced')) score += 200;
    if (id.contains('premium') || name.contains('premium')) score += 160;
    if (id.contains('enhanced') || name.contains('enhanced')) score += 110;
    if (name.contains('siri') || id.contains('siri')) score += 90;
    if (name.contains('neural') || id.contains('neural') || name.contains('wavenet')) score += 90;
    if (locale == targetLower) score += 80;
    if (name.contains('compact') || id.contains('compact') || id.contains('eloquence')) score -= 60;
    return score;
  }

  Future<void> _speakHumanSequence({
    required String activeId,
    required String text,
    required String targetLang,
    required SpeechStyle style,
    BhavaEmotion? bhava,
    double rateMultiplier = 1.0,
    int repeatCount = 1,
    int repeatPauseMs = 0,
    void Function(int segmentIndex, int totalSegments, int repetition, bool isRepeatGap)? onSegmentChanged,
    VoidCallback? onComplete,
  }) async {
    await init();

    // Stop any previous active utterance or breath pause cleanly
    _speechSessionId++;
    _cancelActivePause();
    _completeSessionCancel();
    try {
      await _tts.stop();
    } catch (_) {}

    final int sessionId = _speechSessionId;
    final cancelCompleter = Completer<void>();
    _sessionCancelCompleter = cancelCompleter;

    try {
      await _pauseBackgroundMusicHook?.call();
    } catch (_) {}

    if (sessionId != _speechSessionId) return;

    _onComplete = onComplete;
    _currentlyPlayingId = activeId;

    final resolvedBhava = bhava ?? detectBhava(text);
    final segments = buildHumanSpeechSegments(
      text,
      lang: targetLang,
      style: style,
      bhava: resolvedBhava,
      rateMultiplier: rateMultiplier,
    );

    if (segments.isEmpty) {
      _currentlyPlayingId = null;
      final cb = _onComplete;
      _onComplete = null;
      cb?.call();
      return;
    }

    final preferredLocale = resolveTtsLanguage(
      targetLang,
      isChant: style == SpeechStyle.chant,
    );
    final safeRepeat = repeatCount.clamp(1, 3);

    try {
      await _selectLanguageAndBestVoice(preferredLocale, text);

      for (var segIdx = 0; segIdx < segments.length; segIdx++) {
        final segment = segments[segIdx];
        for (var rep = 1; rep <= safeRepeat; rep++) {
          if (sessionId != _speechSessionId) return;

          onSegmentChanged?.call(segIdx, segments.length, rep, false);

          await _tts.setSpeechRate(segment.rate);
          await _tts.setPitch(segment.pitch);

          if (sessionId != _speechSessionId) return;

          // Race OS speak completion against session cancellation so Stop returns in 0ms
          // even if platform AVSpeechSynthesizer didCancel does not resolve speak().
          await Future.any<dynamic>([
            Future<dynamic>.value(_tts.speak(segment.text)),
            cancelCompleter.future,
          ]);

          if (sessionId != _speechSessionId) return;

          if (repeatPauseMs > 0) {
            onSegmentChanged?.call(segIdx, segments.length, rep, true);
            final stillActive = await _waitBreathPause(repeatPauseMs, sessionId);
            if (!stillActive) return;
          } else if (segment.pauseAfterMs > 0) {
            final stillActive = await _waitBreathPause(segment.pauseAfterMs, sessionId);
            if (!stillActive) return;
          }
        }
      }

      if (sessionId == _speechSessionId) {
        _currentlyPlayingId = null;
        final cb = _onComplete;
        _onComplete = null;
        cb?.call();
      }
    } catch (e) {
      debugPrint('[BhagavatamSpeechEngine] Speak error: $e');
      if (sessionId == _speechSessionId) {
        _currentlyPlayingId = null;
        final cb = _onComplete;
        _onComplete = null;
        cb?.call();
      }
    }
  }

  /// Chants sacred verse with measured punctuation pauses, yati breath, Bhava intonation,
  /// and optional call-and-response memorization repeats + live active-phrase callback.
  Future<void> chantVerse({
    required String id,
    required String verseText,
    required String targetLang,
    BhavaEmotion? bhava,
    double rateMultiplier = 1.0,
    int repeatCount = 1,
    int repeatPauseMs = 0,
    void Function(int segmentIndex, int totalSegments, int repetition, bool isRepeatGap)? onSegmentChanged,
    VoidCallback? onComplete,
  }) {
    return _speakHumanSequence(
      activeId: id,
      text: verseText,
      targetLang: targetLang,
      style: SpeechStyle.chant,
      bhava: bhava,
      rateMultiplier: rateMultiplier,
      repeatCount: repeatCount,
      repeatPauseMs: repeatPauseMs,
      onSegmentChanged: onSegmentChanged,
      onComplete: onComplete,
    );
  }

  /// Narrates the divine meaning with warm storytelling cadence, punctuation breath pauses,
  /// question/exclamation pitch lifts, and soothing conclusions.
  Future<void> narrateMeaning({
    required String id,
    required String meaningText,
    required String targetLang,
    BhavaEmotion? bhava,
    double rateMultiplier = 1.0,
    void Function(int segmentIndex, int totalSegments, int repetition, bool isRepeatGap)? onSegmentChanged,
    VoidCallback? onComplete,
  }) {
    return _speakHumanSequence(
      activeId: '${id}_meaning',
      text: meaningText,
      targetLang: targetLang,
      style: SpeechStyle.meaning,
      bhava: bhava,
      rateMultiplier: rateMultiplier,
      onSegmentChanged: onSegmentChanged,
      onComplete: onComplete,
    );
  }

  /// Speaks natural conversational responses (e.g. Bhakti AI) using identical human prosody,
  /// punctuation pauses, markdown cleanup, and premium regional voice selection.
  Future<void> speakConversational({
    required String id,
    required String text,
    required String targetLang,
    BhavaEmotion? bhava,
    double rateMultiplier = 1.0,
    VoidCallback? onComplete,
  }) {
    return _speakHumanSequence(
      activeId: id,
      text: text,
      targetLang: targetLang,
      style: SpeechStyle.conversational,
      bhava: bhava,
      rateMultiplier: rateMultiplier,
      onComplete: onComplete,
    );
  }
}

class _RawClause {
  final String text;
  final String boundary;
  const _RawClause(this.text, this.boundary);
}
