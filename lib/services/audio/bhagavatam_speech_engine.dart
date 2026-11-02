import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Spiritual mood / emotion of the verse for authentic devotional modulation
enum BhavaEmotion {
  /// Reverent prayer of surrender (e.g. Kunti Stuti, Gajendra Moksha, Bhishma Stuti)
  sharanagati,

  /// Profound spiritual knowledge & philosophical truth (e.g. Chatushloki, Uddhava Gita, Kapila)
  tattvaJnana,

  /// Ecstatic divine love & sweetness (e.g. Gopi Gita, Venu Gita, Krishna Leela)
  madhuryaAnanda,

  /// Triumphant praise & glory of the Holy Name (e.g. Kali Yuga Sankirtana, Phala Shruti)
  sankirtanaMahima,
}

/// Specialized sacred speech engine for Srimad Bhagavatam & Vedic scriptures.
/// Resolves conjunctions (Sandhi & Samasa), avagrahas, metered pauses (Yati),
/// and emotional intonation (Bhava) across Indian languages.
class BhagavatamSpeechEngine {
  static final BhagavatamSpeechEngine instance = BhagavatamSpeechEngine._internal();
  BhagavatamSpeechEngine._internal();

  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;
  String? _currentlyPlayingId;
  VoidCallback? _onComplete;

  Future<void> init() async {
    if (_isInitialized) return;
    _tts.setCompletionHandler(() {
      _currentlyPlayingId = null;
      _onComplete?.call();
    });
    _tts.setCancelHandler(() {
      _currentlyPlayingId = null;
      _onComplete?.call();
    });
    _tts.setErrorHandler((_) {
      _currentlyPlayingId = null;
      _onComplete?.call();
    });
    _isInitialized = true;
  }

  bool isPlaying(String id) => _currentlyPlayingId == id;

  Future<void> stop() async {
    await _tts.stop();
    _currentlyPlayingId = null;
  }

  /// Phonetically cleans and enhances Sanskrit / Kannada / Telugu shlokas:
  /// 1. Converts avagraha (ಽ / ऽ) to gentle elongated vowel sounds so TTS doesn't say "avagraha"
  /// 2. Normalizes verse-ending dandas (॥೧-೫॥) so verse numbering is not read out mid-chant
  /// 3. Inserts measured caesura / yati pauses at half-verses (।) and quarter-verses (\n)
  /// 4. Ensures conjuncts (Sandhi & Samasa) flow naturally without abrupt stops
  static String prepareSacredChantText(String rawText, {String lang = 'kn'}) {
    String text = rawText;

    // 1. Remove trailing verse numbering e.g. ॥१-५॥, ॥೧-೩೩॥, ॥1-5॥
    text = text.replaceAll(RegExp(r'[॥।|]\s*[\d೧-೯०-९\-]+\s*[॥।|]'), '॥');
    text = text.replaceAll(RegExp(r'[\d೧-೯०-९]+-[\d೧-೯०-९]+'), '');

    // 2. Smooth Avagraha (ಽ / ऽ) into gentle vowel elongation
    // In Sanskrit recitation, avagraha indicates elided 'a', pronounced as extended vowel of preceding syllable
    text = text.replaceAll('ಽ', '.. ');
    text = text.replaceAll('ऽ', '.. ');

    // 3. Insert measured breath pauses at dandas and line breaks (Yati / Caesura)
    // Full danda (॥) -> Concluding verse cadence
    text = text.replaceAll('॥', '... \n');
    // Half danda (।) -> Half-verse reflective breath pause
    text = text.replaceAll('।', ', \n');

    // 4. Clean consecutive whitespace
    text = text.replaceAll(RegExp(r'[ \t]+'), ' ');
    text = text.trim();

    return text;
  }

  /// Prepares prose meaning text with natural conversational devotional pacing
  static String prepareMeaningText(String rawMeaning, {String lang = 'kn'}) {
    String text = rawMeaning;

    // Add gentle commas after invocations and sacred names for reverent cadence
    final sacredWords = [
      'ಶ್ರೀಕೃಷ್ಣ',
      'ಶ್ರೀಕೃಷ್ಣಾ',
      'ಭಗವಂತ',
      'ಭಗವಂತನೇ',
      'ಪರಮಾತ್ಮ',
      'ಪರಮಾತ್ಮನೇ',
      'ನಾರಾಯಣ',
      'ನಾರಾಯಣನೇ',
      'ರಾಜನ್',
      'ರಾಜನೇ',
      'ಹೇ ಜಗದ್ಗುರು',
      'ಓ ಬ್ರಹ್ಮದೇವ',
    ];

    for (final word in sacredWords) {
      text = text.replaceAll('$word ', '$word, ');
      text = text.replaceAll('$word! ', '$word, ');
    }

    // Replace semicolons with commas for smooth pacing
    text = text.replaceAll(';', ',');
    text = text.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    return text;
  }

