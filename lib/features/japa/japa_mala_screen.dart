import 'dart:async';
import 'dart:math' as math;
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/localization/devotional_localizations.dart';
import '../../services/preferences/preferences_service.dart';
import '../../widgets/sacred_geometry_watermark.dart';
import '../sankalpa/sankalpa_model.dart';
import '../sankalpa/sankalpa_service.dart';

enum JapaBeadType {
  rudraksha,
  tulsi,
  sphatika,
  lotusSeed,
}

class SacredMantraItem {
  final String title;
  final String sanskrit;
  final String transliteration;
  final String meaning;
  final String deity;
  final Map<String, String>? localizedTitles;
  final Map<String, String>? localizedMeanings;
  final Map<String, String>? localizedDeities;

  const SacredMantraItem({
    required this.title,
    required this.sanskrit,
    required this.transliteration,
    required this.meaning,
    required this.deity,
    this.localizedTitles,
    this.localizedMeanings,
    this.localizedDeities,
  });

  String getLocalizedTitle(String lang) => localizedTitles?[lang] ?? title;
  String getLocalizedMeaning(String lang) => localizedMeanings?[lang] ?? meaning;
  String getLocalizedDeity(String lang) => localizedDeities?[lang] ?? deity;
}

const List<SacredMantraItem> kPresetSacredMantras = [
  SacredMantraItem(
    title: 'Panchakshari Mantra',
    sanskrit: 'ॐ नमः शिवाय',
    transliteration: 'Om Namah Shivaya',
    meaning: 'I bow to Lord Shiva, the supreme auspicious inner reality.',
    deity: 'Lord Shiva',
    localizedTitles: {
      'kn': 'ಪಂಚಾಕ್ಷರಿ ಮಂತ್ರ',
      'mr': 'पंचाक्षरी मंत्र',
      'hi': 'पंचाक्षरी मंत्र',
      'te': 'పంచాక్షరీ మంత్రం',
      'ta': 'பஞ்சாட்சர மந்திரம்',
      'ml': 'പഞ്ചാക്ഷരീ മന്ത്രം',
    },
    localizedMeanings: {
      'kn': 'ಭಗವಾನ್ ಶಿವನಿಗೆ ನನ್ನ ನಮಸ್ಕಾರಗಳು, ಪರಮ ಮಂಗಳಕರ ಸತ್ಯ.',
      'mr': 'भगवान शिवाला माझे विनम्र नमन, जे परम मंगलमय सत्य आहेत.',
      'hi': 'भगवान शिव को मेरा सादर नमन, जो परम कल्याणकारी सत्य हैं।',
      'te': 'పరమ మంగళకరుడైన పరమశివునికి ప్రణామాలు.',
      'ta': 'மங்களகரமான சிவபெருமானுக்கு என் வணக்கங்கள்.',
      'ml': 'പരമ മംഗളസ്വരൂപനായ ശിവഭഗവാന് എൻ്റെ പ്രണാമം.',
    },
    localizedDeities: {
      'kn': 'ಶಿವ',
      'mr': 'भगवान शिव',
      'hi': 'भगवान शिव',
      'te': 'శివుడు',
      'ta': 'சிவபெருமான்',
      'ml': 'ശിവൻ',
    },
  ),
  SacredMantraItem(
    title: 'Maha Gayatri Mantra',
    sanskrit: 'ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात्',
    transliteration: 'Om Bhur Bhuvaḥ Swaḥ Tat-savitur Vareṇyaṃ Bhargo Devasya Dhīmahi Dhiyo Yo Naḥ Prachodayāt',
    meaning: 'May the divine light of the supreme Creator illuminate our intellect and dispel darkness.',
    deity: 'Surya / Gayatri',
    localizedTitles: {
      'kn': 'ಮಹಾ ಗಾಯತ್ರಿ ಮಂತ್ರ',
      'mr': 'महा गायत्री मंत्र',
      'hi': 'महा गायत्री मंत्र',
      'te': 'మహా గాయత్రీ మంత్రం',
      'ta': 'மகா காயத்ரி மந்திரம்',
      'ml': 'മഹാ ഗായത്രീ മന്ത്രം',
    },
    localizedMeanings: {
      'kn': 'ಸೃಷ್ಟಿಕರ್ತನ ದಿವ್ಯ ತೇಜಸ್ಸು ನಮ್ಮ ಬುದ್ಧಿಯನ್ನು ಸನ್ಮಾರ್ಗದಲ್ಲಿ ಪ್ರೇರೇಪಿಸಲಿ.',
      'mr': 'परम सृष्टिकर्त्याचे दिव्य तेज आमच्या बुद्धीला सन्मार्गावर प्रेरित करो.',
      'hi': 'परम सृष्टिकर्ता का दिव्य तेज हमारी बुद्धि को सन्मार्ग पर प्रेरित करे।',
      'te': 'సృష్టికర్త యొక్క దివ్య కాంతి మన బుద్ధిని సన్మార్గంలో నడిపించుగాక.',
      'ta': 'இறைவனின் தெய்வீக ஒளி நமது அறிவை நல்வழியில் செலுத்தட்டும்.',
      'ml': 'സ്രഷ്ടാവിൻ്റെ ദിവ്യ പ്രകാശം നമ്മുടെ ബുദ്ധിയെ നേർവഴിക്ക് നയിക്കട്ടെ.',
    },
    localizedDeities: {
      'kn': 'ಸೂರ್ಯ / ಗಾಯತ್ರಿ',
      'mr': 'सूर्य / गायत्री',
      'hi': 'सूर्य / गायत्री',
      'te': 'సూర్య / గాయత్రి',
      'ta': 'சூரியன் / காயத்ரி',
      'ml': 'സൂര്യൻ / ഗായത്രി',
    },
  ),
  SacredMantraItem(
    title: 'Maha Mrityunjaya',
    sanskrit: 'ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्। उर्वारुकमिव बन्धನಾನ್ಮೃತ್ಯೋರ್ಮುಕ್ಷೀಯ ಮಾಽಮೃತಾತ್॥',
    transliteration: 'Om Tryambakaṃ Yajāmahe Sugandhiṃ Puṣṭi-vardhanam Urvārukam-iva Bandhanān Mṛtyor-mukṣīya Māmṛtāt',
    meaning: 'We meditate on the Three-Eyed Lord who nourishes all beings. May He liberate us from death into immortality.',
    deity: 'Lord Shiva',
    localizedTitles: {
      'kn': 'ಮಹಾ ಮೃತ್ಯುಂಜಯ ಮಂತ್ರ',
      'mr': 'महा मृत्युंजय मंत्र',
      'hi': 'महा मृत्युंजय मंत्र',
      'te': 'మహా మృత్యుంజయ మంత్రం',
      'ta': 'மகா மிருத்யுஞ்சய மந்திரம்',
      'ml': 'മഹാ മൃത്യുഞ്ജയ മന്ത്രം',
    },
    localizedMeanings: {
      'kn': 'ಸರ್ವರಿಗೂ ಪೋಷಕನಾದ ತ್ರ್ಯಂಬಕನನ್ನು ಪ್ರಾರ್ಥಿಸುತ್ತೇವೆ. ಮೃತ್ಯುವಿನಿಂದ ಮುಕ್ತಿ ನೀಡಿ ಅಮೃತತ್ವವನ್ನು ಕರುಣಿಸಲಿ.',
      'mr': 'सर्व जीवांचे पोषण करणाऱ्या त्र्यंबक शिवाला आमचे नमन. मृत्यूच्या बंधनातून मुक्ती मिळून अमरत्व प्राप्त होवो.',
      'hi': 'समस्त जीवों का पोषण करने वाले त्रिनेत्र महादेव को नमन। मृत्यु के बंधन से मुक्ति और अमरता प्राप्त हो।',
      'te': 'సర్వ జీవులను పోషించే త్రినేత్రునికి నమస్కారాలు. మృత్యు బంధనం నుండి విముక్తిని, అమృతత్వాన్ని ప్రసాదించుగాక.',
      'ta': 'முக்கண்ணனை வணங்குகிறோம். மரண பயத்திலிருந்து விடுவித்து முக்தி அருளட்டும்.',
      'ml': 'സർവ്വ ജീവികളെയും പോറ്റുന്ന മുക്കണ്ണനെ നമിക്കുന്നു. മരണത്തിൽ നിന്ന് മോചനവും അമൃതത്വവും നൽകട്ടെ.',
    },
    localizedDeities: {
      'kn': 'ಶಿವ',
      'mr': 'भगवान शिव',
      'hi': 'भगवान शिव',
      'te': 'శివుడు',
      'ta': 'சிவபெருமான்',
      'ml': 'ശിവൻ',
    },
  ),
  SacredMantraItem(
    title: 'Hare Krishna Maha Mantra',
    sanskrit: 'हरे कृष्ण हरे कृष्ण कृष्ण कृष्ण हरे हरे। हरे राम हरे राम राम राम हरे हरे॥',
    transliteration: 'Hare Krishna Hare Krishna Krishna Krishna Hare Hare, Hare Rama Hare Rama Rama Rama Hare Hare',
    meaning: 'O Divine Energy of the Lord (Hara), O Supreme Attractive Lord (Krishna), please engage me in Your devotional service.',
    deity: 'Lord Krishna / Rama',
    localizedTitles: {
      'kn': 'ಹರೇ ಕೃಷ್ಣ ಮಹಾ ಮಂತ್ರ',
      'mr': 'हरे कृष्ण महा मंत्र',
      'hi': 'हरे कृष्ण महा मंत्र',
      'te': 'హరే కృష్ణ మహా మంత్రం',
      'ta': 'ஹரே கிருஷ்ண மகா மந்திரம்',
      'ml': 'ഹരേ കൃഷ്ണ മഹാ മന്ത്രം',
    },
    localizedMeanings: {
      'kn': 'ಹೇ ಭಗವಂತನ ದಿವ್ಯ ಶಕ್ತಿಯೇ, ಹೇ ಸರ್ವಾಕರ್ಷಕ ಶ್ರೀ ಕೃಷ್ಣನೇ, ನನ್ನನ್ನು ನಿನ್ನ ಭಕ್ತಿ ಸೇವೆಯಲ್ಲಿ ತೊಡಗಿಸು.',
      'mr': 'हे ईश्वराच्या दिव्य शक्ती, हे परम आकर्षक श्री कृष्णा, मला तुझ्या भक्ती सेवेत लीन कर.',
      'hi': 'हे भगवान की दिव्य शक्ति, हे सर्व-आकर्षक श्री कृष्ण, मुझे अपनी भक्ति सेवा में लगाएं।',
      'te': 'ఓ దివ్య శక్తి, ఓ సర్వాకర్షకుడైన కృష్ణా, నన్ను నీ భక్తి సేవలో నిమగ్నం చేయి.',
      'ta': 'இறைவனின் தெய்வீக சக்தியே, ஸ்ரீ கிருஷ்ணரே, என்னை உமது பக்தி சேவையில் ஈடுபடுத்துங்கள்.',
      'ml': 'ദൈവിക ശക്തിയായ കൃഷ്ണ രാമ പ്രഭുക്കളേ, എന്നെ അങ്ങയുടെ ഭക്തിയിൽ മുഴുകിക്കണമേ.',
    },
    localizedDeities: {
      'kn': 'ಕೃಷ್ಣ / ರಾಮ',
      'mr': 'श्री कृष्ण / राम',
      'hi': 'श्री कृष्ण / राम',
      'te': 'కృష్ణ / రామ',
      'ta': 'கிருஷ்ணர் / ராமர்',
      'ml': 'കൃഷ്ണൻ / രാമൻ',
    },
  ),
  SacredMantraItem(
    title: 'Ganesha Moola Mantra',
    sanskrit: 'ॐ गं गणपतये नमः',
    transliteration: 'Om Gaṃ Gaṇapataye Namaḥ',
    meaning: 'Salutations to Lord Ganesha, remover of all obstacles and granter of auspicious beginnings.',
    deity: 'Lord Ganesha',
    localizedTitles: {
      'kn': 'ಗಣೇಶ ಮೂಲ ಮಂತ್ರ',
      'mr': 'गणेश मूल मंत्र',
      'hi': 'गणेश मूल मंत्र',
      'te': 'గణేశ మూల మంత్రం',
      'ta': 'விநாயகர் மூல மந்திரம்',
      'ml': 'ഗണേശ മൂല മന്ത്രം',
    },
    localizedMeanings: {
      'kn': 'ಸರ್ವ ವಿಘ್ನನಿವಾರಕ ಹಾಗೂ ಮಂಗಳಪ್ರದಾಯಕ ಶ್ರೀ ಗಣೇಶನಿಗೆ ನಮಸ್ಕಾರಗಳು.',
      'mr': 'सर्व विघ्नहर्ता आणि मंगलमूर्ती श्री गणेशाला नमन.',
      'hi': 'विघ्नहर्ता और मंगलकारी भगवान श्री गणेश को नमस्कार।',
      'te': 'సర్వ విఘ్నాలు తొలగించే విఘ్నేశ్వరునికి నమస్కారాలు.',
      'ta': 'விக்னங்களை நீக்கும் முழுமுதற் கடவுள் விநாயகருக்கு நமஸ்காரம்.',
      'ml': 'വിഘ്നങ്ങൾ അകറ്റുന്ന ഗണപതി ഭഗവാന് പ്രണാമം.',
    },
    localizedDeities: {
      'kn': 'ಗಣೇಶ',
      'mr': 'श्री गणेश',
      'hi': 'भगवान गणेश',
      'te': 'గణపతి',
      'ta': 'விநாயகர்',
      'ml': 'ഗണപതി',
    },
  ),
  SacredMantraItem(
    title: 'Maha Vishnu Mantra',
    sanskrit: 'ॐ नमो भगवते वासुदेवाय',
    transliteration: 'Om Namo Bhagavate Vāsudevāya',
    meaning: 'I bow with devotion to the Supreme Omnipresent Lord Vasudeva.',
    deity: 'Lord Vishnu',
    localizedTitles: {
      'kn': 'ಮಹಾ ವಿಷ್ಣು ಮಂತ್ರ',
      'mr': 'महा विष्णू मंत्र',
      'hi': 'महा विष्णु मंत्र',
      'te': 'మహా విష్ణు మంత్రం',
      'ta': 'மகா விஷ்ணு மந்திரம்',
      'ml': 'മഹാ വിഷ്ണു മന്ത്രം',
    },
    localizedMeanings: {
      'kn': 'ಸರ್ವವ್ಯಾಪಿ ಭಗವಾನ್ ವಾಸುದೇವನಿಗೆ ಭಕ್ತಿಪೂರ್ವಕ ಪ್ರಣಾಮಗಳು.',
      'mr': 'सर्वव्यापी भगवान वासुदेवाला भक्तीभावाने नमन.',
      'hi': 'सर्वव्यापी भगवान वासुदेव को भक्तिपूर्वक प्रणाम।',
      'te': 'సర్వవ్యాపి అయిన వాసుదేవునికి భక్తితో నమస్కారాలు.',
      'ta': 'எங்கும் நிறைந்திருக்கும் வாசுதேவப் பெருமாளுக்கு பக்தி பூர்வ வணக்கங்கள்.',
      'ml': 'സർവ്വവ്യാപിയായ ഭഗവാൻ വാസുദേവന് ഭಕ್ತಿപൂർവ്വം പ്രണാമം.',
    },
    localizedDeities: {
      'kn': 'ವಿಷ್ಣು',
      'mr': 'भगवान विष्णू',
      'hi': 'भगवान विष्णु',
      'te': 'విష్ణువు',
      'ta': 'விஷ்ணு',
      'ml': 'വിഷ്ണു',
    },
  ),
  SacredMantraItem(
    title: 'Hanuman Bija Mantra',
    sanskrit: 'ॐ हं हनुमते नमः',
    transliteration: 'Om Haṃ Hanumate Namaḥ',
    meaning: 'Salutations to Lord Hanuman, embodiment of courage, devotion, and supreme strength.',
    deity: 'Lord Hanuman',
    localizedTitles: {
      'kn': 'ಹನುಮಾನ್ ಬೀಜ ಮಂತ್ರ',
      'mr': 'हनुमान बीज मंत्र',
      'hi': 'हनुमान बीज मंत्र',
      'te': 'హనుమాన్ బీజ మంత్రం',
      'ta': 'ஹனுமான் பீஜ மந்திரம்',
      'ml': 'ഹനുമാൻ ബീജ മന്ത്രം',
    },
    localizedMeanings: {
      'kn': 'ಧೈರ್ಯ, ಭಕ್ತಿ ಮತ್ತು ಅಪಾರ ಶಕ್ತಿಯ ಪ್ರತೀಕವಾದ ಶ್ರೀ ಹನುಮಂತನಿಗೆ ನಮಸ್ಕಾರಗಳು.',
      'mr': 'धैर्य, भक्ती आणि अपार शक्तीचे प्रतीक श्री हनुमानाला नमन.',
      'hi': 'धैर्य, भक्ति और असीम शक्ति के प्रतीक श्री हनुमान को नमन।',
      'te': 'ధైర్యం, భక్తి, అపార శక్తికి ప్రతీక అయిన హనుమంతునికి నమస్కారాలు.',
      'ta': 'தைரியம், பக்தி மற்றும் பேராற்றலின் வடிவமான அனுமனுக்கு நமஸ்காரம்.',
      'ml': 'ധൈര്യത്തിൻ്റെയും ഭക്തിയുടെയും മൂർത്തിയായ ഹനുമാൻ സ്വാമിക്ക് പ്രണാമം.',
    },
    localizedDeities: {
      'kn': 'ಹನುಮಂತ',
      'mr': 'श्री हनुमान',
      'hi': 'भगवान हनुमान',
      'te': 'హనుమంతుడు',
      'ta': 'ஹனுமான்',
      'ml': 'ഹനുമാൻ',
    },
  ),
];

