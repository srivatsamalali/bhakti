import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/translation/song_translation_service.dart';

/// Devotional Song Model
class SongModel {
  final String id;
  final String title;
  final Map<String, String>? titleLocalized;
  final String language;
  final String categoryId;
  final String? categoryName;
  final String deity;
  final Map<String, String>? deityLocalized;
  final String description;
  final String? artist;
  final String? album;
  final String imageUrl;
  final String audioUrl;
  final int duration; // in seconds
  final String? lyrics;
  final Map<String, String>? lyricsLocalized;
  final Map<String, String>? meaningLocalized;
  final String? licenseInfo;
  final bool isPublicDomain;
  final bool published;
  final DateTime createdAt;
  final DateTime updatedAt;

  SongModel({
    required this.id,
    required this.title,
    this.titleLocalized,
    required this.language,
    required this.categoryId,
    this.categoryName,
    required this.deity,
    this.deityLocalized,
    required this.description,
    this.artist,
    this.album,
    required this.imageUrl,
    required this.audioUrl,
    required this.duration,
    this.lyrics,
    this.lyricsLocalized,
    this.meaningLocalized,
    this.licenseInfo,
    this.isPublicDomain = true,
    this.published = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Canonical multi-language dictionary for sacred devotional titles
  static const Map<String, Map<String, String>> kCanonicalTitles = {
    'Gayatri Mantra': {
      'kn': 'ಗಾಯತ್ರಿ ಮಂತ್ರ',
      'hi': 'गायत्री मंत्र',
      'te': 'గాయత్రీ మంత్రం',
      'ta': 'காயத்ரி மந்திரம்',
      'ml': 'ഗായത്രീ മന്ത്രം',
      'mr': 'गायत्री मंत्र',
    },
    'Ganesha Mantra': {
      'kn': 'ಗಣೇಶ ಮಂತ್ರ',
      'hi': 'गणेश मंत्र',
      'te': 'గణేశ మంత్రం',
      'ta': 'விநாயகர் மந்திரம்',
      'ml': 'ഗണേശ മന്ത്രം',
      'mr': 'गणेश मंत्र',
    },
    'Maha Mrityunjaya Mantra': {
      'kn': 'ಮಹಾ ಮೃತ್ಯುಂಜಯ ಮಂತ್ರ',
      'hi': 'महा मृत्युंजय मंत्र',
      'te': 'మహా మృత్యుంజయ మంత్రం',
      'ta': 'மகா மிருத்யுஞ்சய மந்திரம்',
      'ml': 'മഹാ മൃത്യുഞ്ജയ മന്ത്രം',
      'mr': 'महा मृत्युंजय मंत्र',
    },
    'Om Namah Shivaya': {
      'kn': 'ಓಂ ನಮಃ ಶಿವಾಯ',
      'hi': 'ॐ नमः शिवाय',
      'te': 'ఓం నమః శివాయ',
      'ta': 'ஓம் நம சிவாய',
      'ml': 'ഓം നമഃ ശിവായ',
      'mr': 'ॐ नमः शिवाय',
    },
    'Om Jai Jagdish Hare': {
      'kn': 'ಓಂ ಜೈ ಜಗದೀಶ ಹರೇ',
      'hi': 'ॐ जय जगदीश हरे',
      'te': 'ఓం జై జగదీశ హరే',
      'ta': 'ஓம் ஜெய் ஜெகதீச ஹரே',
      'ml': 'ഓം ജയ് ജഗദീശ ഹരേ',
      'mr': 'ॐ जय जगदीश हरे',
    },
    'Sukhkarta Dukhharta': {
      'kn': 'ಸುಖಕರ್ತಾ ದುಃಖಹರ್ತಾ',
      'hi': 'सुखकर्ता दुखहर्ता',
      'te': 'సుఖకర్త దుఃఖహర్త',
      'ta': 'சுககர்தா துக்கஹர்தா',
      'ml': 'സുഖകർത ദുഃഖഹർത',
      'mr': 'सुखकर्ता दुःखहर्ता',
    },
    'Hanuman Aarti': {
      'kn': 'ಹನುಮಾನ್ ಆರತಿ',
      'hi': 'हनुमान आरती',
      'te': 'హనుమాన్ హారతి',
      'ta': 'ஹனுமான் ஆரத்தி',
      'ml': 'ഹനുമാൻ ആരതി',
      'mr': 'हनुमान आरती',
    },
    'Lakshmi Aarti': {
      'kn': 'ಲಕ್ಷ್ಮಿ ಆರತಿ',
      'hi': 'लक्ष्मी आरती',
      'te': 'లక్ష్మీ హారతి',
      'ta': 'லட்சுமி ஆரத்தி',
      'ml': 'ലക്ഷ്മി ആരതി',
      'mr': 'लक्ष्मी आरती',
    },
    'Hanuman Chalisa': {
      'kn': 'ಹನುಮಾನ್ ಚಾಲೀಸಾ',
      'hi': 'हनुमान चालीसा',
      'te': 'హనుమాన్ చాలీసా',
      'ta': 'ஹனுமான் சாலிசா',
      'ml': 'ഹനുമാൻ ചാലീസ',
      'mr': 'हनुमान चालीसा',
    },
    'Sri Suktam': {
      'kn': 'ಶ್ರೀ ಸೂಕ್ತಂ',
      'hi': 'श्री सूक्तम्',
      'te': 'శ్రీ సూక్తం',
      'ta': 'ஸ்ரீ சூக்தம்',
      'ml': 'ശ്രീ സൂക്തം',
      'mr': 'श्री सूक्तम्',
    },
    'Venkateshwara Suprabhatam': {
      'kn': 'ವೆಂಕಟೇಶ್ವರ ಸುಪ್ರಭಾತಂ',
      'hi': 'वेंकटेश्वर सुप्रभातम्',
      'te': 'వేంకటేశ్వర సుప్రభాతం',
      'ta': 'வெங்கடேஸ்வர சுப்ரபாதம்',
      'ml': 'വെങ്കടേശ്വര സുപ്രഭാതം',
      'mr': 'व्यंकटेश्वर सुप्रभातम्',
    },
    'Vishnu Sahasranamam': {
      'kn': 'ವಿಷ್ಣು ಸಹಸ್ರನಾಮ',
      'hi': 'विष्णु सहस्रनाम',
      'te': 'విష్ణు సహస్రనామ',
      'ta': 'விஷ்ணு சஹஸ்ரநாமம்',
      'ml': 'വിഷ്ണു സഹസ്രനാമം',
      'mr': 'विष्णू सहस्रनाम',
    },
    'Lalitha Sahasranamam': {
      'kn': 'ಲಲಿತಾ ಸಹಸ್ರನಾಮ',
      'hi': 'ललिता सहस्रनाम',
      'te': 'లలితా సహస్రనామ',
      'ta': 'லலிதா சஹஸ்ரநாமம்',
      'ml': 'ലളിതാ സഹസ്രനാമം',
      'mr': 'ललिता सहस्रनाम',
    },
    'Lingashtakam': {
      'kn': 'ಲಿಂಗಾಷ್ಟಕಂ',
      'hi': 'लिंगाष्टकम्',
      'te': 'లింగాష్టకం',
      'ta': 'லிங்காஷ்டகம்',
      'ml': 'ലിംഗാഷ്ടകം',
      'mr': 'लिंगाष्टकम्',
    },
    'Maruti Stotram': {
      'kn': 'ಮಾರುತಿ ಸ್ತೋತ್ರ',
      'hi': 'मारुति स्तोत्र',
      'te': 'మారుతి స్తోత్రం',
      'ta': 'மாருதி ஸ்தோத்திரம்',
      'ml': 'മാരുതി സ്തോത്രം',
      'mr': 'मारुती स्तोत्र',
    },
    'Achyutam Keshavam': {
      'kn': 'ಅಚ್ಯುತಂ ಕೇಶವಂ',
      'hi': 'अच्युतं केशवं',
      'te': 'అచ్యుతం కేశవం',
      'ta': 'அச்யுதம் கேசவம்',
      'ml': 'അച്യുതം കേശവം',
      'mr': 'अच्युतं केशवं',
    },
    'Nama Ramayana': {
      'kn': 'ನಾಮ ರಾಮಾಯಣ',
      'hi': 'नाम रामायण',
      'te': 'ನಾమ రామాయణం',
      'ta': 'நாம ராமாயணம்',
      'ml': 'നാമ രാമായണം',
      'mr': 'नाम रामायण',
    },
    'Bhagyada Lakshmi Baramma': {
      'kn': 'ಭಾಗ್ಯದ ಲಕ್ಷ್ಮಿ ಬಾರಮ್ಮ',
      'hi': 'भाग्यदा लक्ष्मी बारम्मा',
      'te': 'భాగ్యదా లక్ష్మీ బారమ్మ',
      'ta': 'பாக்யதா லக்ஷ்மி பாரம்மா',
      'ml': 'ഭാഗ്യദാ ലക്ഷ്മി ബാരമ്മ',
      'mr': 'भाग्यदा लक्ष्मी बारम्मा',
    },
    'Shiva Tandava Stotram': {
      'kn': 'ಶಿವ ತಾಂಡವ ಸ್ತೋತ್ರ',
      'hi': 'शिव तांडव स्तोत्र',
      'te': 'శివ తాండవ స్తోత్రం',
      'ta': 'சிவ தாண்டவ ஸ்தோத்திரம்',
      'ml': 'ശിവ താണ്ഡവ സ്തോത്രം',
      'mr': 'शिव तांडव स्तोत्र',
    },
    'Raghupati Raghava Raja Ram': {
      'kn': 'ರಘುಪತಿ ರಾಘವ ರಾಜಾರಾಮ್',
      'hi': 'रघुपति राघव राजा राम',
      'te': 'రఘుపతి రాఘవ రాజారామ్',
      'ta': 'ரகுபதி ராகவ ராஜாராம்',
      'ml': 'രഘുപതി രാഘവ രാജാറാം',
      'mr': 'रघुपति राघव राजा राम',
    },
    'Raghupati Raghav Raja Ram': {
      'kn': 'ರಘುಪತಿ ರಾಘವ ರಾಜಾರಾಮ್',
      'hi': 'रघुपति राघव राजा राम',
      'te': 'రఘుపతి రాఘవ రాజారామ్',
      'ta': 'ரகுபதி ராகவ ராஜாராம்',
      'ml': 'രഘുപതി രാഘവ രാജാറാം',
      'mr': 'रघुपति राघव राजा राम',
    },
    'Sri Shiva Ashtottara Shatanamavali': {
      'kn': 'ಶ್ರೀ ಶಿವ ಅಷ್ಟೋತ್ತರ ಶತನಾಮಾವಳಿ',
      'hi': 'श्री शिव अष्टोत्तर शतनामावली',
      'te': 'శ్రీ శివ అష్టోత్తర శతనామావళి',
      'ta': 'ஸ்ரீ சிவ அஷ்டோத்தர சதநாமாவளி',
      'ml': 'ശ്രീ ശിവ അഷ്ടോത്തര ശതനാമാവലി',
      'mr': 'श्री शिव अष्टोत्तर शतनामावली',
    },
    'Sri Ramachandra Kripalu Bhajamana Stuti': {
      'kn': 'ಶ್ರೀ ರಾಮಚಂದ್ರ ಕೃಪಾಳು ಭಜಮನ ಸ್ತುತಿ',
      'hi': 'श्री रामचंद्र कृपालु भजमन स्तुति',
      'te': 'శ్రీ రామచంద్ర కృపాళు భజమన స్తుతి',
      'ta': 'ஸ்ரீ ராமசந்திர கிருபாலு பஜமன ஸ்துதி',
      'ml': 'ശ്രീ രാമചന്ദ്ര കൃപാലു ഭജമന സ്തുതി',
      'mr': 'श्री रामचंद्र कृपालु भजमन स्तुती',
    },
    'Aditya Hridaya Stotram': {
      'kn': 'ಆದಿತ್ಯ ಹೃದಯ ಸ್ತೋತ್ರ',
      'hi': 'आदित्य हृदय स्तोत्र',
      'te': 'ఆదిత్య హృదయ స్తోత్రం',
      'ta': 'ஆதித்ய ஹிருதய ஸ்தோத்திரம்',
      'ml': 'ആദിത്യ ഹൃദയ സ്തോത്രം',
      'mr': 'आदित्य हृदय स्तोत्र',
    },
    'Kanakadhara Stotram': {
      'kn': 'ಕನಕಧಾರಾ ಸ್ತೋತ್ರ',
      'hi': 'कनकधारा स्तोत्र',
      'te': 'కనకధారా స్తోత్రం',
      'ta': 'கனகதாரா ஸ்தோத்திரம்',
      'ml': 'കനകധാരാ സ്തോത്രം',
      'mr': 'कनकधारा स्तोत्र',
    },
  };

  /// Canonical multi-language dictionary for deities
  static const Map<String, Map<String, String>> kCanonicalDeities = {
    'Lord Shiva': {
      'kn': 'ಶಿವ',
      'hi': 'भगवान शिव',
      'te': 'శివుడు',
      'ta': 'சிவபெருமான்',
      'ml': 'ശിവൻ',
      'mr': 'भगवान शिव',
    },
    'Lord Ganesha': {
      'kn': 'ಗಣೇಶ',
      'hi': 'भगवान गणेश',
      'te': 'గణేశుడు',
      'ta': 'விநாயகர்',
      'ml': 'ഗണേശൻ',
      'mr': 'गणेश',
    },
    'Lord Vishnu': {
      'kn': 'ವಿಷ್ಣು',
      'hi': 'भगवान विष्णु',
      'te': 'విష్ణువు',
      'ta': 'விஷ்ணு',
      'ml': 'വിഷ്ണു',
      'mr': 'भगवान विष्णू',
    },
    'Lord Venkateshwara': {
      'kn': 'ಶ್ರೀನಿವಾಸ',
      'hi': 'श्री वेंकटेश्वर',
      'te': 'శ్రీనివాసుడు',
      'ta': 'சீனிவாசன்',
      'ml': 'ശ്രീ ವെങ്കಟೇಶ್ವರನ್',
      'mr': 'श्री व्यंकटेश्वर',
    },
    'Lord Krishna': {
      'kn': 'ಶ್ರೀಕೃಷ್ಣ',
      'hi': 'श्रीकृष्ण',
      'te': 'శ్రీకృష్ణుడు',
      'ta': 'ஸ்ரீகிருஷ்ணர்',
      'ml': 'ശ്രീകൃഷ്ണൻ',
      'mr': 'श्रीकृष्ण',
    },
    'Lord Rama': {
      'kn': 'ಶ್ರೀರಾಮ',
      'hi': 'श्रीराम',
      'te': 'శ్రీరాముడు',
      'ta': 'ஸ்ரீராமர்',
      'ml': 'ശ്രീരാമൻ',
      'mr': 'श्रीराम',
    },
    'Lord Hanuman': {
      'kn': 'ಆಂಜನೇಯ',
      'hi': 'हनुमान',
      'te': 'ఆంజనేయుడు',
      'ta': 'ஆஞ்சநேயர்',
      'ml': 'ഹനുമാൻ',
      'mr': 'हनुमान',
    },
    'Goddess Lakshmi': {
      'kn': 'ಲಕ್ಷ್ಮಿ',
      'hi': 'देवी लक्ष्मी',
      'te': 'లక్ష్మీ దేవి',
      'ta': 'லட்சுமி',
      'ml': 'ലക്ഷ്മി',
      'mr': 'लक्ष्मी देवी',
    },
    'Universal Mother': {
      'kn': 'ವೇದಮಾತೆ ಗಾಯತ್ರಿ',
      'hi': 'माँ गायत्री',
      'te': 'గాయత్రీ దేవి',
      'ta': 'காயத்ரி தேவி',
      'ml': 'ഗായത്രീ ദേവി',
      'mr': 'गायत्री देवी',
    },
    'Goddess Lalitha': {
      'kn': 'ಲಲಿತಾ ತ್ರಿಪುರಸುಂದರಿ',
      'hi': 'ललिता देवी',
      'te': 'లలితా దేవి',
      'ta': 'லலிதா தேவி',
      'ml': 'ലളിതാ ദേവി',
      'mr': 'ललिता देवी',
    },
    'Lord Subrahmanya': {
      'kn': 'ಸುಬ್ರಹ್ಮಣ್ಯ ಸ್ವಾಮಿ',
      'hi': 'भगवान सुब्रह्मण्य / मुरुगन',
      'te': 'సుబ్రహ్మణ్య స్వామి',
      'ta': 'முருகப் பெருமான்',
      'ml': 'സുബ്രഹ്മണ്യസ്വാമി',
      'mr': 'भगवान सुब्रह्मण्य',
    },
    'Lord Murugan': {
      'kn': 'ಸುಬ್ರಹ್ಮಣ್ಯ ಸ್ವಾಮಿ',
      'hi': 'भगवान मुरुगन',
      'te': 'సుబ్రహ్మణ్య స్వామి',
      'ta': 'முருகப் பெருமான்',
      'ml': 'സുബ്രഹ്മണ്യസ്വാമി',
      'mr': 'भगवान मुरुगन',
    },
    'Lord Ayyappa': {
      'kn': 'ಅಯ್ಯಪ್ಪ ಸ್ವಾಮಿ',
      'hi': 'स्वामी अय्यप्पा',
      'te': 'అయ్యప్ప స్వామి',
      'ta': 'ஐயப்ப சுவாமி',
      'ml': 'അയ്യപ്പസ്വാമി',
      'mr': 'स्वामी अय्यप्पा',
    },
    'Goddess Saraswati': {
      'kn': 'ಸರಸ್ವತಿ ದೇವಿ',
      'hi': 'माँ सरस्वती',
      'te': 'సరస్వతీ దేవి',
      'ta': 'சரஸ்வதி தேவி',
      'ml': 'സരസ്വതീ ദേവി',
      'mr': 'सरस्वती देवी',
    },
    'Lord Narasimha': {
      'kn': 'ನರಸಿಂಹ ಸ್ವಾಮಿ',
      'hi': 'भगवान नरसिंह',
      'te': 'లక్ష్మీ నరసింహ స్వామి',
      'ta': 'நரசிம்மர்',
      'ml': 'നരസിംഹസ്വാമി',
      'mr': 'भगवान नृसिंह',
    },
    'Guru Raghavendra': {
      'kn': 'ಗುರು ರಾಘವೇಂದ್ರ ಸ್ವಾಮಿ',
      'hi': 'गुरु राघवेंद्र स्वामी',
      'te': 'గురు రాఘవేంద్ర స్వామి',
      'ta': 'ஸ்ரீ ராகவேந்திரர்',
      'ml': 'ഗുരു രാഘവേന്ദ്രസ്വാമി',
      'mr': 'गुरु राघवेंद्र स्वामी',
    },
    'Bhagavad Gita': {
      'kn': 'ಶ್ರೀಮದ್ ಭಗವದ್ಗೀತೆ',
      'hi': 'श्रीमद्भगवद्गीता',
      'te': 'శ్రీమద్ భగవద్గీత',
      'ta': 'ஸ்ரீமத் பகவத்கீதை',
      'ml': 'ശ്രീമദ് ഭഗവദ്ഗീത',
      'mr': 'श्रीमद्भगवद्गीता',
    },
  };

  /// Resolves the title dynamically based on active locale code (kn, en, hi, ta, ml, te, mr)
  String getLocalizedTitle(String langCode) {
    if (langCode == 'en') return title;

    if (titleLocalized != null &&
        titleLocalized!.containsKey(langCode) &&
        titleLocalized![langCode] != null &&
        titleLocalized![langCode]!.trim().isNotEmpty) {
      return titleLocalized![langCode]!;
    }

    // Check canonical built-in devotional titles
    if (kCanonicalTitles.containsKey(title) && kCanonicalTitles[title]!.containsKey(langCode)) {
      return kCanonicalTitles[title]![langCode]!;
    }

    // Check dynamic on-device translation cache
    final translated = SongTranslationService.instance.getCachedTranslation(title, langCode);
    if (translated != null && translated.trim().isNotEmpty) {
      return translated;
    }
    // Automatically trigger on-device background translation over internet if on non-English
    SongTranslationService.instance.requestTranslation(title, langCode);

    // Fallback to Kannada if available before English
    if (titleLocalized != null && titleLocalized!.containsKey('kn')) {
      return titleLocalized!['kn']!;
    }
    if (kCanonicalTitles.containsKey(title) && kCanonicalTitles[title]!.containsKey('kn')) {
      return kCanonicalTitles[title]!['kn']!;
    }
    return title;
  }

  /// Resolves deity name dynamically based on active locale code
  String getLocalizedDeity(String langCode) {
    if (langCode == 'en') return deity;

    if (deityLocalized != null && deityLocalized!.containsKey(langCode)) {
      return deityLocalized![langCode]!;
    }

    // Check canonical built-in devotional deities
    if (kCanonicalDeities.containsKey(deity) && kCanonicalDeities[deity]!.containsKey(langCode)) {
      return kCanonicalDeities[deity]![langCode]!;
    }

    if (deityLocalized != null && deityLocalized!.containsKey('kn')) {
      return deityLocalized!['kn']!;
    }
    if (kCanonicalDeities.containsKey(deity) && kCanonicalDeities[deity]!.containsKey('kn')) {
      return kCanonicalDeities[deity]!['kn']!;
    }
    return deity;
  }

  /// Resolves lyrics dynamically in requested language (kn, en, hi, ta, ml)
  String? getLocalizedLyrics(String langCode) {
    if (lyricsLocalized != null && lyricsLocalized!.containsKey(langCode)) {
      return lyricsLocalized![langCode];
    }
    return lyrics;
  }

  /// Resolves spiritual meaning/commentary in requested language
  String? getLocalizedMeaning(String langCode) {
    if (meaningLocalized != null && meaningLocalized!.containsKey(langCode)) {
      return meaningLocalized![langCode];
    }
    return null;
  }

  /// Formatted duration string mm:ss or hh:mm:ss
  String get formattedDuration {
    final minutes = (duration / 60).floor();
    final seconds = duration % 60;
    if (minutes >= 60) {
      final hours = (minutes / 60).floor();
      final remMinutes = minutes % 60;
      return '${hours.toString().padLeft(2, '0')}:${remMinutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  factory SongModel.fromJson(Map<String, dynamic> json) {
    return SongModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      titleLocalized: json['titleLocalized'] != null
          ? Map<String, String>.from(json['titleLocalized'] as Map)
          : null,
      language: json['language'] as String? ?? 'en',
      categoryId: json['categoryId'] as String? ?? 'stotras',
      categoryName: json['categoryName'] as String?,
      deity: json['deity'] as String? ?? '',
      deityLocalized: json['deityLocalized'] != null
          ? Map<String, String>.from(json['deityLocalized'] as Map)
          : null,
      description: json['description'] as String? ?? '',
      artist: json['artist'] as String?,
      album: json['album'] as String?,
      imageUrl: json['imageUrl'] as String? ?? '',
      audioUrl: json['audioUrl'] as String? ?? '',
      duration: (json['duration'] as num?)?.toInt() ?? 0,
      lyrics: json['lyrics'] as String?,
      lyricsLocalized: json['lyricsLocalized'] != null
          ? Map<String, String>.from(json['lyricsLocalized'] as Map)
          : null,
      meaningLocalized: json['meaningLocalized'] != null
          ? Map<String, String>.from(json['meaningLocalized'] as Map)
          : null,
      licenseInfo: json['licenseInfo'] as String?,
      isPublicDomain: json['isPublicDomain'] as bool? ?? true,
      published: json['published'] as bool? ?? true,
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
    );
  }

  factory SongModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return SongModel.fromJson({
      ...data,
      'id': doc.id,
    });
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      if (titleLocalized != null) 'titleLocalized': titleLocalized,
      'language': language,
      'categoryId': categoryId,
      if (categoryName != null) 'categoryName': categoryName,
      'deity': deity,
      if (deityLocalized != null) 'deityLocalized': deityLocalized,
      'description': description,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      'imageUrl': imageUrl,
      'audioUrl': audioUrl,
      'duration': duration,
      if (lyrics != null) 'lyrics': lyrics,
      if (lyricsLocalized != null) 'lyricsLocalized': lyricsLocalized,
      if (meaningLocalized != null) 'meaningLocalized': meaningLocalized,
      if (licenseInfo != null) 'licenseInfo': licenseInfo,
      'isPublicDomain': isPublicDomain,
      'published': published,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      if (titleLocalized != null) 'titleLocalized': titleLocalized,
      'language': language,
      'categoryId': categoryId,
      if (categoryName != null) 'categoryName': categoryName,
      'deity': deity,
      if (deityLocalized != null) 'deityLocalized': deityLocalized,
      'description': description,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      'imageUrl': imageUrl,
      'audioUrl': audioUrl,
      'duration': duration,
      if (lyrics != null) 'lyrics': lyrics,
      if (lyricsLocalized != null) 'lyricsLocalized': lyricsLocalized,
      if (meaningLocalized != null) 'meaningLocalized': meaningLocalized,
      if (licenseInfo != null) 'licenseInfo': licenseInfo,
      'isPublicDomain': isPublicDomain,
      'published': published,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  SongModel copyWith({
    String? id,
    String? title,
    Map<String, String>? titleLocalized,
    String? language,
    String? categoryId,
    String? categoryName,
    String? deity,
    Map<String, String>? deityLocalized,
    String? description,
    String? artist,
    String? album,
    String? imageUrl,
    String? audioUrl,
    int? duration,
    String? lyrics,
    Map<String, String>? lyricsLocalized,
    Map<String, String>? meaningLocalized,
    String? licenseInfo,
    bool? isPublicDomain,
    bool? published,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SongModel(
      id: id ?? this.id,
      title: title ?? this.title,
      titleLocalized: titleLocalized ?? this.titleLocalized,
      language: language ?? this.language,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      deity: deity ?? this.deity,
      deityLocalized: deityLocalized ?? this.deityLocalized,
      description: description ?? this.description,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      imageUrl: imageUrl ?? this.imageUrl,
      audioUrl: audioUrl ?? this.audioUrl,
      duration: duration ?? this.duration,
      lyrics: lyrics ?? this.lyrics,
      lyricsLocalized: lyricsLocalized ?? this.lyricsLocalized,
      meaningLocalized: meaningLocalized ?? this.meaningLocalized,
      licenseInfo: licenseInfo ?? this.licenseInfo,
      isPublicDomain: isPublicDomain ?? this.isPublicDomain,
      published: published ?? this.published,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }


  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