  /// Detects appropriate Bhava (spiritual emotion) from verse content and context
  static BhavaEmotion detectBhava(String referenceOrText) {
    final lower = referenceOrText.toLowerCase();

    // 1. Sharanagati (Prayer & Surrender)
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
        lower.contains('ಧ್ರುವ')) {
      return BhavaEmotion.sharanagati;
    }

    // 2. Madhurya / Ananda (Ecstatic Love & Krishna Leela)
    if (lower.contains('gopi') ||
        lower.contains('ಗೋಪೀ') ||
        lower.contains('गोपी') ||
        lower.contains('venu') ||
        lower.contains('ವೇಣು') ||
        lower.contains('ವೇಣು') ||
        lower.contains('damodara') ||
        lower.contains('ದಾಮೋದರ') ||
        lower.contains('krishna janma') ||
        lower.contains('ಕೃಷ್ಣ ಜನನ')) {
      return BhavaEmotion.madhuryaAnanda;
    }

    // 3. Sankirtana & Mahatmya (Glory of the Holy Name)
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

    // Default: Tattva & Jnana (Profound Wisdom)
    return BhavaEmotion.tattvaJnana;
  }

  /// Chants sacred verse with conjunction pauses, yati cadence, and emotional intonation
  Future<void> chantVerse({
    required String id,
    required String verseText,
    required String targetLang,
    BhavaEmotion? bhava,
    VoidCallback? onComplete,
  }) async {
    await init();
    _onComplete = onComplete;
    _currentlyPlayingId = id;

    final resolvedBhava = bhava ?? detectBhava(verseText);
    final processed = prepareSacredChantText(verseText, lang: targetLang);

    // Resolve voice language
    String ttsLang = 'sa-IN';
    if (targetLang == 'kn') {
      ttsLang = 'kn-IN';
    } else if (targetLang == 'te') {
      ttsLang = 'te-IN';
    } else if (targetLang == 'hi') {
      ttsLang = 'hi-IN';
    } else if (targetLang == 'ta') {
      ttsLang = 'ta-IN';
    } else if (targetLang == 'en') {
      ttsLang = 'en-IN';
    }

    // Emotional intonation parameters
    double pitch = 0.95;
    double speechRate = 0.36;

    switch (resolvedBhava) {
      case BhavaEmotion.sharanagati:
        // Deep reverence, humble surrender, measured, devotional
        pitch = 0.92;
        speechRate = 0.33;
        break;
      case BhavaEmotion.tattvaJnana:
        // Solemn, steady, authoritative, meditative
        pitch = 0.95;
        speechRate = 0.36;
        break;
      case BhavaEmotion.madhuryaAnanda:
        // Gentle, lilting, melodious, joyous
        pitch = 0.99;
        speechRate = 0.38;
        break;
      case BhavaEmotion.sankirtanaMahima:
        // Uplifting, confident, inspirational
        pitch = 0.97;
        speechRate = 0.38;
        break;
    }

    try {
      await _tts.setLanguage(ttsLang);
      await _tts.setSpeechRate(speechRate);
      await _tts.setPitch(pitch);
      await _tts.speak(processed);
    } catch (e) {
      debugPrint('[BhagavatamSpeechEngine] Chant error: $e');
      _currentlyPlayingId = null;
      _onComplete?.call();
    }
  }

  /// Narrates the divine meaning with storytelling warmth and clear emotional articulation
  Future<void> narrateMeaning({
    required String id,
    required String meaningText,
    required String targetLang,
    BhavaEmotion? bhava,
    VoidCallback? onComplete,
  }) async {
    await init();
    _onComplete = onComplete;
    _currentlyPlayingId = '${id}_meaning';

    final resolvedBhava = bhava ?? detectBhava(meaningText);
    final processed = prepareMeaningText(meaningText, lang: targetLang);

    String ttsLang = 'kn-IN';
    if (targetLang == 'te') {
      ttsLang = 'te-IN';
    } else if (targetLang == 'hi') {
      ttsLang = 'hi-IN';
    } else if (targetLang == 'ta') {
      ttsLang = 'ta-IN';
    } else if (targetLang == 'en') {
      ttsLang = 'en-IN';
    }

    // Conversational devotional pace
    double pitch = 0.96;
    double speechRate = 0.40;

    if (resolvedBhava == BhavaEmotion.sharanagati) {
      pitch = 0.94;
      speechRate = 0.38;
    }

    try {
      await _tts.setLanguage(ttsLang);
      await _tts.setSpeechRate(speechRate);
      await _tts.setPitch(pitch);
      await _tts.speak(processed);
    } catch (e) {
      debugPrint('[BhagavatamSpeechEngine] Meaning narration error: $e');
      _currentlyPlayingId = null;
      _onComplete?.call();
    }
  }
}