class JapaMalaScreen extends StatefulWidget {
  final int initialMantraIndex;

  const JapaMalaScreen({
    super.key,
    this.initialMantraIndex = 0,
  });

  @override
  State<JapaMalaScreen> createState() => _JapaMalaScreenState();
}

class _JapaMalaScreenState extends State<JapaMalaScreen>
    with TickerProviderStateMixin {
  int _currentBead = 0; // 0 to 108
  int _completedMalas = 0;
  int _totalLifetimeChants = 0;
  late int _selectedMantraIndex;
  JapaBeadType _selectedBeadType = JapaBeadType.rudraksha;
  bool _hapticEnabled = true;
  bool _soundEnabled = true;
  int _pacerIntervalSeconds = 0; // 0 = manual, 3 / 5 / 8s eyes-closed pacer
  Timer? _pacerTimer;

  late final AnimationController _beadPulseController;
  late final AnimationController _celebrationController;
  late final AudioPlayer _audioPlayer;
  late final AudioPlayer _clickPlayer;

  static const String _prefTotalChantsKey = 'bhakti_japa_lifetime_chants';
  static const String _prefCompletedMalasKey = 'bhakti_japa_completed_malas';

  @override
  void initState() {
    super.initState();
    _selectedMantraIndex = widget.initialMantraIndex.clamp(0, kPresetSacredMantras.length - 1);

    _beadPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      lowerBound: 0.93,
      upperBound: 1.07,
    );

    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _audioPlayer = AudioPlayer();
    _clickPlayer = AudioPlayer();

    _initAudioEngines();
    _loadSavedStats();
  }

  Future<void> _initAudioEngines() async {
    try {
      final session = await AudioSession.instance;
      // Configure audio session as music to play aloud regardless of silent switch
      await session.configure(const AudioSessionConfiguration.music());

      await _clickPlayer.setAsset('assets/audio/pooja/bead_click.wav');
      await _clickPlayer.setVolume(1.0);
    } catch (e) {
      debugPrint('Click player init note: $e');
    }
  }

  Future<void> _loadSavedStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        setState(() {
          _totalLifetimeChants = prefs.getInt(_prefTotalChantsKey) ?? 0;
          _completedMalas = prefs.getInt(_prefCompletedMalasKey) ?? 0;
        });
      }
    } catch (_) {}
  }

  Future<void> _saveStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefTotalChantsKey, _totalLifetimeChants);
      await prefs.setInt(_prefCompletedMalasKey, _completedMalas);
    } catch (_) {}
  }

  @override
  void dispose() {
    _pacerTimer?.cancel();
    _beadPulseController.dispose();
    _celebrationController.dispose();
    _clickPlayer.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _setPacerInterval(int seconds) {
    HapticFeedback.selectionClick();
    _pacerTimer?.cancel();
    setState(() => _pacerIntervalSeconds = seconds);
    if (seconds > 0) {
      _pacerTimer = Timer.periodic(Duration(seconds: seconds), (_) {
        if (!mounted) {
          _pacerTimer?.cancel();
          return;
        }
        _onBeadTapped();
      });
    }
  }

  static const MethodChannel _hapticChannel = MethodChannel('com.bhakti.devotional/haptics');

  void _triggerHapticTap() {
    if (!_hapticEnabled) return;
    try {
      _hapticChannel.invokeMethod('tapVibrate');
    } catch (_) {}
    HapticFeedback.heavyImpact();
    HapticFeedback.vibrate();
  }

  void _triggerHapticCelebration() {
    if (!_hapticEnabled) return;
    try {
      _hapticChannel.invokeMethod('malaCompletedVibrate');
    } catch (_) {}
    // Sustained multi-pulse vibration so devotee clearly feels the 108 completion
    HapticFeedback.vibrate();
    Future.delayed(const Duration(milliseconds: 450), () => HapticFeedback.vibrate());
    Future.delayed(const Duration(milliseconds: 900), () => HapticFeedback.vibrate());
  }

  void _onBeadTapped() {
    // 1. Prominent physical vibration and haptic feedback
    _triggerHapticTap();

    // 2. Immediate, loud acoustic wooden/crystal bead click sound
    if (_soundEnabled) {
      try {
        _clickPlayer.seek(Duration.zero);
        _clickPlayer.play();
      } catch (_) {}
    }

    _beadPulseController.forward(from: 0.93).then((_) {
      _beadPulseController.reverse();
    });

    setState(() {
      _currentBead++;
      _totalLifetimeChants++;

      // Distinct quarter-mala tactile checkpoint at beads 27, 54, 81 for eyes-closed meditation
      if (_currentBead == 27 || _currentBead == 54 || _currentBead == 81) {
        if (_hapticEnabled) {
          HapticFeedback.mediumImpact();
          Future.delayed(const Duration(milliseconds: 90), () {
            if (mounted) HapticFeedback.mediumImpact();
          });
        }
      }

      if (_currentBead >= 108) {
        _onMalaCompleted();
      }
    });

    _saveStats();
  }

  void _onMalaCompleted() {
    _completedMalas++;
    _currentBead = 0;

    _triggerHapticCelebration();

    _celebrationController.forward(from: 0.0);

    // Play loud sacred temple bell chime at 108
    if (_soundEnabled) {
      try {
        _audioPlayer.setAsset('assets/audio/pooja/temple_bell.m4a').then((_) {
          _audioPlayer.setVolume(1.0);
          _audioPlayer.play();
        });
      } catch (_) {}
    }

    final currentLang = context.read<PreferencesService>().getSelectedLanguage();
    SankalpaModel? eligibleSankalpa;
    SankalpaService? sankalpaService;
    try {
      sankalpaService = Provider.of<SankalpaService>(context, listen: false);
      eligibleSankalpa = sankalpaService.findCheckInEligibleForCategory('japa');
    } catch (_) {}

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF7A1C28),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: eligibleSankalpa != null ? 6 : 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFD4AF37), width: 1.2),
        ),
        action: eligibleSankalpa != null && sankalpaService != null
            ? SnackBarAction(
                label: currentLang == 'kn' ? 'ಸಂಕಲ್ಪ ಗುರುತಿಸಿ' : 'Log Sankalpa',
                textColor: const Color(0xFFFFE082),
                onPressed: () {
                  sankalpaService?.checkInToday(eligibleSankalpa!.id);
                },
              )
            : null,
        content: Row(
          children: [
            const Icon(Icons.stars_rounded, color: Color(0xFFFFD54F), size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DevotionalLocalizations.celebrationTitle(currentLang),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFE082),
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    DevotionalLocalizations.celebrationSubtitle(currentLang),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resetCurrentRound() {
    final currentLang = context.read<PreferencesService>().getSelectedLanguage();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFE8DCC8), width: 1.2),
        ),
        title: Text(
          DevotionalLocalizations.resetMalaTitle(currentLang),
          style: const TextStyle(color: Color(0xFF7A1C28), fontWeight: FontWeight.bold),
        ),
        content: Text(
          DevotionalLocalizations.resetMalaDesc(currentLang, _currentBead),
          style: const TextStyle(color: Color(0xFF6B584C)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              DevotionalLocalizations.cancelBtn(currentLang),
              style: const TextStyle(color: Color(0xFF6B584C)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7A1C28),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _currentBead = 0;
              });
              Navigator.of(ctx).pop();
            },
            child: Text(DevotionalLocalizations.resetBtn(currentLang)),
          ),
        ],
      ),
    );
  }

  Color _getBeadPrimaryColor(JapaBeadType type) {
    switch (type) {
      case JapaBeadType.rudraksha:
        return const Color(0xFF8D3C1B);
      case JapaBeadType.tulsi:
        return const Color(0xFFC68B4A);
      case JapaBeadType.sphatika:
        return const Color(0xFF0277BD);
      case JapaBeadType.lotusSeed:
        return const Color(0xFF4E342E);
    }
  }

  Color _getBeadAccentColor(JapaBeadType type) {
    switch (type) {
      case JapaBeadType.rudraksha:
        return const Color(0xFFD35400);
      case JapaBeadType.tulsi:
        return const Color(0xFFE0A96D);
      case JapaBeadType.sphatika:
        return const Color(0xFF4FC3F7);
      case JapaBeadType.lotusSeed:
        return const Color(0xFF795548);
    }
  }

  String getBeadName(JapaBeadType type) {
    switch (type) {
      case JapaBeadType.rudraksha:
        return 'Rudraksha (Lord Shiva)';
      case JapaBeadType.tulsi:
        return 'Tulsi (Lord Vishnu)';
      case JapaBeadType.sphatika:
        return 'Sphatika (Goddess Saraswati)';
      case JapaBeadType.lotusSeed:
        return 'Kamal Gatta (Goddess Lakshmi)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeMantra = kPresetSacredMantras[_selectedMantraIndex];
    final progress = (_currentBead / 108).clamp(0.0, 1.0);
    final currentLang = context.watch<PreferencesService>().getSelectedLanguage();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF7A1C28)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          DevotionalLocalizations.japaMalaTitle(currentLang),
          style: const TextStyle(
            color: Color(0xFF7A1C28),
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            tooltip: _hapticEnabled ? 'Haptics On' : 'Haptics Off',
            icon: Icon(
              _hapticEnabled ? Icons.vibration_rounded : Icons.smartphone_rounded,
              color: _hapticEnabled ? const Color(0xFF7A1C28) : const Color(0xFFC8A050),
            ),
            onPressed: () {
              setState(() => _hapticEnabled = !_hapticEnabled);
            },
          ),
          IconButton(
            tooltip: _soundEnabled ? 'Sound On' : 'Sound Off',
            icon: Icon(
              _soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: _soundEnabled ? const Color(0xFF7A1C28) : const Color(0xFFC8A050),
            ),
            onPressed: () {
              setState(() => _soundEnabled = !_soundEnabled);
            },
          ),
          IconButton(
            tooltip: DevotionalLocalizations.resetBtn(currentLang),
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF7A1C28)),
            onPressed: _resetCurrentRound,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Sacred Geometry Watermark
          const Positioned.fill(
            child: Center(
              child: SacredGeometryWatermark(
                size: 380,
                color: Color(0xFFD4AF37),
                opacity: 0.08,
                animateSlowRotation: true,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // 1. Mantra Selector Header (Royal White Card)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: InkWell(
                    onTap: () => _showMantraPicker(currentLang),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE8DCC8), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFC8A050).withOpacity(0.10),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8B1828), Color(0xFF6A101C)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF7A1C28).withOpacity(0.25),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Text('ॐ', style: TextStyle(color: Color(0xFFFFD54F), fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        activeMantra.getLocalizedTitle(currentLang),
                                        style: const TextStyle(
                                          color: Color(0xFF7A1C28),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.5,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '• ${activeMantra.getLocalizedDeity(currentLang)}',
                                        style: const TextStyle(color: Color(0xFF8C6D3B), fontSize: 11.5, fontWeight: FontWeight.w600),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  activeMantra.sanskrit,
                                  style: const TextStyle(
                                    color: Color(0xFF2B1810),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF7A1C28)),
                        ],
                      ),
                    ),
                  ),
                ),

                // 2. Active Chanting Bead Ring with Center Counter
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _onBeadTapped,
                    child: Center(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final ringDiameter = math.min(constraints.maxWidth * 0.88, 330.0);

                          return SizedBox(
                            width: ringDiameter,
                            height: ringDiameter,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Sacred Circular Bead Ring Painter
                                CustomPaint(
                                  size: Size(ringDiameter, ringDiameter),
                                  painter: _JapaMalaRingPainter(
                                    currentBead: _currentBead,
                                    totalBeads: 108,
                                    beadType: _selectedBeadType,
                                    primaryColor: _getBeadPrimaryColor(_selectedBeadType),
                                    accentColor: _getBeadAccentColor(_selectedBeadType),
                                  ),
                                ),

                                // Central Interactive Chanting Hub (Royal Maroon Medallion)
                                AnimatedBuilder(
                                  animation: _beadPulseController,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: _beadPulseController.value,
                                      child: child,
                                    );
                                  },
                                  child: Container(
                                    width: ringDiameter * 0.52,
                                    height: ringDiameter * 0.52,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const RadialGradient(
                                        colors: [
                                          Color(0xFF8B1828),
                                          Color(0xFF6A101C),
                                          Color(0xFF4A0A14),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: const Color(0xFFD4AF37).withOpacity(0.7 + 0.3 * progress),
                                        width: 2.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF7A1C28).withOpacity(0.35),
                                          blurRadius: 18,
                                          spreadRadius: 2,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '$_currentBead',
                                          style: const TextStyle(
                                            color: Color(0xFFFFE082),
                                            fontSize: 48,
                                            fontWeight: FontWeight.w900,
                                            height: 1.0,
                                          ),
                                        ),
                                        Text(
                                          '/ ${DevotionalLocalizations.beadsBadge(currentLang, 108)}',
                                          style: const TextStyle(
                                            color: Color(0xFFFFD54F),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.18),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: const Color(0x88FFD54F), width: 0.8),
                                          ),
                                          child: Text(
                                            DevotionalLocalizations.malaNumberBadge(currentLang, _completedMalas),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // 3. Meaning / Transliteration Card (Pristine Silk Parchment)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _onBeadTapped,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE8DCC8), width: 1.0),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFC8A050).withOpacity(0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            activeMantra.transliteration,
                            style: const TextStyle(
                              color: Color(0xFF7A1C28),
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            activeMantra.getLocalizedMeaning(currentLang),
                            style: const TextStyle(
                              color: Color(0xFF6B584C),
                              fontSize: 12,
                              height: 1.35,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 4. Bead Material Selector & Tap-To-Chant Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                  child: Column(
                    children: [
                      // Hands-Free Eyes-Closed Breathing Japa Pacer
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [0, 3, 5, 8].map((sec) {
                            final isSelected = _pacerIntervalSeconds == sec;
                            final label = sec == 0
                                ? (currentLang == 'kn' ? 'ಕೈಯಾರೆ (Manual)' : 'Manual Tap')
                                : (currentLang == 'kn' ? '🧘 ಸ್ವಯಂ ${sec}s' : '🧘 Pacer ${sec}s');
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: ChoiceChip(
                                label: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : const Color(0xFF5D4037),
                                  ),
                                ),
                                selected: isSelected,
                                selectedColor: sec == 0 ? const Color(0xFF7A1C28) : const Color(0xFF1B5E20),
                                backgroundColor: const Color(0xFFFFFAF0),
                                visualDensity: VisualDensity.compact,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: isSelected
                                        ? (sec == 0 ? const Color(0xFF7A1C28) : const Color(0xFF2E7D32))
                                        : const Color(0xFFE8DCC8),
                                  ),
                                ),
                                onSelected: (_) => _setPacerInterval(sec),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Bead Selector Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: JapaBeadType.values.map((type) {
                            final isSelected = _selectedBeadType == type;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: ChoiceChip(
                                label: Text(
                                  DevotionalLocalizations.beadTypeName(type.name, currentLang),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : const Color(0xFF6B584C),
                                  ),
                                ),
                                selected: isSelected,
                                selectedColor: const Color(0xFF7A1C28),
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: BorderSide(
                                    color: isSelected ? const Color(0xFF7A1C28) : const Color(0xFFE8DCC8),
                                  ),
                                ),
                                onSelected: (_) {
                                  HapticFeedback.mediumImpact();
                                  setState(() => _selectedBeadType = type);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Large Sacred Chanting Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _onBeadTapped,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7A1C28),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                              side: const BorderSide(color: Color(0xFFD4AF37), width: 1.2),
                            ),
                            elevation: 4,
                            shadowColor: const Color(0xFF7A1C28).withOpacity(0.35),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.touch_app_rounded, color: Color(0xFFFFD54F), size: 22),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  DevotionalLocalizations.tapToChant(currentLang),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        DevotionalLocalizations.lifetimeChantsText(currentLang, _totalLifetimeChants),
                        style: const TextStyle(color: Color(0xFF8C6D3B), fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMantraPicker(String currentLang) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: Color(0xFFE8DCC8), width: 1.2),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: Color(0xFF7A1C28), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      DevotionalLocalizations.chooseMantra(currentLang),
                      style: const TextStyle(
                        color: Color(0xFF7A1C28),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: kPresetSacredMantras.length,
                    separatorBuilder: (_, __) => const Divider(color: Color(0xFFE8DCC8)),
                    itemBuilder: (context, i) {
                      final item = kPresetSacredMantras[i];
                      final isSelected = i == _selectedMantraIndex;

                      return ListTile(
                        dense: true,
                        selected: isSelected,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        tileColor: isSelected ? const Color(0xFFFAF4EB) : Colors.transparent,
                        title: Text(
                          item.getLocalizedTitle(currentLang),
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF7A1C28) : const Color(0xFF2B1810),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          '${item.sanskrit} • ${item.getLocalizedDeity(currentLang)}',
                          style: const TextStyle(color: Color(0xFF6B584C), fontSize: 12),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle_rounded, color: Color(0xFF7A1C28), size: 20)
                            : null,
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          setState(() => _selectedMantraIndex = i);
                          Navigator.of(ctx).pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Custom Painter that accurately plots 108 Sacred Beads along an ornate loop
class _JapaMalaRingPainter extends CustomPainter {
  final int currentBead;
  final int totalBeads;
  final JapaBeadType beadType;
  final Color primaryColor;
  final Color accentColor;

  _JapaMalaRingPainter({
    required this.currentBead,
    required this.totalBeads,
    required this.beadType,
    required this.primaryColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 18;

    // 1. Base Silk String Line (Sutra)
    final threadPaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.6)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, threadPaint);

    // 2. Draw 108 Beads
    const int count = 108;
    for (int i = 0; i < count; i++) {
      final angle = -math.pi / 2 + (i * 2 * math.pi / count);
      final bx = center.dx + radius * math.cos(angle);
      final by = center.dy + radius * math.sin(angle);
      final beadCenter = Offset(bx, by);

      final isPast = i < currentBead;
      final isActive = i == currentBead;
      final isCheckpoint = i == 27 || i == 54 || i == 81;

      final beadRadius = isActive ? 7.8 : (isCheckpoint ? 5.8 : (isPast ? 4.8 : 3.8));

      final beadPaint = Paint();
      if (isActive) {
        beadPaint.color = const Color(0xFFD35400);
        // Double aura halo around active bead for orbital breathing feel
        canvas.drawCircle(
          beadCenter,
          beadRadius + 6.5,
          Paint()
            ..color = const Color(0xFFFFD54F).withOpacity(0.32),
        );
        canvas.drawCircle(
          beadCenter,
          beadRadius + 4.0,
          Paint()
            ..color = const Color(0xFFFFB300).withOpacity(0.6)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
      } else if (isCheckpoint) {
        beadPaint.color = const Color(0xFFD4AF37);
      } else if (isPast) {
        beadPaint.color = accentColor;
      } else {
        beadPaint.color = primaryColor;
      }

      canvas.drawCircle(beadCenter, beadRadius, beadPaint);

      // Specular highlight on bead
      if (beadType == JapaBeadType.sphatika) {
        canvas.drawCircle(
          Offset(beadCenter.dx - 1.2, beadCenter.dy - 1.2),
          beadRadius * 0.35,
          Paint()..color = Colors.white.withOpacity(0.8),
        );
      }
    }

    // 3. Meru Bead (Guru Bead) at 12 o'clock with tassel
    final meruAngle = -math.pi / 2;
    final mx = center.dx + radius * math.cos(meruAngle);
    final my = center.dy + radius * math.sin(meruAngle);

    final meruPaint = Paint()..color = const Color(0xFFD4AF37);
    canvas.drawCircle(Offset(mx, my), 8.5, meruPaint);
    canvas.drawCircle(
      Offset(mx, my),
      5.0,
      Paint()..color = const Color(0xFF7A1C28),
    );
  }

  @override
  bool shouldRepaint(covariant _JapaMalaRingPainter oldDelegate) =>
      oldDelegate.currentBead != currentBead ||
      oldDelegate.beadType != beadType ||
      oldDelegate.primaryColor != primaryColor;
}
