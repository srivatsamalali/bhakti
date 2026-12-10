import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../translation/song_translation_service.dart';

/// Model representing a sacred Srimad Bhagavatam Shloka
class BhagavatamShloka {
  final String id;
  final int skandha;
  final int adhyaya;
  final int verse;
  final String sanskrit;
  final Map<String, String> verseByLang;
  final Map<String, String> meaningByLang;
  final Map<String, String>? commentary;
  final String? significance;

  const BhagavatamShloka({
    required this.id,
    required this.skandha,
    required this.adhyaya,
    required this.verse,
    required this.sanskrit,
    required this.verseByLang,
    required this.meaningByLang,
    this.commentary,
    this.significance,
  });

  String getVerse(String lang) {
    return verseByLang[lang] ?? verseByLang['kn'] ?? verseByLang['sa'] ?? sanskrit;
  }

  String getMeaning(String lang) {
    return meaningByLang[lang] ?? meaningByLang['en'] ?? meaningByLang['kn'] ?? '';
  }

  String getReference(String lang) {
    switch (lang) {
      case 'kn':
        return 'ಸ್ಕಂಧ $skandha • ಅಧ್ಯಾಯ $adhyaya • ಶ್ಲೋಕ $verse';
      case 'te':
        return 'స్కంధం $skandha • అధ్యాయం $adhyaya • శ్లోకం $verse';
      case 'hi':
      case 'sa':
        return 'स्कन्ध $skandha • अध्याय $adhyaya • श्लोक $verse';
      case 'ta':
        return 'ஸ்கந்தம் $skandha • அத்தியாயம் $adhyaya • சுலோகம் $verse';
      case 'ml':
        return 'സ്കന്ധം $skandha • അധ്യായം $adhyaya • ശ്ലോകം $verse';
      case 'en':
      default:
        return 'Canto $skandha • Chapter $adhyaya • Verse $verse';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'skandha': skandha,
        'adhyaya': adhyaya,
        'verse': verse,
        'sanskrit': sanskrit,
        'verseByLang': verseByLang,
        'meaningByLang': meaningByLang,
        if (commentary != null) 'commentary': commentary,
        if (significance != null) 'significance': significance,
      };

  factory BhagavatamShloka.fromJson(Map<String, dynamic> json) => BhagavatamShloka(
        id: json['id'] as String? ?? 'sb_${json['skandha']}_${json['adhyaya']}_${json['verse']}',
        skandha: (json['skandha'] as num?)?.toInt() ?? 1,
        adhyaya: (json['adhyaya'] as num?)?.toInt() ?? 1,
        verse: (json['verse'] as num?)?.toInt() ?? 1,
        sanskrit: json['sanskrit'] as String? ?? '',
        verseByLang: Map<String, String>.from((json['verseByLang'] as Map?) ?? {}),
        meaningByLang: Map<String, String>.from((json['meaningByLang'] as Map?) ?? {}),
        commentary: json['commentary'] != null ? Map<String, String>.from(json['commentary'] as Map) : null,
        significance: json['significance'] as String?,
      );

  BhagavatamShloka copyWith({
    Map<String, String>? meaningByLang,
    Map<String, String>? verseByLang,
  }) {
    return BhagavatamShloka(
      id: id,
      skandha: skandha,
      adhyaya: adhyaya,
      verse: verse,
      sanskrit: sanskrit,
      verseByLang: verseByLang ?? this.verseByLang,
      meaningByLang: meaningByLang ?? this.meaningByLang,
      commentary: commentary,
      significance: significance,
    );
  }
}

/// Model representing an Adhyaya (Chapter) in Srimad Bhagavatam
class BhagavatamAdhyaya {
  final int skandha;
  final int adhyaya;
  final Map<String, String> title;
  final Map<String, String> theme;
  final int totalVerses;
  final bool isFeaturedParayana;
  final List<BhagavatamShloka> shlokas;

  const BhagavatamAdhyaya({
    required this.skandha,
    required this.adhyaya,
    required this.title,
    required this.theme,
    required this.totalVerses,
    this.isFeaturedParayana = false,
    this.shlokas = const [],
  });

  String getTitle(String lang) {
    return title[lang] ?? title['kn'] ?? title['en'] ?? 'Adhyaya $adhyaya';
  }

  String getTheme(String lang) {
    return theme[lang] ?? theme['kn'] ?? theme['en'] ?? '';
  }
}

/// Model representing one of the 12 sacred Skandhas (Cantos)
class BhagavatamSkandha {
  final int number;
  final String sanskritName;
  final Map<String, String> name;
  final Map<String, String> leelaTheme;
  final Map<String, String> summary;
  final int totalAdhyayas;
  final int totalVerses;
  final List<BhagavatamAdhyaya> adhyayas;

  const BhagavatamSkandha({
    required this.number,
    required this.sanskritName,
    required this.name,
    required this.leelaTheme,
    required this.summary,
    required this.totalAdhyayas,
    required this.totalVerses,
    this.adhyayas = const [],
  });

  String getName(String lang) {
    return name[lang] ?? name['en'] ?? name['kn'] ?? 'Skandha $number';
  }

  String getTheme(String lang) {
    return leelaTheme[lang] ?? leelaTheme['en'] ?? leelaTheme['kn'] ?? '';
  }

  String getSummary(String lang) {
    return summary[lang] ?? summary['en'] ?? summary['kn'] ?? '';
  }
}

/// Comprehensive service for Srimad Bhagavatam (12 Skandhas, 335 Adhyayas, 18,000 Shlokas)
/// with multi-language support, daily rotating shlokas, and persistent caching.
class SrimadBhagavatamService {
  static final Map<String, BhagavatamShloka> _memoryCache = {};
  static final Map<String, List<BhagavatamShloka>> _chapterCache = {};

  /// Canonical definitions for all 12 Skandhas
  static const List<BhagavatamSkandha> skandhas = [
    // 1. Skandha 1 - Adhikara Leela
    BhagavatamSkandha(
      number: 1,
      sanskritName: 'अधिकार लीला (Adhikāra Līlā)',
      totalAdhyayas: 19,
      totalVerses: 828,
      name: {
        'kn': 'ಪ್ರಥಮ ಸ್ಕಂಧ • ಅಧಿಕಾರ ಲೀಲೆ',
        'te': 'ప్రథమ స్కంధం • అధికార లీల',
        'hi': 'प्रथम स्कन्ध • अधिकार लीला',
        'ta': 'முதல் ஸ்கந்தம் • அதிகார லீலை',
        'en': 'Canto 1 • Creation of the Post-Vedic World (Adhikara Lila)',
      },
      leelaTheme: {
        'kn': 'ವ್ಯಾಸ-ನಾರದ ಸಂವಾದ • ಕುಂತೀ ಸ್ತುತಿ • ಭೀಷ್ಮ ಮುಕ್ತಿ • ಪರೀಕ್ಷಿತ ಶಾಪ',
        'te': 'వ్యాస-నారద సంవాదం • కుంతీ స్తుతి • భీష్మ మోక్షం',
        'hi': 'व्यास-नारद संवाद • कुन्ती स्तुति • भीष्म मोक्ष',
        'ta': 'வியாச-நாரத உரையாடல் • குந்தி துதி • பீஷ்மர் முக்தி',
        'en': 'Vyasa & Narada • Kunti Devi Prayers • Bhishma Stuti • Parikshit Curse',
      },
      summary: {
        'kn': 'ಶೌನಕಾದಿ ಋಷಿಗಳಿಗೆ ಸೂತ ಮುನಿಗಳ ಭಾಗವತ ಪ್ರವಚನ, ವ್ಯಾಸ ಮಹರ್ಷಿಗಳ ವಿಷಾದ ಮತ್ತು ನಾರದರ ಉಪದೇಶ, ಕುಂತೀದೇವಿಯ ಅಪ್ರತಿಮ ಭಕ್ತಿ ಪ್ರಾರ್ಥನೆ, ಭೀಷ್ಮ ಪಿತಾಮಹರ ನಿರ್ಯಾಣ ಸ್ತುತಿ, ಮತ್ತು ಶುಕಮುನಿಗಳ ಆಗಮನ.',
        'en': 'The introductory canto depicting Sage Vyasa composing the Bhagavatam under Narada guidance, Queen Kunti surrender, Bhishma liberation, and Parikshit meeting Sukadeva Gosvami.',
      },
    ),

    // 2. Skandha 2 - Sadhana Leela
    BhagavatamSkandha(
      number: 2,
      sanskritName: 'साधन लीला (Sādhana Līlā)',
      totalAdhyayas: 10,
      totalVerses: 393,
      name: {
        'kn': 'ದ್ವಿತೀಯ ಸ್ಕಂಧ • ಸಾಧನ ಲೀಲೆ',
        'te': 'ద్వితీయ స్కంధం • సాధన లీల',
        'hi': 'द्वितीय स्कन्ध • साधन लीला',
        'ta': 'இரண்டாம் ஸ்கந்தம் • சாதன லீலை',
        'en': 'Canto 2 • The Cosmic Manifestation & Sadhana',
      },
      leelaTheme: {
        'kn': 'ವಿರಾಟ ರೂಪ ಧ್ಯಾನ • ಚತುಶ್ಶ್ಲೋಕೀ ಭಾಗವತ • ಭಾಗವತ ಲಕ್ಷಣ',
        'te': 'విరాట్ రూప ధ్యానం • చతుశ్శ్లోకీ భాగవతం',
        'hi': 'विराट् रूप ध्यान • चतुःश्लोकी भागवत',
        'ta': 'விராட் ரூப தியானம் • சதுஸ்லோகி பாகவதம்',
        'en': 'Meditation on the Universal Form • Chatushloki Bhagavatam',
      },
      summary: {
        'kn': 'ಯೋಗ ಸಾಧನೆಯಿಂದ ಭಗವಂತನ ವಿರಾಟ ರೂಪದ ಧ್ಯಾನ, ಬ್ರಹ್ಮದೇವನಿಗೆ ನಾರಾಯಣನು ನೇರವಾಗಿ ಉಪದೇಶಿಸಿದ ಪರಮ ಪವಿತ್ರ ೪ ಬೀಜ ಶ್ಲೋಕಗಳಾದ "ಚತುಶ್ಶ್ಲೋಕೀ ಭಾಗವತ", ಮತ್ತು ಮಹಾಪುರಾಣದ ೧೦ ಲಕ್ಷಣಗಳು.',
        'en': 'Meditation on the Lord cosmic Virat form, and the 4 quintessential seed shlokas spoken directly by Lord Narayana to Brahma (Chatushloki Bhagavatam).',
      },
    ),

    // 3. Skandha 3 - Sarga Leela
    BhagavatamSkandha(
      number: 3,
      sanskritName: 'सर्ग लीला (Sarga Līlā)',
      totalAdhyayas: 33,
      totalVerses: 1416,
      name: {
        'kn': 'ತೃತೀಯ ಸ್ಕಂಧ • ಸರ್ಗ ಲೀಲೆ',
        'te': 'తృతీయ స్కంధం • సర్గ లీల',
        'hi': 'तृतीय स्कन्ध • सर्ग लीला',
        'ta': 'மூன்றாம் ஸ்கந்தம் • சர்க லீலை',
        'en': 'Canto 3 • The Status Quo & Primordial Creation',
      },
      leelaTheme: {
        'kn': 'ವಿದುರ-ಮೈತ್ರೇಯ ಸಂವಾದ • ವರಾಹ ಅವತಾರ • ಕಪಿಲ ಭಕ್ತಿ ಯೋಗ',
        'te': 'విదుర-మైత్రేయ సంవాదం • వరాహ అవతారం • కపిల గీత',
        'hi': 'विदुर-मैत्रेय संवाद • वराह अवतार • कपिल गीता',
        'ta': 'விதுர-மைத்ரேய உரையாடல் • வராக அவதாரம் • கபில உபதேசம்',
        'en': 'Vidura & Maitreya • Lord Varaha Avatara • Kapila Gita to Devahuti',
      },
      summary: {
        'kn': 'ಹಿರಣ್ಯಾಕ್ಷನನ್ನು ಸಂಹರಿಸಿ ಭೂಮಿಯನ್ನು ಉದ್ಧರಿಸಿದ ವರಾಹ ಅವತಾರ, ಕರ್ದಮ-ದೇವಹೂತಿಯರ ತಪಸ್ಸು, ಮತ್ತು ಭಗವಾನ್ ಕಪಿಲ ಮುನಿಗಳು ತಾಯಿ ದೇವಹೂತಿಗೆ ಬೋಧಿಸಿದ ಸಾಂಖ್ಯ ಮತ್ತು ಭಕ್ತಿ ಯೋಗ ರಹಸ್ಯ.',
        'en': 'Lord Varaha lifting the Earth and slaying Hiranyaksha, and Lord Kapila sublime teachings on pure devotional service (Bhakti Yoga) to his mother Devahuti.',
      },
    ),

    // 4. Skandha 4 - Visarga Leela
    BhagavatamSkandha(
      number: 4,
      sanskritName: 'विसर्ग लीला (Visarga Līlā)',
      totalAdhyayas: 31,
      totalVerses: 1449,
      name: {
        'kn': 'ಚತುರ್ಥ ಸ್ಕಂಧ • ವಿಸರ್ಗ ಲೀಲೆ',
        'te': 'చతుర్థ స్కంధం • విసర్గ లీల',
        'hi': 'चतुर्थ स्कन्ध • विसर्ग लीला',
        'ta': 'நான்காம் ஸ்கந்தம் • விசர்க லீலை',
        'en': 'Canto 4 • Creation of the Fourth Order & Devotion',
      },
      leelaTheme: {
        'kn': 'ದಕ್ಷ ಯಜ್ಞ • ಧ್ರುವ ಚರಿತ್ರೆ • ಪೃಥು ಮಹಾರಾಜ • ಪ್ರಾಚೇತಸರು',
        'te': 'దక్ష యజ్ఞం • ధ్రువ చరిత్ర • పృథు మహారాజు',
        'hi': 'दक्ष यज्ञ • ध्रुव चरित्र • पृथु महाराज',
        'ta': 'தட்ச யாகம் • துருவ சரித்திரம் • பிருது மகாராஜா',
        'en': 'Daksha Sacrifice • Dhruva Maharaja Stuti • King Prthu Avatara',
      },
      summary: {
        'kn': 'ಸತೀ ದೇವಿಯ ಪ್ರಾಣತ್ಯಾಗ ಮತ್ತು ದಕ್ಷ ಯಜ್ಞ ಭಂಗ, ೫ ವರ್ಷದ ಬಾಲಕ ಧ್ರುವನ ಕಠಿಣ ತಪಸ್ಸು ಮತ್ತು ಧ್ರುವ ಸ್ತುತಿ, ಪೃಥು ಮಹಾರಾಜರ ಗೋರೂಪ ಧರೆ ದೋಹನ, ಮತ್ತು ಪುರಂಜನ ಉಪಾಖ್ಯಾನ.',
        'en': 'The boy saint Dhruva intense tapasya, divine vision, and celebrated Dhruva Stuti, King Prthu righteous rule, and the allegory of Puranjana.',
      },
    ),

    // 5. Skandha 5 - Sthana Leela
    BhagavatamSkandha(
      number: 5,
      sanskritName: 'स्थान लीला (Sthāna Līlā)',
      totalAdhyayas: 26,
      totalVerses: 667,
      name: {
        'kn': 'ಪಂಚಮ ಸ್ಕಂಧ • ಸ್ಥಾನ ಲೀಲೆ',
        'te': 'పంచమ స్కంధం • స్థాన లీల',
        'hi': 'पंचम स्कन्ध • स्थान लीला',
        'ta': 'ஐந்தாம் ஸ்கந்தம் • ஸ்தான லீலை',
        'en': 'Canto 5 • The Creative Impetus & Cosmic Order',
      },
      leelaTheme: {
        'kn': 'ಋಷಭದೇವ • ಜಡ ಭರತ ಚರಿತ್ರೆ • ರಹೂಗಣ ಸಂವಾದ • ಬ್ರಹ್ಮಾಂಡ ವರ್ಣನೆ',
        'te': 'ఋషభదేవ • జడ భరత చరిత్ర • బ్రహ్మాండ వర్ణన',
        'hi': 'ऋषभदेव • जड़ भरत चरित्र • ब्रह्माण्ड वर्णन',
        'ta': 'ரிஷபதேவர் • ஜட பரதர் • பிரம்மாண்ட விளக்கம்',
        'en': 'Rishabhadeva Teachings • Jada Bharata Self-Realization • Vedic Cosmology',
      },
      summary: {
        'kn': 'ಋಷಭದೇವರ ಪರಮಹಂಸ ಉಪದೇಶ, ಭರತ ಮಹಾರಾಜರ ಜಿಂಕೆ ಮೋಹ ಮತ್ತು ಜಡಭರತರಾಗಿ ರಹೂಗಣ ರಾಜನಿಗೆ ಆತ್ಮಜ್ಞಾನ ಬೋಧನೆ, ಹಾಗೂ ಸೂರ್ಯ-ಗ್ರಹಗಳ ಸಂಚಾರ ಮತ್ತು ಬ್ರಹ್ಮಾಂಡ ಕೋಶ ವರ್ಣನೆ.',
        'en': 'Lord Rishabhadeva instructions on transcendence, the story of King Bharata and Jada Bharata enlightening King Rahugana, and Vedic cosmic geography.',
      },
    ),

    // 6. Skandha 6 - Poshana Leela
    BhagavatamSkandha(
      number: 6,
      sanskritName: 'पोषण लीला (Poṣaṇa Līlā)',
      totalAdhyayas: 19,
      totalVerses: 851,
      name: {
        'kn': 'ಷಷ್ಠ ಸ್ಕಂಧ • ಪೋಷಣ ಲೀಲೆ',
        'te': 'షష్ఠ స్కంధం • పోషణ లీల',
        'hi': 'षष्ठ स्कन्ध • पोषण लीला',
        'ta': 'ஆறாம் ஸ்கந்தம் • போஷண லீலை',
        'en': 'Canto 6 • Prescribed Duties & Divine Protection',
      },
      leelaTheme: {
        'kn': 'ಅಜಾಮಿಳ ಮೋಕ್ಷ • ನಾರಾಯಣ ನಾಮ ಮಹಿಮೆ • ವೃತ್ರಾಸುರ • ಚಿತ್ರಕೇತು',
        'te': 'అజామిళ మోక్షం • నారాయణ నామ మహిమ • వృత్రాసురుడు',
        'hi': 'अजामिल मोक्ष • नारायण नाम महिमा • वृत्रासुर',
        'ta': 'அஜாமிள மோட்சம் • நாராயண நாம மகிமை • விருத்திராசுரன்',
        'en': 'Ajamila Deliverance • Supreme Power of the Holy Name • Vritrasura Prayers',
      },
      summary: {
        'kn': 'ಮರಣ ಸಮಯದಲ್ಲಿ ಮಗನನ್ನು ಕರೆದ ನೆಪದಿಂದ "ನಾರಾಯಣ" ಎಂದ ಅಜಾಮಿಳನ ಮಹಾ ಮುಕ್ತಿ, ಯಮದೂತರು ಮತ್ತು ವಿಷ್ಣುದೂತರ ಸಂವಾದ, ಮಹಾಭಕ್ತ ವೃತ್ರಾಸುರನ ಚರಿತ್ರೆ, ಮತ್ತು ಚಿತ್ರಕೇತು ರಾಜನ ಶೋಕ ಪರಿಹಾರ.',
        'en': 'The deliverance of Ajamila demonstrating the absolute power of chanting the name Narayana even unconsciously, and the elevated devotion of Vritrasura.',
      },
    ),

    // 7. Skandha 7 - Uti Leela
    BhagavatamSkandha(
      number: 7,
      sanskritName: 'ऊति लीला (Ūti Līlā)',
      totalAdhyayas: 15,
      totalVerses: 750,
      name: {
        'kn': 'ಸಪ್ತಮ ಸ್ಕಂಧ • ಊತಿ ಲೀಲೆ',
        'te': 'సప్తమ స్కంధం • ఊతి లీల',
        'hi': 'सप्तम स्कन्ध • ऊति लीला',
        'ta': 'ஏழாம் ஸ்கந்தம் • ஊதி லீலை',
        'en': 'Canto 7 • The Science of God & Prahlada Charitra',
      },
      leelaTheme: {
        'kn': 'ಪ್ರಹ್ಲಾದ ಭಕ್ತಿ • ಹಿರಣ್ಯಕಶಿಪು ಸಂಹಾರ • ನರಸಿಂಹ ಅವತಾರ • ಸದಾಚಾರ',
        'te': 'ప్రహ్లాద చరిత్ర • నరసింహ అవతారం • వర్ణాశ్రమ ధర్మం',
        'hi': 'प्रह्लाद चरित्र • नृसिंह अवतार • प्रह्लाद स्तुति',
        'ta': 'பிரகலாத பக்தி • நரசிம்ம அவதாரம் • பிரகலாத துதி',
        'en': 'Prahlada Unshakable Devotion • Lord Narasimha Avatara • Prahlada Stuti',
      },
      summary: {
        'kn': 'ಮಾತೃಗರ್ಭದಲ್ಲೇ ನಾರದರಿಂದ ಹರಿಭಕ್ತಿ ಕಲಿತ ಪ್ರಹ್ಲಾದನ ಅಚಲ ಶ್ರದ್ಧೆ, ಕಂಬದಿಂದ ಪ್ರಕಟವಾದ ಉಗ್ರ ನರಸಿಂಹ ಸ್ವಾಮಿಯ ಹಿರಣ್ಯಕಶಿಪು ಸಂಹಾರ, ಮತ್ತು ಪ್ರಹ್ಲಾದನ ಶಾಂತ ಸ್ತುತಿ.',
        'en': 'The glorious devotion of child Prahlada amidst persecution, the appearance of Lord Narasimha from the pillar to protect his devotee, and Prahlada prayers.',
      },
    ),

    // 8. Skandha 8 - Manvantara Leela
    BhagavatamSkandha(
      number: 8,
      sanskritName: 'मन्वन्तर लीला (Manvantara Līlā)',
      totalAdhyayas: 24,
      totalVerses: 938,
      name: {
        'kn': 'ಅಷ್ಟಮ ಸ್ಕಂಧ • ಮನ್ವಂತರ ಲೀಲೆ',
        'te': 'అష్టమ స్కంధం • మన్వంతర లీల',
        'hi': 'अष्टम स्कन्ध • मन्वन्तर लीला',
        'ta': 'எட்டாம் ஸ்கந்தம் • மன்வந்திர லீலை',
        'en': 'Canto 8 • Cosmic Ages & Divine Deliverances',
      },
      leelaTheme: {
        'kn': 'ಗಜೇಂದ್ರ ಮೋಕ್ಷ • ಸಮುದ್ರ ಮಂಥನ • ಕೂರ್ಮ • ವಾಮನ ಅವತಾರ • ಮತ್ಸ್ಯ',
        'te': 'గజేంద్ర మోక్షం • సముద్ర మథనం • వామన బలి సంవాదం',
        'hi': 'गजेन्द्र मोक्ष • समुद्र मन्थन • वामन अवतार',
        'ta': 'கஜேந்திர மோட்சம் • பாற்கடல் கடைதல் • வாமனர்',
        'en': 'Gajendra Moksha Stuti • Ocean Churning • Kurma • Vamana Avatara & King Bali',
      },
      summary: {
        'kn': 'ಮೊಸಳೆಯ ಬಾಯಿಗೆ ಸಿಲುಕಿ ಕಮಲಪುಷ್ಪ ಹಿಡಿದು ಮೊರೆಹೊಕ್ಕ ಗಜರಾಜನಿಗೆ ಮೋಕ್ಷವಿತ್ತ ಗಜೇಂದ್ರ ಮೋಕ್ಷ ಸ್ತೋತ್ರ, ಕ್ಷೀರಸಾಗರ ಮಂಥನ ಮತ್ತು ಧನ್ವಂತರಿ-ಮೋಹಿನಿ ಲೀಲೆ, ವಾಮನಾವತಾರ ಮತ್ತು ಬಲಿಚಕ್ರವರ್ತಿಯ ತ್ರಿವಿಕ್ರಮ ಶರಣಾಗತಿ.',
        'en': 'The celebrated Gajendra Moksha hymn of absolute surrender, the churning of the milk ocean, Mohini Murti, and Lord Vamana measuring the cosmos to bless Bali Maharaja.',
      },
    ),

    // 9. Skandha 9 - Ishanukatha Leela
    BhagavatamSkandha(
      number: 9,
      sanskritName: 'ईशानु Fur लीला (Īśānukathā Līlā)',
      totalAdhyayas: 24,
      totalVerses: 960,
      name: {
        'kn': 'ನವಮ ಸ್ಕಂಧ • ಈಶಾನುಕಥಾ ಲೀಲೆ',
        'te': 'నవమ స్కంధం • ఈశానుకథా లీల',
        'hi': 'नवम स्कन्ध • ईशानु Fur लीला',
        'ta': 'ஒன்பதாம் ஸ்கந்தம் • ஈசானுகதா லீலை',
        'en': 'Canto 9 • Dynasties of the Sun & Moon • Sri Rama Leela',
      },
      leelaTheme: {
        'kn': 'ಸೂರ್ಯವಂಶ • ಅಂಬರೀಷ-ದೂರ್ವಾಸ • ಶ್ರೀರಾಮ ಚರಿತ್ರೆ • ಚಂದ್ರವಂಶ',
        'te': 'సూర్యవంశం • అంబరీష చరిత్ర • శ్రీరామ లీల • చంద్రవంశం',
        'hi': 'सूर्यवंश • अम्बरीष-दुर्वासा • श्रीराम चरित्र',
        'ta': 'சூரிய வம்சம் • அம்பரீஷன் • ஸ்ரீராமர் சரித்திரம்',
        'en': 'Surya Vamsha • King Ambarisha & Durvasa • Lord Sri Ramachandra • Chandra Vamsha',
      },
      summary: {
        'kn': 'ಏಕಾದಶಿ ವ್ರತನಿಷ್ಠ ಅಂಬರೀಷ ರಾಜನನ್ನು ಸುದರ್ಶನ ಚಕ್ರ ರಕ್ಷಿಸಿದ ಕಥೆ, ಮರ್ಯಾದಾ ಪುರುಷೋತ್ತಮ ಶ್ರೀರಾಮಚಂದ್ರನ ಪಾವನ ಚರಿತ್ರೆ, ಸೌದಾಸ, ಸಗರ, ಭಗೀರಥರ ಗಂಗಾವತರಣ, ಮತ್ತು ಚಂದ್ರವಂಶದ ಯಯಾತಿಯ ವೃತ್ತಾಂತ.',
        'en': 'The Sudarshana Chakra defending devotee King Ambarisha against Durvasa Muni, the sacred pastimes of Lord Sri Ramachandra, and the dynasties leading to Krishna.',
      },
    ),

    // 10. Skandha 10 - Nirodha Leela (The Heart of Bhagavatam)
    BhagavatamSkandha(
      number: 10,
      sanskritName: 'निरोध लीला (Nirodha Līlā) - श्रीकृष्ण चरित्र',
      totalAdhyayas: 90,
      totalVerses: 3946,
      name: {
        'kn': 'ದಶಮ ಸ್ಕಂಧ • ಶ್ರೀಕೃಷ್ಣ ಚರಿತ್ರೆ (ಭಾಗವತದ ಹೃದಯ)',
        'te': 'దశమ స్కంధం • శ్రీకృష్ణ లీల (భాగవత హృదయం)',
        'hi': 'दशम स्कन्ध • श्रीकृष्ण लीला (भागवत हृदय)',
        'ta': 'பத்தாம் ஸ்கந்தம் • ஸ்ரீகிருஷ்ண லீலை (பாகவத இதயம்)',
        'en': 'Canto 10 • The Summum Bonum • Complete Sri Krishna Leela',
      },
      leelaTheme: {
        'kn': 'ಶ್ರೀಕೃಷ್ಣ ಜನನ • ದಾಮೋದರ • ಗೋವರ್ಧನ • ವೇಣು ಗೀತೆ • ಗೋಪೀ ಗೀತೆ • ರುಕ್ಮಿಣೀ ಕಲ್ಯಾಣ • ಸುದಾಮ ಸಖ್ಯ',
        'te': 'కృష్ణ జననం • దామోదర • గోవర్ధన • గోపీ గీత • రుక్మిణీ కళ్యాణం • సుదామ',
        'hi': 'श्रीकृष्ण जन्म • दामोदर • गोवर्धन • वेणु गीत • गोपी गीत • रुक्मिणी कल्याण • सुदामा',
        'ta': 'கிருஷ்ண ஜனனம் • தாமோதர • கோவர்த்தன • கோபி கீதை • ருக்மிணி கல்யாணம் • சுதாமா',
        'en': 'Lord Krishna Birth • Damodara • Govardhana • Venu Gita • Gopi Gita • Rukmini Kalyana • Sudama Vipra',
      },
      summary: {
        'kn': 'ಭಾಗವತದ ಮುಕುಟಮಣಿ! ಮಥುರೆಯಲ್ಲಿ ಕಾರಾಗೃಹ ಜನನ, ಗೋಕುಲದಲ್ಲಿ ಯಶೋದೆ-ನಂದರ ವಾತ್ಸಲ್ಯ, ಪೂತನಾ ವಧೆ, ದಾಮೋದರ ಲೀಲೆ, ಗೋವರ್ಧನೋದ್ಧಾರ, ಶರತ್ಕಾಲದ ರಾಸಲೀಲೆ ಮತ್ತು ಗೋಪೀ ಗೀತೆ, ಕಂಸವಧೆ, ದ್ವಾರಕಾ ನಗರ ನಿರ್ಮಾಣ, ರುಕ್ಮಿಣೀ ವಿವಾಹ, ಹಾಗೂ ಬಡ ಬ್ರಾಹ್ಮಣ ಸುದಾಮನಿಗೆ ಕುಬೇರ ಸಂಪತ್ತು ಕರುಣಿಸಿದ ಪರಮ ಸಖ್ಯ.',
        'en': 'The crowned jewel of the entire Bhagavata! The birth in Mathura prison, childhood pastimes in Gokula, lifting Govardhana Hill, Gopi Gita in Vrindavan, slaying Kamsa, establishing Dwarka, and embracing the humble Brahmin Sudama.',
      },
    ),

    // 11. Skandha 11 - Mukti Leela (Uddhava Gita)
    BhagavatamSkandha(
      number: 11,
      sanskritName: 'मुक्ति लीला (Mukti Līlā) - उद्धव गीता',
      totalAdhyayas: 31,
      totalVerses: 1367,
      name: {
        'kn': 'ಏಕಾದಶ ಸ್ಕಂಧ • ಮುಕ್ತಿ ಲೀಲೆ (ಉದ್ಧವ ಗೀತೆ)',
        'te': 'ఏకాదశ స్కంధం • ముక్తి లీల (ఉద్ధవ గీత)',
        'hi': 'एकादश स्कन्ध • मुक्ति लीला (उद्धव गीता)',
        'ta': 'பதினொன்றாம் ஸ்கந்தம் • முக்தி லீலை (உத்தவ கீதை)',
        'en': 'Canto 11 • Liberation & The Sublime Uddhava Gita',
      },
      leelaTheme: {
        'kn': 'ಅವಧೂತರ ೨೪ ಗುರುಗಳು • ಉದ್ಧವ ಗೀತೆ • ಭಕ್ತಿ-ಜ್ಞಾನ ತತ್ತ್ವ • ವೈಕುಂಠ ಪ್ರಸ್ಥಾನ',
        'te': 'అవధూత 24 గురువులు • ఉద్ధవ గీత • వైకుంఠ ప్రస్థానం',
        'hi': 'अवधूत के २४ गुरु • उद्धव गीता • वैकुण्ठ प्रस्थान',
        'ta': 'அவதூதரின் 24 குருக்கள் • உத்தவ கீதை • வைகுண்ட பிரஸ்தானம்',
        'en': '24 Gurus of Avadhuta • Uddhava Gita • Ultimate Bhakti & Jnana Wisdom',
      },
      summary: {
        'kn': 'ಯದುಕುಲದ ಶಾಪ, ಅವಧೂತ ದತ್ತಾತ್ರೇಯರ ೨೪ ಪ್ರಕೃತಿ ಗುರುಗಳ ನಿರೂಪಣೆ, ಕೃಷ್ಣನು ತನ್ನ ಪ್ರಿಯ ಭಕ್ತ ಉದ್ಧವನಿಗೆ ನೀಡಿದ ಪರಮ ರಹಸ್ಯ ಜ್ಞಾನ "ಉದ್ಧವ ಗೀತೆ", ಮತ್ತು ಶ್ರೀಕೃಷ್ಣನ ಸ್ವಧಾಮ ವೈಕುಂಠ ಗಮನ.',
        'en': 'The lessons of the 24 Gurus of nature, and Lord Krishna last sublime discourse to his dear companion Uddhava (Uddhava Gita) before departing to Vaikuntha.',
      },
    ),

    // 12. Skandha 12 - Ashraya Leela (Kali Yuga Predictions & Mahatmya)
    BhagavatamSkandha(
      number: 12,
      sanskritName: 'आश्रय लीला (Āśraya Līlā) - महात्म्य',
      totalAdhyayas: 13,
      totalVerses: 565,
      name: {
        'kn': 'ದ್ವಾದಶ ಸ್ಕಂಧ • ಆಶ್ರಯ ಲೀಲೆ (ಭಾಗವತ ಮಹಾತ್ಮ್ಯ)',
        'te': 'ద్వాదశ స్కంధం • ఆశ్రయ లీల (భాగవత మహాత్యం)',
        'hi': 'द्वादश स्कन्ध • आश्रय लीला (भागवत माहात्म्य)',
        'ta': 'பன்னிரண்டாம் ஸ்கந்தம் • ஆஸ்ரய லீலை (மகாத்மியம்)',
        'en': 'Canto 12 • The Age of Kali & Supreme Glory of Bhagavatam',
      },
      leelaTheme: {
        'kn': 'ಕಲಿಯುಗ ಲಕ್ಷಣ • ಹರಿನಾಮ ಸಂಕೀರ್ತನ ಮಹಿಮೆ • ಪರೀಕ್ಷಿತ ಮೋಕ್ಷ • ಭಾಗವತ ಫಲಶ್ರುತಿ',
        'te': 'కలియుగ లక్షణాలు • హరినామ సంకీర్తన • భాగవత ఫలశ్రుతి',
        'hi': 'कलियुग लक्षण • हरिनामा संकीर्तन • परीक्षित मोक्ष • फलश्रुति',
        'ta': 'கலியுக அறிகுறிகள் • ஹரிநாம சங்கீர்த்தனம் • பலஸ்ருதி',
        'en': 'Kali Yuga Prophecies • Holy Name as Sole Remedy • Parikshit Moksha • Phala Shruti',
      },
      summary: {
        'kn': 'ಕಲಿಯುಗದ ದೋಷಗಳ ಭವಿಷ್ಯವಾಣಿ ಮತ್ತು ಏಕೈಕ ತಾರಕ ಮಂತ್ರವಾದ "ಕೃಷ್ಣ ನಾಮ ಸಂಕೀರ್ತನೆ", ತಕ್ಷಕನಿಂದ ಪರೀಕ್ಷಿತನ ದೇಹತ್ಯಾಗ ಹಾಗೂ ಪರಮ ಮುಕ್ತಿ, ಮಾರ್ಕಂಡೇಯ ಮುನಿಗಳ ಮಾಯಾ ದರ್ಶನ, ಮತ್ತು ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾಪುರಾಣದ ದಿವ್ಯ ಫಲಶ್ರುತಿ.',
        'en': 'Predictions of the current Iron Age of Kali, the supreme power of congregational chanting of Krishna holy name as the only medicine, and the final benediction (Phala Shruti).',
      },
    ),
  ];

  /// Sacred Parayana Shlokas with full multi-language verses and meanings
  static const List<BhagavatamShloka> curatedShlokas = [
    // 1. Mangalacharana - Janmadyasya (SB 1.1.1)
    BhagavatamShloka(
      id: 'sb_1_1_1',
      skandha: 1,
      adhyaya: 1,
      verse: 1,
      significance: 'ಶ್ರೀಮದ್ಭಾಗವತ ಮಂಗಳಾಚರಣ ಶ್ಲೋಕ • Mangalacharana',
      sanskrit: 'जन्माद्यस्य यतोऽन्वयादितरतः चार्थेष्वभिज्ञः स्वराट्\nतेने ब्रह्म हृदा य आदिकवये मुह्यन्ति यत्सूरयः।\nतेजोवारिमृदां यथा विनिमयो यत्र त्रिसर्गोऽमृषा\nधाम्ना स्वेन सदा निरस्तकुहकं सत्यं परं धीमहि॥',
      verseByLang: {
        'sa': 'जन्माद्यस्य यतोऽन्वयादितरतः चार्थेष्वभिज्ञः स्वराट्\nतेने ब्रह्म हृदा य आदिकवये मुह्यन्ति यत्सूरयः।\nतेजोवारिमृदां यथा विनिमयो यत्र त्रिसर्गोऽमृषा\nधाम्ना स्वेन सदा निरस्तकुहकं सत्यं परं धीमहि॥',
        'kn': 'ಜನ್ಮಾದ್ಯಸ್ಯ ಯತೋಽನ್ವಯಾದಿತರತಃ ಚಾರ್ಥೇಷ್ವಭಿಜ್ಞಃ ಸ್ವರಾಟ್\nತೇನೇ ಬ್ರಹ್ಮ ಹೃದಾ ಯ ಆದಿಕವಯೇ ಮುಹ್ಯನ್ತಿ ಯತ್ಸೂರಯಃ ।\nತೇಜೋವಾರಿಮೃದಾಂ ಯಥಾ ವಿನಿಮಯೋ ಯತ್ರ ತ್ರಿಸರ್ಗೋಽಮೃಷಾ\nಧಾಮ್ನಾ ಸ್ವೇನ ಸದಾ ನಿರಸ್ತಕುಹಕಂ ಸತ್ಯಂ ಪರಂ ಧೀಮಹಿ ॥',
        'te': 'జన్మాద్యస్య యతోన్వయాదితరతః చార్థేష్వభిజ్ఞః స్వరాట్\nతేనే బ్రహ్మ హృదా య ఆదికవయే ముహ్యంతి యత్సూరయః ।\nతేజోవారిమృదాం యథా వినిమయో యత్ర త్రిసర్గోమృషా\nధామ్నా స్వేన సదా నిరస్తకుహకం సత్యం పరం ధీమహి ॥',
        'en': 'Janmādy asya yato ’nvayād itarataś cārtheṣv abhijñaḥ svarāṭ\nTene brahma hṛdā ya ādi-kavaye muhyanti yat sūrayaḥ ।\nTejo-vāri-mṛdāṁ yathā vinimayo yatra tri-sargo ’mṛṣā\nDhāmnā svena sadā nirasta-kuhakaṁ satyaṁ paraṁ dhīmahi ॥',
      },
      meaningByLang: {
        'kn': 'ಈ ಸಮಸ್ತ ವಿಶ್ವದ ಸೃಷ್ಟಿ, ಸ್ಥಿತಿ ಮತ್ತು ಲಯಗಳಿಗೆ ಕಾರಣನಾದ, ಸಮಸ್ತ ಚರಾಚರಗಳಲ್ಲಿ ಅನ್ವಯ-ವ್ಯತಿರೇಕಗಳಿಂದ ವ್ಯಾಪಿಸಿರುವ, ಸ್ವತಂತ್ರನೂ ಸ್ವಯಂಪ್ರಕಾಶನೂ ಆದ, ಆದಿಕವಿ ಬ್ರಹ್ಮನ ಹೃದಯಕ್ಕೆ ವೇದಜ್ಞಾನವನ್ನು ಕರುಣಿಸಿದ, ಮಹಾನ್ ವಿದ್ವಾಂಸರೂ ಮೋಹಗೊಳ್ಳುವ, ಮಾಯೆಯನ್ನು ಸದಾ ನಿವಾರಿಸುವ ಪರಮ ಸತ್ಯಸ್ವರೂಪ ಶ್ರೀಹರಿಯನ್ನು ನಾವು ಧ್ಯಾನಿಸುತ್ತೇವೆ.',
        'te': 'ఈ విశ్వ సృష్టి, స్థితి, లయములకు మూల కారణమైనవాడు, సర్వజ్ఞుడు, స్వయంప్రకాశకుడు, బ్రహ్మదేవుని హృదయములో వేదజ్ఞానాన్ని ప్రసాదించినవాడు, పరమ సత్యస్వరూపుడైన శ్రీమన్నారాయణుని మేము ధ్యానించుచున్నాము.',
        'hi': 'जिससे इस जगत् की सृष्टि, स्थिति और प्रलय होते हैं, जो सर्वज्ञ और स्वराट् है, जिसने आदि-कवि ब्रह्मा के हृदय में वेद का प्रकाश किया, उस परम सत्य परमात्मा का हम ध्यान करते हैं।',
        'en': 'O my Lord, Sri Krishna, son of Vasudeva, O all-pervading Personality of Godhead, I offer my respectful obeisances unto You. I meditate upon Lord Sri Krishna because He is the Absolute Truth and the primeval cause of all causes of the creation, sustenance and destruction of the manifested universes.',
      },
    ),

    // 2. Nigama Kalpataru - Nectar of the Vedas (SB 1.1.3)
    BhagavatamShloka(
      id: 'sb_1_1_3',
      skandha: 1,
      adhyaya: 1,
      verse: 3,
      significance: 'ಭಾಗವತ ಅಮೃತ ರಸ ಶ್ಲೋಕ • Nectar of Vedic Tree',
      sanskrit: 'निगमकल्पतरोर्गलितं फलं शुकमुखादमृतद्रवसंयुतम्।\nपिबत भागवतं रसमालयं मुहुरहो रसिका भुवि भावुकाः॥',
      verseByLang: {
        'sa': 'निगमकल्पतरोर्गलितं फलं शुकमुखादमृतद्रवसंयुतम्।\nपिबत भागवतं रसमालयं मुहुरहो रसिका भुवि भावुकाः॥',
        'kn': 'ನಿಗಮಕಲ್ಪತರೋರ್ಗಲಿತಂ ಫಲಂ ಶುಕಮುಖಾದಮೃತದ್ರವಸಂಯುತಮ್ ।\nಪಿಬತ ಭಾಗವತಂ ರಸಮಾಲಯಂ ಮುಹುರಹೋ ರಸಿಕಾ ಭುವಿ ಭಾವುಕಾಃ ॥',
        'te': 'నిగమకల్పతరోర్గలితం ఫలం శుకముఖాదమృతద్రవసంయుతమ్ ।\nపిబత భాగవతం రసమాలయం ముహురహో రసికా భువి భావుకాః ॥',
        'en': 'Nigama-kalpa-taror galitaṁ phalaṁ śuka-mukhād amṛta-drava-saṁyutam ।\nPibata bhāgavataṁ rasam ālayam muhur aho rasikā bhuvi bhāvukāḥ ॥',
      },
      meaningByLang: {
        'kn': 'ವೇದಗಳೆಂಬ ಕಲ್ಪವೃಕ್ಷದಿಂದ ಉದುರಿದ ಮಾಗಿದ ಮಧುರ ಫಲವೇ ಈ ಶ್ರೀಮದ್ಭಾಗವತ. ಶುಕಮುನಿಗಳೆಂಬ ಗಿಳಿಯ ಅಮೃತ ಸ್ಪರ್ಶದಿಂದ ಇದು ಮತ್ತಷ್ಟು ರಸಭರಿತವಾಗಿದೆ. ಹೇ ರಸಿಕರೇ, ಭಕ್ತರೇ! ಮುಕ್ತಿಯವರೆಗೂ ಈ ಪರಮಾನಂದ ರಸವನ್ನು ಸವಿಯಿರಿ!',
        'te': 'వేదములనే కల్పవృక్షం నుండి రాలిన పక్వ ఫలమే ఈ శ్రీమద్భాగవతం. శుకమహర్షి అమృత వాక్కులతో నిండిన ఈ రసామృతాన్ని భక్తులారా, నిరంతరం పానం చేయండి!',
        'hi': 'वेदरूपी कल्पवृक्ष का यह पका हुआ अमृत फल है, जो श्रीशुकदेवजी के मुख से और भी मधुर हो गया है। हे रसज्ञ एवं भावुक भक्तजनों! इस भगवद्रस का बार-बार आस्वादन करो।',
        'en': 'O expert and thoughtful men, relish Srimad-Bhagavatam, the mature fruit of the desire tree of Vedic literatures. It emanated from the lips of Sri Sukadeva Gosvami. Therefore this fruit has become even more tasteful, although its nectarean juice was already relishable for all, including liberated souls.',
      },
    ),

    // 3. Kunti Devi Stuti - Vipadah Santu Nah (SB 1.8.25)
    BhagavatamShloka(
      id: 'sb_1_8_25',
      skandha: 1,
      adhyaya: 8,
      verse: 25,
      significance: 'ಕುಂತೀದೇವಿ ಸ್ತುತಿ • Queen Kunti Prayers',
      sanskrit: 'विपदः सन्तु नः शश्वत्तत्र तत्र जगद्गुरो।\nभवतो दर्शनं यत्स्यादपुनर्भवदर्शनम्॥',
      verseByLang: {
        'sa': 'विपदः सन्तु नः शश्वत्तत्र तत्र जगद्गुरो।\nभवतो दर्शनं यत्स्यादपुनर्भवदर्शनम्॥',
        'kn': 'ವಿಪದಃ ಸನ್ತು ನಃ ಶಶ್ವತ್ತತ್ರ ತತ್ರ ಜಗದ್ಗುರೋ ।\nಭವತೋ ದರ್ಶನಂ ಯತ್ಸ್ಯಾದಪುನರ್ಭವದರ್ಶನಮ್ ॥',
        'te': 'విపదః సంతు నః శశ్వత్తత్ర తత్ర జగద్గురో ।\nభవతో దర్శనం యత్స్యాదపునర్భవదర్శనమ్ ॥',
        'en': 'Vipadaḥ santu naḥ śaśvat tatra tatra jagad-guro ।\nBhavato darśanaṁ yat syād apunar bhava-darśanam ॥',
      },
      meaningByLang: {
        'kn': 'ಹೇ ಜಗದ್ಗುರು ಶ್ರೀಕೃಷ್ಣಾ! ನಮಗೆ ಸದಾ ಕಾಲವೂ ಕಷ್ಟಗಳೇ ಬರಲಿ; ಏಕೆಂದರೆ ಸಂಕಷ್ಟದ ವೇಳೆಯಲ್ಲಿ ನಿನ್ನ ದಿವ್ಯ ದರ್ಶನವಾಗುತ್ತದೆ. ನಿನ್ನ ದರ್ಶನವು ನಮಗೆ ಮರುಜನ್ಮದ ಸಂಸಾರ ಚಕ್ರದಿಂದ ಶಾಶ್ವತ ಮುಕ್ತಿಯನ್ನು ಕರುಣಿಸುತ್ತದೆ.',
        'te': 'ఓ జగద్గురువా కృష్ణా! మాకు జీవితాంతం ఆపదలే కలుగుగాక! ఎందుకనగా ఆపదలలోనే నీ దర్శనం లభిస్తుంది. నీ దర్శనం పునర్జన్మ రాహిత్యాన్ని ప్రసాదిస్తుంది.',
        'hi': 'हे जगद्गुरु! हमारे जीवन में पग-पग पर विपत्तियाँ आती रहें, क्योंकि विपत्तियों में ही आपके दर्शन होते हैं, और आपके दर्शन होने पर फिर संसार का दर्शन (पुनर्जन्म) नहीं होता।',
        'en': 'I wish that all those calamities would happen again and again, so that we could see You again and again, for seeing You means that we will no longer see repeated births and deaths.',
      },
    ),

    // 4. Bhishma Stuti - Iti Matir Upakalpita (SB 1.9.32)
    BhagavatamShloka(
      id: 'sb_1_9_32',
      skandha: 1,
      adhyaya: 9,
      verse: 32,
      significance: 'ಭೀಷ್ಮ ಪಿತಾಮಹ ನಿರ್ಯಾಣ ಸ್ತುತಿ • Bhishma Stuti',
      sanskrit: 'इति मतिरुपकल्पिता वितृष्णा भगवति सात्वतपुङ्गवे विभूम्नि।\nस्वसुखमुपगते क्वचिद्विहर्तुं प्रकृतिमियुषि यद्भवप्रवाहः॥',
      verseByLang: {
        'sa': 'इति मतिरुपकल्पिता वितृष्णा भगवति सात्वतपुङ्गवे विभूम्नि।\nस्वसुखमुपगते क्वचिद्विहर्तुं प्रकृतिमियुषि यद्भवप्रवाहः॥',
        'kn': 'ಇತಿ ಮತಿರುಪಕಲ್ಪಿತಾ ವಿತೃಷ್ಣಾ ಭಗವತಿ ಸಾತ್ವತಪುಙ್ಗವೇ ವಿಭೂಮ್ನಿ ।\nಸ್ವಸುಖಮುಪಗತೇ ಕ್ವಚಿದ್ವಿಹರ್ತುಂ ಪ್ರಕೃತಿಮಿಯುಷಿ ಯದ್ಭವಪ್ರವಾಹಃ ॥',
        'te': 'ఇతి మతిరుపకల్పితా వితృష్ణా భగవతి సాత్వతపుంగవే విభూమ్ని ।\nస్వసుఖముపగతే క్వచిద్విహర్తుం ప్రకృతిమియుషి యద్భవప్రవాహః ॥',
        'en': 'Iti matir upakalpitā vitṛṣṇā bhagavati sātvata-puṅgave vibhūmni ।\nSva-sukham upagate kvacid vihartuṁ prakṛtim iyuṣi yad-bhava-pravāhaḥ ॥',
      },
      meaningByLang: {
        'kn': 'ಸಮಸ್ತ ಲೌಕಿಕ ಆಸೆಗಳಿಂದ ಮುಕ್ತವಾದ ನನ್ನ ಈ ಶುದ್ಧ ಮನಸ್ಸನ್ನು, ಭಕ್ತರ ರಕ್ಷಕನೂ, ಅನಂತ ಮಹಿಮನೂ ಆದ ಪರಮಾತ್ಮ ಶ್ರೀಕೃಷ್ಣನ ಪಾದಪದ್ಮಗಳಲ್ಲಿ ಸಂಪೂರ್ಣವಾಗಿ ಸಮರ್ಪಿಸುತ್ತಿದ್ದೇನೆ.',
        'te': 'సకల వాంఛలు విడిచిన నా బుద్ధిని, భక్తవత్సలుడు, పరమపురుషుడైన శ్రీకృష్ణుని దివ్య పాదపద్మములకు సంపూర్ణంగా సమర్పించుచున్నాను.',
        'hi': 'मेरी समस्त वासनाओं से रहित यह बुद्धि भगवान् श्रीकृष्ण के परम पावन चरणों में समर्पित हो, जो अपने स्वरूपानंद में लीन रहकर भी लीला करते हैं।',
        'en': 'Let me now invest my thinking, feeling and willing, which were so long engaged in different subjects and fruitive activities, into the all-powerful Lord Sri Krishna, free from all desires.',
      },
    ),

    // 5. Chatushloki Bhagavata 1 - Aham Evāsam Evāgre (SB 2.9.33)
    BhagavatamShloka(
      id: 'sb_2_9_33',
      skandha: 2,
      adhyaya: 9,
      verse: 33,
      significance: 'ಚತುಶ್ಶ್ಲೋಕೀ ಭಾಗವತ (೧) • Chatushloki Seed Shloka 1',
      sanskrit: 'अहमेवासमेवाग्रे नान्यद्यत्सदसत्परम्।\nपश्चादहं यदेतच्च योऽवशिष्येत सोऽस्म्यहम्॥',
      verseByLang: {
        'sa': 'अहमेवासमेवाग्रे नान्यद्यत्सदसत्परम्।\nपश्चादहं यदेतच्च योऽवशिष्येत सोऽस्म्यहम्॥',
        'kn': 'ಅಹಮೇವಾಸಮೇವಾಗ್ರೇ ನಾನ್ಯದ್ಯತ್ಸದಸತ್ಪರಮ್ ।\nಪಶ್ಚಾದಹಂ ಯದೇತಚ್ಚ ಯೋಽವಶಿಷ್ಯೇತ ಸೋಽಸ್ಮ್ಯಹಮ್ ॥',
        'te': 'అహమేవాసమేవాగ్రే నాన్యద్యత్సదసత్పరమ్ ।\nపశ్చాదహం యదేతచ్చ యోవశిష్యేత సోస్మ్యహమ్ ॥',
        'en': 'Aham evāsam evāgre nānyad yat sad-asat-param ।\nPaścād ahaṁ yad etac ca yo ’vaśiṣyeta so ’smy aham ॥',
      },
      meaningByLang: {
        'kn': 'ಸೃಷ್ಟಿಗೆ ಮುಂಚೆ ಕೇವಲ ನಾನೊಬ್ಬನೇ ಇದ್ದೆನು; ಸ್ಥೂಲವಾಗಲಿ, ಸೂಕ್ಷ್ಮವಾಗಲಿ, ಎರಡಕ್ಕೂ ಮೀರಿದ ಮೂಲ ಪ್ರಕೃತಿಯಾಗಲಿ ಯಾವುದೂ ಇರಲಿಲ್ಲ. ಸೃಷ್ಟಿಯಾದ ನಂತರ ಇರುವುದೆಲ್ಲವೂ ನಾನೇ, ಪ್ರಳಯದ ನಂತರ ಉಳಿಯುವುದೂ ನಾನೇ.',
        'te': 'సృష్టికి పూర్వము నేనొక్కడినే ఉన్నాను. స్థూల, సూక్ష్మ ప్రకృతి గాని ఏదీ లేదు. సృష్టి అనంతరం ఉన్నదంతా నేనే, ప్రళయం తర్వాత మిగిలేది కూడా నేనే.',
        'hi': 'सृष्टि से पूर्व केवल मैं ही था, न सत् था न असत् और न दोनों से परे कुछ। इस सृष्टि के रूप में जो कुछ है, वह भी मैं ही हूँ और जो शेष रहेगा, वह भी मैं ही हूँ।',
        'en': 'Brahma, it is I, the Personality of Godhead, who was existing before the creation, when there was nothing but Myself. Nor was there the material nature. What you see now is also I, and after annihilation what remains will also be I.',
      },
    ),

    // 6. Chatushloki Bhagavata 2 - Rte 'rtham (SB 2.9.34)
    BhagavatamShloka(
      id: 'sb_2_9_34',
      skandha: 2,
      adhyaya: 9,
      verse: 34,
      significance: 'ಚತುಶ್ಶ್ಲೋಕೀ ಭಾಗವತ (೨) • Chatushloki Seed Shloka 2',
      sanskrit: 'ऋतेऽर्थं यत्प्रतीयेत न प्रतीयेत चात्मनि।\nतद्विद्यादात्मनो मायां यथाऽऽभासो यथा तमः॥',
      verseByLang: {
        'sa': 'ऋतेऽर्थं यत्प्रतीयेत न प्रतीयेत चात्मनि।\nतद्विद्यादात्मनो मायां यथाऽऽभासो यथा तमः॥',
        'kn': 'ಋತೇಽರ್ಥಂ ಯತ್ಪ್ರತೀಯೇತ ನ ಪ್ರತೀಯೇತ ಚಾತ್ಮನಿ ।\nತದ್ವಿದ್ಯಾದಾತ್ಮನೋ ಮಾಯಾಂ ಯಥಾಽಽಭಾಸೋ ಯಥಾ ತಮಃ ॥',
        'te': 'ఋతేర్థం యత్ప్రతీయేత న ప్రతీయేత చాత్మని ।\nతద్విద్యాదాత్మనో మాయాం యథాభాసో యథా తమః ॥',
        'en': 'Ṛte ’rthaṁ yat pratīyeta na pratīyeta cātmani ।\nTad vidyād ātmano māyāṁ yathābhāso yathā tamaḥ ॥',
      },
      meaningByLang: {
        'kn': 'ವಾಸ್ತವಿಕ ಸತ್ಯವಿಲ್ಲದಿದ್ದರೂ ಯಾವುದು ಸತ್ಯವೆಂಬಂತೆ ಗೋಚರಿಸುವುದೋ ಮತ್ತು ಆತ್ಮನಲ್ಲಿ ಯಾವುದು ಕಾಣಿಸುವುದಿಲ್ಲವೋ, ಅದನ್ನು ನನ್ನ ಮಾಯೆಯೆಂದು ತಿಳಿ. ಅದು ಕನ್ನಡಿಯ ನೆರಳು ಮತ್ತು ಕತ್ತಲೆಯಂತೆ ಭ್ರಾಂತಿಯುಂಟುಮಾಡುತ್ತದೆ.',
        'te': 'వాస్తవము కాకపోయినా సత్యముగా కనిపించేది, పరమాత్మయందు భాసించనిది ఏదో దానిని నా మాయ అని తెలుసుకొనుము. అది ప్రతిబింబము, చీకటి వంటిది.',
        'hi': 'जो मूल तत्त्व न होने पर भी प्रतीत होता है और आत्मा में प्रतीत नहीं होता, उसे मेरी माया जानो; जैसे प्रकाश का आभास और अंधकार।',
        'en': 'O Brahma, whatever appears to be of any value, if it is devoid of a relation to Me, has no reality. Know it as My illusory energy, that reflection which appears to be in the darkness.',
      },
    ),

    // 7. Chatushloki Bhagavata 3 - Yathā Mahānti Bhūtāni (SB 2.9.35)
    BhagavatamShloka(
      id: 'sb_2_9_35',
      skandha: 2,
      adhyaya: 9,
      verse: 35,
      significance: 'ಚತುಶ್ಶ್ಲೋಕೀ ಭಾಗವತ (೩) • Chatushloki Seed Shloka 3',
      sanskrit: 'यथा महान्ति भूतानि भूतेषूच्चावचेष्वनु।\nप्रविष्टान्यप्रविष्टानि तथा तेषु न तेष्वहम्॥',
      verseByLang: {
        'sa': 'यथा महान्ति भूतानि भूतेषूच्चावचेष्वनु।\nप्रविष्टान्यप्रविष्टानि तथा तेषु न तेष्वहम्॥',
        'kn': 'ಯಥಾ ಮಹಾನ್ತಿ ಭೂತಾನಿ ಭೂತೇಷೂಚ್ಚಾವಚೇಷ್ವನು ।\nಪ್ರವಿಷ್ಟಾನ್ಯಪ್ರವಿಷ್ಟಾನಿ ತಥಾ ತೇಷು ನ ತೇಷ್ವಹಮ್ ॥',
        'te': 'యథా మహాంతి భూతాని భూతేషూచ్చావచేష్వను ।\nప్రవిష్టాన్యప్రవిష్టాని తథా తేషు న తేష్వహమ్ ॥',
        'en': 'Yathā mahānti bhūtāni bhūteṣūccāvaceṣv anu ।\nPraviṣṭāny apraviṣṭāni tathā teṣu na teṣv aham ॥',
      },
      meaningByLang: {
        'kn': 'ಪಂಚಮಹಾಭೂತಗಳು ಸಮಸ್ತ ಚರಾಚರ ಪ್ರಾಣಿಗಳಲ್ಲಿ ಪ್ರವೇಶಿಸಿದ್ದರೂ ತಾವೇ ಪ್ರತ್ಯೇಕವಾಗಿ ಹೇಗೆ ಇರುತ್ತವೆಯೋ, ಹಾಗೆಯೇ ನಾನು ಎಲ್ಲದರಲ್ಲೂ ಅಂತರ್ಯಾಮಿಯಾಗಿ ನೆಲೆಸಿದ್ದರೂ ಯಾವುದಕ್ಕೂ ಅಂಟದೆ ಸದಾ ಮುಕ್ತನಾಗಿದ್ದೇನೆ.',
        'te': 'పంచభూతాలు సమస్త ప్రాణులలో ప్రవేశించినా వాటికి అంటకుండా స్వతంత్రంగా ఎలా ఉంటాయో, అలాగే నేను సర్వభూతములలో అంతర్యామిగా ఉంటూ కూడా వాటికి అతీతుడనై ఉన్నాను.',
        'hi': 'जैसे पंचमहाभूत समस्त छोटे-बड़े प्राणियों में प्रविष्ट होते हुए भी उनमें प्रविष्ट नहीं हैं (अलिप्त हैं), वैसे ही मैं सबमें रहता हुआ भी सबसे परे हूँ।',
        'en': 'O Brahma, please know that the universal elements enter into the cosmos and at the same time do not enter into the cosmos; similarly, I Myself also exist within everything created, and at the same time I am outside of everything.',
      },
    ),

    // 8. Chatushloki Bhagavata 4 - Etāvad Eva Jijñāsyaṁ (SB 2.9.36)
    BhagavatamShloka(
      id: 'sb_2_9_36',
      skandha: 2,
      adhyaya: 9,
      verse: 36,
      significance: 'ಚತುಶ್ಶ್ಲೋಕೀ ಭಾಗವತ (೪) • Chatushloki Seed Shloka 4',
      sanskrit: 'एतावदेव जिज्ञास्यं तत्त्वजिज्ञासुनाऽऽत्मनः।\nअन्वयव्यतिरेकाभ्यां यत्स्यात्सर्वत्र सर्वदा॥',
      verseByLang: {
        'sa': 'एतावदेव जिज्ञास्यं तत्त्वजिज्ञासुनाऽऽत्मनः।\nअन्वयव्यतिरेकाभ्यां यत्स्यात्सर्वत्र सर्वदा॥',
        'kn': 'ಏತಾವದೇವ ಜಿಜ್ಞಾಸ್ಯಂ ತತ್ತ್ವಜಿಜ್ಞಾಸುನಾಽಽತ್ಮನಃ ।\nಅನ್ವಯವ್ಯತಿರೇಕಾಭ್ಯಾಂ ಯತ್ಸ್ಯಾತ್ಸರ್ವತ್ರ ಸರ್ವದಾ ॥',
        'te': 'ఏతావదేవ జిజ్ఞాస్యం తత్త్వజిజ్ఞాసునాత్మనః ।\nఅన్వయవ్యతిరేకాభ్యాం యత్స్యాత్సర్వత్ర సర్వదా ॥',
        'en': 'Etāvad eva jijñāsyaṁ tattva-jijñāsunātmanaḥ ।\nAnvaya-vyatirekābhyāṁ yat syāt sarvatra sarvadā ॥',
      },
      meaningByLang: {
        'kn': 'ಆತ್ಮತತ್ತ್ವವನ್ನು ಅರಿಯಬಯಸುವ ಜಿಜ್ಞಾಸುವು ತಿಳಿಯಬೇಕಾದ ಪರಮ ಸತ್ಯ ಇಷ್ಟೇ: ಸೃಷ್ಟಿಯ ಅನ್ವಯ-ವ್ಯತಿರೇಕಗಳಿಂದ ವಿವೇಚಿಸಿದಾಗ, ಯಾವುದು ಎಲ್ಲೆಡೆಯಲ್ಲೂ ಮತ್ತು ಸದಾಕಾಲವೂ ಸತ್ಯವಾಗಿ ಉಳಿದಿರುತ್ತದೆಯೋ, ಅದೇ ಪರಬ್ರಹ್ಮ ತತ್ತ್ವ.',
        'te': 'ఆత్మతత్త్వాన్ని తెలుసుకోగోరు సాధకుడు తెలుసుకోవలసిన పరమ సత్యం ఇదే: అన్వయ-వ్యతిరేక విచారణ ద్వారా ఏది సర్వత్ర, సర్వదా ఉంటుందో అదే పరబ్రహ్మము.',
        'hi': 'आत्मतत्त्व को जानने की इच्छा रखने वाले के लिए केवल इतना ही जानने योग्य है कि अन्वय और व्यतिरेक रीति से जो तत्त्व सर्वत्र और सर्वदा विद्यमान रहता है, वही सत्य है।',
        'en': 'A person who is searching after the Supreme Absolute Truth, the Personality of Godhead, must certainly search for this only, in all circumstances, in all space and time, and both directly and indirectly.',
      },
    ),

    // 9. Dhruva Stuti - Yo 'ntah Pravishya (SB 4.9.6)
    BhagavatamShloka(
      id: 'sb_4_9_6',
      skandha: 4,
      adhyaya: 9,
      verse: 6,
      significance: 'ಧ್ರುವ ಮಹಾರಾಜ ಸ್ತುತಿ • Dhruva Stuti',
      sanskrit: 'योऽन्तः प्रविश्य मम वाचमिमां प्रसुप्तां\nसञ्जीवयत्यखिलशक्तिधरः स्वधाम्ना।\nअन्यांश्च हस्तचरणश्रवणत्वगादीन्\nप्राणान्नमो भगवते पुरुषाय तुभ್ಯಮ್॥',
      verseByLang: {
        'sa': 'योऽन्तः प्रविश्य मम वाचमिमां प्रसुप्तां\nसञ्जीवयत्यखिलशक्तिधरः स्वधाम्ना।\nअन्यांश्च हस्तचरणश्रवणत्वगादीन्\nप्राणान्नमो भगवते पुरुषाय तुभ्यम्॥',
        'kn': 'ಯೋಽನ್ತಃ ಪ್ರವಿಶ್ಯ ಮಮ ವಾಚಮಿಮಾಂ ಪ್ರಸುಪ್ತಾಂ\nಸಞ್ಜೀವಯತ್ಯಖಿಲಶಕ್ತಿಧರಃ ಸ್ವಧಾಮ್ನಾ ।\nಅನ್ಯಾಂಶ್ಚ ಹಸ್ತಚರಣಶ್ರವಣತ್ವಗಾದೀನ್\nಪ್ರಾಣಾನ್ನಮೋ ಭಗವತೇ ಪುರುಷಾಯ ತುಭ್ಯಮ್ ॥',
        'te': 'యోంతః ప్రవిశ్య మమ వాచమిమాం ప్రసుప్తాం\nసంజీవయత్యఖిలశక్తిధరః స్వధామ్నా ।\nఅన్యాంశ్చ హస్తచరణశ్రవణత్వగాదీన్\nప్రాణాన్నమో భగవతే పురుషాయ తుభ్యమ్ ॥',
        'en': 'Yo ’ntaḥ praviśya mama vācam imāṁ prasuptāṁ\nSañjīvayaty akhila-śakti-dharaḥ sva-dhāmnā ।\nAnyāṁś ca hasta-caraṇa-śravaṇa-tvag-ādīn\nPrāṇān namo bhagavate puruṣāya tubhyam ॥',
      },
      meaningByLang: {
        'kn': 'ಯಾರು ನನ್ನ ಅಂತರ್ಯಾಮಿಯಾಗಿ ಪ್ರವೇಶಿಸಿ, ನಿದ್ರಾವಸ್ಥೆಯಲ್ಲಿದ್ದ ನನ್ನ ಈ ವಾಕ್ಕನ್ನು ತನ್ನ ದಿವ್ಯ ಶಕ್ತಿಯಿಂದ ಚೈತನ್ಯಗೊಳಿಸಿದನೋ, ನನ್ನ ಕೈ, ಕಾಲು, ಕಿವಿ, ತ್ವಚೆ ಮೊದಲಾದ ಸಮಸ್ತ ಇಂದ್ರಿಯಗಳಿಗೂ ಪ್ರಾಣಶಕ್ತಿಯನ್ನು ನೀಡಿದನೋ, ಅಂತಹ ಸರ್ವಶಕ್ತ ಪರಮಪುರುಷ ಭಗವಂತನಿಗೆ ನನ್ನ ಕೋಟಿ ನಮನಗಳು.',
        'te': 'నా అంతరంగమున ప్రవేశించి, నిద్రించియున్న నా వాక్కును తన దివ్య శక్తితో సంజీవింపజేసిన, నా హస్తాలు, పాదాలు, కర్ణాలు సమస్త ఇంద్రియములకు ప్రాణమునిచ్చిన సర్వేశ్వరునకు నా ప్రణామాలు.',
        'hi': 'जो मेरे अंतःकरण में प्रवेश करके मेरी सोई हुई वाणी को अपनी शक्ति से सचेत करते हैं, तथा हाथ, पैर, कान, त्वचा आदि अन्य इंद्रियों को भी चेतना देते हैं, उन सर्वशक्तिमान् परमपुरुष भगवान् को मेरा नमस्कार है।',
        'en': 'Dhruva Maharaja said: My dear Lord, You are all-powerful. After entering within me, You have enlivened all my sleeping senses — my hands, legs, ears, touch sensation, life force and especially my power of speech. I offer my respectful obeisances unto You.',
      },
    ),

    // 10. Gajendra Moksha Stuti (SB 8.3.2)
    BhagavatamShloka(
      id: 'sb_8_3_2',
      skandha: 8,
      adhyaya: 3,
      verse: 2,
      significance: 'ಗಜೇಂದ್ರ ಮೋಕ್ಷ ಸ್ತೋತ್ರ • Gajendra Moksha Stuti',
      sanskrit: 'ॐ नमो भगवते तस्मै यत एतच्चिदात्मकम्।\nपुरुषायादिबीजाय परेशायाभिधीमहि॥',
      verseByLang: {
        'sa': 'ॐ नमो भगवते तस्मै यत एतच्चिदात्मकम्।\nपुरुषायादिबीजाय परेशायाभिधीमहि॥',
        'kn': 'ಓಂ ನಮೋ ಭಗವತೇ ತಸ್ಮೈ ಯತ ಏತಚ್ಚಿದಾತ್ಮಕಮ್ ।\nಪುರುಷಾಯಾದಿಬೀಜಾಯ ಪರೇಶಾಯಾಭಿಧೀಮಹಿ ॥',
        'te': 'ఓం నమో భగవతే తస్మై యత ఏతచ్చిదాత్మకమ్ ।\nపురుషాయాదిబీజాయ పరేశాయాభిధీమహి ॥',
        'en': 'Om namo bhagavate tasmai yata etac cid-ātmakam ।\nPuruṣāyādi-bījāya pareśāyābhidhīmahi ॥',
      },
      meaningByLang: {
        'kn': 'ಯಾರ ಚೈತನ್ಯದಿಂದ ಈ ಸಮಸ್ತ ಜಗತ್ತು ಪ್ರಾಣಪಡೆದಿದೆಯೋ, ಸಕಲ ಸೃಷ್ಟಿಗೆ ಮೂಲ ಆದಿಕಾರಣನೂ, ಪ್ರಕೃತಿಯನ್ನು ಮೀರಿದ ಪರಮೇಶ್ವರನೂ ಆದ ಆ ಆದಿಪುರುಷ ಭಗವಂತನಿಗೆ ನನ್ನ ಭಕ್ತಿಪೂರ್ವಕ ಪ್ರಣಾಮಗಳು.',
        'te': 'ఈ సమస్త జగత్తు ఎవరి చైతన్యముతో ప్రకాశించుచున్నదో, సృష్టికి ఆదిబీజము, పరమపురుషుడైన ఆ పరమేశ్వరునికి నా ప్రణామాలు.',
        'hi': 'उन परमपिता परमात्मा को नमस्कार है, जिनसे यह सारा जगत् चेतन होता है, जो प्रकृति के आदि-कारण परमपुरुष हैं, हम उनका ध्यान करते हैं।',
        'en': 'Gajendra said: I offer my respectful obeisances unto the Supreme Being, by whose consciousness this cosmic manifestation is animated, and who is the primeval root cause of all existence.',
      },
    ),

    // 11. Gopi Gita - Tava Kathamrtam (SB 10.31.9)
    BhagavatamShloka(
      id: 'sb_10_31_9',
      skandha: 10,
      adhyaya: 31,
      verse: 9,
      significance: 'ಗೋಪೀ ಗೀತೆ • Gopi Gita (Tava Kathāmṛtam)',
      sanskrit: 'तव कथामृतं तप्तजीवनं कविभिरीडितं कल्मषापहम्।\nश्रवणमङ्गलं श्रीमदाततं भुवि गृणन्ति ते भूरिदा जनाः॥',
      verseByLang: {
        'sa': 'तव कथामृतं तप्तजीवनं कविभिरीडितं कल्मषापहम्।\nश्रवणमङ्गलं श्रीमदाततं भुवि गृणन्ति ते भूरिदा जनाः॥',
        'kn': 'ತವ ಕಥಾಮೃತಂ ತಪ್ತಜೀವನಂ ಕವಿಭಿರೀಡಿತಂ ಕಲ್ಮಷಾಪಹಮ್ ।\nಶ್ರವಣಮಂಗಲಂ ಶ್ರೀಮದಾತತಂ ಭುವಿ ಗೃಣನ್ತಿ ತೇ ಭೂರಿದಾ ಜನಾಃ ॥',
        'te': 'తవ కథామృతం తప్తజీవనం కవిభిరీడితం కల్మషాపహమ్ ।\nశ్రవణమంగళం శ్రీమదాతతం భువి గృణంతి తే భూరిదా జనాః ॥',
        'en': 'Tava kathāmṛtaṁ tapta-jīvanaṁ kavibhir īḍitaṁ kalmaṣāpaham ।\nŚravaṇa-maṅgalaṁ śrīmad ātataṁ bhuvi gṛṇanti te bhūri-dā janāḥ ॥',
      },
      meaningByLang: {
        'kn': 'ಹೇ ಶ್ರೀಕೃಷ್ಣಾ! ನಿನ್ನ ದಿವ್ಯ ಲೀಲಾ ಕಥಾಮೃತವು ಸಂಸಾರ ತಾಪದಲ್ಲಿ ಬೆಂದ ಜೀವಿಗಳಿಗೆ ಅಮೃತ ಸಂಜೀವಿನಿಯಾಗಿದೆ. ಮಹರ್ಷಿಗಳಿಂದ ಸ್ತುತಿಸಲ್ಪಟ್ಟ ಇದು ಸಕಲ ಪಾಪಗಳನ್ನು ನಿವಾರಿಸುತ್ತದೆ. ಕೇವಲ ಕೇಳುವುದರಿಂದಲೇ ಸಕಲ ಮಂಗಳವನ್ನು ಕರುಣಿಸುವ ಈ ಕಥೆಯನ್ನು ಜಗತ್ತಿಗೆ ಹಂಚುವವರೇ ಅತ್ಯಂತ ಶ್ರೇಷ್ಠ ದಾನಿಗಳು.',
        'te': 'ఓ కృష్ణా! నీ కథామృతం తాపత్రయములతో వేగిపోయే జీవులకు ప్రాణదాత. మహాకవులచే కీర్తించబడినది, పాపహరమైనది. వినుటతోనే మంగళకరమైన నీ దివ్య కథలను గానం చేసేవారే ఈ లోకంలో పరమ దాతలు.',
        'hi': 'आपकी लीलामृत कथाएँ संसार के संतापों से तप्त जीवों के लिए अमृत हैं, महापुरुषों द्वारा प्रशंसित हैं, समस्त पापों का नाश करने वाली हैं। जो लोग इसका श्रवण और गान करते हैं, वे ही संसार में सबसे बड़े दानी हैं।',
        'en': 'The nectar of Your words and the descriptions of Your activities are the life and soul of those suffering in this material world. These narrations, transmitted by learned sages, eradicate one sinful reactions and bestow good fortune upon whoever hears them. Those who spread this message of Godhead are certainly doing the greatest relief work.',
      },
    ),

    // 12. Kali Yuga Dharma - Kaler Dosa-nidhe (SB 12.3.51)
    BhagavatamShloka(
      id: 'sb_12_3_51',
      skandha: 12,
      adhyaya: 3,
      verse: 51,
      significance: 'ಕಲಿಯುಗ ಹರಿನಾಮ ಸಂಕೀರ್ತನ ಮಹಿಮೆ • Kali Yuga Maha Mantra',
      sanskrit: 'कलेर्दोषनिधे राजन्नस्ति ह्येको महान् गुणः।\nकीर्तनादेव कृष्णस्य मुक्तसङ्गः परं व्रजेत्॥',
      verseByLang: {
        'sa': 'कलेर्दोषनिधे राजन्नस्ति ह्येको महान् गुणः।\nकीर्तनादेव कृष्णस्य मुक्तसङ्गः परं व्रजेत्॥',
        'kn': 'ಕಲೇರ್ದೋಷನಿಧೇ ರಾಜನ್ನಸ್ತಿ ಹ್ಯೇಕೋ ಮಹಾನ್ ಗುಣಃ ।\nಕೀರ್ತನಾದೇವ ಕೃಷ್ಣಸ್ಯ ಮುಕ್ತಸಂಗಃ ಪರಂ ವ್ರಜೇತ್ ॥',
        'te': 'కలేర్దోషనిధే రాజన్నస్తి హ్యేకో మహాన్ గుణః ।\nకీర్తనాదేవ కృష్ణస్య ముక్తసంగః పరం వ్రజేత్ ॥',
        'en': 'Kaler doṣa-nidhe rājann asti hy eko mahān guṇaḥ ।\nKīrtanād eva kṛṣṇasya mukta-saṅgaḥ paraṁ vrajet ॥',
      },
      meaningByLang: {
        'kn': 'ಓ ಪರೀಕ್ಷಿತ ರಾಜನೇ! ಕಲಿಯುಗವು ಅಸಂಖ್ಯಾತ ದೋಷಗಳ ಸಾಗರವಾಗಿದ್ದರೂ, ಇದರಲ್ಲಿ ಅತ್ಯಂತ ಮಹತ್ತರವಾದ ಒಂದು ದಿವ್ಯ ವರವಿದೆ: ಕೇವಲ ಶ್ರೀಕೃಷ್ಣನ ಪವಿತ್ರ ನಾಮ ಸಂಕೀರ್ತನೆಯಿಂದಲೇ ಮನುಷ್ಯನು ಸಮಸ್ತ ಭವಬಂಧನಗಳಿಂದ ಮುಕ್ತನಾಗಿ ಪರಮಪದವನ್ನು ಹೊಂದುತ್ತಾನೆ!',
        'te': 'రాజా! కలియుగం దోషముల సముద్రమైనప్పటికీ, దీనిలో ఒక గొప్ప గుణం ఉన్నది. కేవలం శ్రీకృష్ణుని నామ సంకీర్తనము వలననే మానవుడు సమస్త బంధముల నుండి విముక్తుడై పరమపదాన్ని చేరుకుంటాడు.',
        'hi': 'हे राजन्! यद्यपि कलियुग दोषों का खजाना है, फिर भी इसमें एक बहुत बड़ा गुण है। वह यह कि केवल श्रीकृष्ण के नाम-संकीर्तन से ही मनुष्य संसार के बंधनों से मुक्त होकर परम पद को प्राप्त कर लेता है।',
        'en': 'My dear King, although Kali-yuga is an ocean of faults, there is still one good quality about this age: simply by chanting the Hare Krishna maha-mantra, one can become free from material bondage and be promoted to the transcendental kingdom.',
      },
    ),

    // 13. Phala Shruti - Srimad Bhagavatam Puranam Amalam (SB 12.13.18)
    BhagavatamShloka(
      id: 'sb_12_13_18',
      skandha: 12,
      adhyaya: 13,
      verse: 18,
      significance: 'ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾ ಫಲಶ್ರುತಿ • Supreme Phala Shruti',
      sanskrit: 'श्रीमद्भागवतं पुराणाममलं यद्वैष्णवानां प्रियं\nयस्मिन् पारमहंस्यमेकममलं ज्ञानं परं गीयते।\nतच्छृण्वन् सुपठन् विचारणपरो भक्त्या विमुच्येन्नरः॥',
      verseByLang: {
        'sa': 'श्रीमद्भागवतं पुराणाममलं यद्वैष्णवानां प्रियं\nयस्मिन् पारमहंस्यमेकममलं ज्ञानं परं गीयते।\nतच्छृण्वन् सुपठन् विचारणपरो भक्त्या विमुच्येन्नरः॥',
        'kn': 'ಶ್ರೀಮದ್ಭಾಗವತಂ ಪುರಾಣಮಮಲಂ ಯದ್ವೈಷ್ಣವಾನಾಂ ಪ್ರಿಯಂ\nಯಸ್ಮಿನ್ ಪಾರಮಹಂಸ್ಯಮೇಕಮಮಲಂ ಜ್ಞಾನಂ ಪರಂ ಗೀಯತೇ ।\nತಚ್ಛೃಣ್ವನ್ ಸುಪಠನ್ ವಿಚಾರಣಪರೋ ಭಕ್ತ್ಯಾ ವಿಮುಚ್ಯೇನ್ನರಃ ॥',
        'te': 'శ్రీమద్భాగవతం పురాణమమలం యద్వైష్ణవానాం ప్రియం\nయస్మిన్ పారమహంస్యమేకమమలం జ్ఞానం పరం గీయతే ।\nతచ్ఛృణ్వన్ సుపఠన్ విచారణపరో భక్త్యా విముచ్యేన్నరః ॥',
        'en': 'Śrīmad-bhāgavataṁ purāṇam amalaṁ yad vaiṣṇavānāṁ priyaṁ\nYasmin pāramahaṁsyam ekam amalaṁ jñānaṁ paraṁ gīyate ।\nTac chṛṇvan su-paṭhan vicāraṇa-paro bhaktyā vimucyen naraḥ ॥',
      },
      meaningByLang: {
        'kn': 'ಶ್ರೀಮದ್ಭಾಗವತವು ಸಮಸ್ತ ಪುರಾಣಗಳಲ್ಲಿ ಅತ್ಯಂತ ನಿರ್ಮಲವಾದದ್ದು, ಪರಮ ಭಕ್ತ ವೈಷ್ಣವರಿಗೆ ಅತ್ಯಂತ ಪ್ರಿಯವಾದದ್ದು. ಇದರಲ್ಲಿ ಪರಮಹಂಸರು ಆಚರಿಸುವ ಶ್ರೇಷ್ಠ ಆತ್ಮಜ್ಞಾನವನ್ನು ಕೊಂಡಾಡಲಾಗಿದೆ. ಇದನ್ನು ಭಕ್ತಿಯಿಂದ ಶ್ರವಣ ಮಾಡುವ, ಪಠಿಸುವ ಹಾಗೂ ಮನನ ಮಾಡುವ ಮನುಷ್ಯನು ಭವಬಂಧನಗಳಿಂದ ಮುಕ್ತನಾಗಿ ಪರಮಪದವನ್ನು ಹೊಂದುತ್ತಾನೆ.',
        'te': 'శ్రీమద్భాగవతము సర్వ పురాణములలో అమృత తుల్యమైనది, భక్తులకు అత్యంత ప్రియమైనది. దీనిని భక్తితో వినువారు, పఠించువారు, మననము చేయువారు సంసార బంధముల నుండి విముక్తులవుతారు.',
        'hi': 'श्रीमद्भागवत पुराण निष्पाप और निर्मल है, यह वैष्णवों का परम प्रिय ग्रन्थ है। इसमें परमहंसों के शुद्ध ज्ञान का निरूपण हुआ है। जो मनुष्य भक्तिभाव से इसका श्रवण, पठन और मनन करता है, वह निश्चित ही मुक्त हो जाता है।',
        'en': 'Srimad-Bhagavatam is the spotless Purana. It is most dear to the Vaisnavas because it describes the pure and supreme knowledge of the paramahamsas. One who hears, reads and meditates upon this sacred text with devotion is liberated.',
      },
    ),
  ];

  /// Returns today's daily rotating Srimad Bhagavatam shloka
  static BhagavatamShloka getTodayShloka([DateTime? date]) {
    final targetDate = date ?? DateTime.now();
    final startOfYear = DateTime(targetDate.year, 1, 1);
    final dayIndex = targetDate.difference(startOfYear).inDays.abs();
    return curatedShlokas[dayIndex % curatedShlokas.length];
  }

  /// Returns a specific Skandha by number (1 to 12)
  static BhagavatamSkandha? getSkandha(int skandhaNumber) {
    if (skandhaNumber < 1 || skandhaNumber > skandhas.length) return null;
    return skandhas[skandhaNumber - 1];
  }

  /// Returns all shlokas belonging to a specific Skandha from curated repository
  static List<BhagavatamShloka> getShlokasForSkandha(int skandhaNumber) {
    return curatedShlokas.where((s) => s.skandha == skandhaNumber).toList();
  }

  /// Filters curated shlokas by search query (across reference, significance, verse, and meaning)
  static List<BhagavatamShloka> filterShlokas(
    List<BhagavatamShloka> source,
    String query,
    String lang,
  ) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source.where((s) {
      return s.getReference(lang).toLowerCase().contains(q) ||
          (s.significance?.toLowerCase().contains(q) ?? false) ||
          s.sanskrit.toLowerCase().contains(q) ||
          s.getVerse(lang).toLowerCase().contains(q) ||
          s.getMeaning(lang).toLowerCase().contains(q);
    }).toList();
  }

  /// Returns canonical Adhyayas (Chapters) for a specific Skandha
  static List<BhagavatamAdhyaya> getAdhyayasForSkandha(int skandhaNumber) {
    final skandha = getSkandha(skandhaNumber);
    if (skandha == null) return const [];

    final adhyayaTitles = _canonicalAdhyayaNames[skandhaNumber] ?? {};

    return List.generate(skandha.totalAdhyayas, (index) {
      final adhyayaNum = index + 1;
      final info = adhyayaTitles[adhyayaNum];

      final title = info != null
          ? {
              'kn': 'ಅಧ್ಯಾಯ $adhyayaNum • ${info['kn']!}',
              'te': 'అధ్యాయం $adhyayaNum • ${info['te'] ?? info['en'] ?? info['kn']!}',
              'hi': 'अध्याय $adhyayaNum • ${info['hi'] ?? info['en'] ?? info['kn']!}',
              'mr': 'अध्याय $adhyayaNum • ${info['hi'] ?? info['en'] ?? info['kn']!}',
              'ta': 'அத்தியாயம் $adhyayaNum • ${info['ta'] ?? info['en']!}',
              'ml': 'അധ്യായം $adhyayaNum • ${info['ml'] ?? info['en']!}',
              'en': 'Chapter $adhyayaNum • ${info['en'] ?? "Chapter $adhyayaNum"}',
            }
          : {
              'kn': 'ಅಧ್ಯಾಯ $adhyayaNum • ಪಾವನ ಚರಿತ್ರೆ',
              'te': 'అధ్యాయం $adhyayaNum • పావన చరిత్ర',
              'hi': 'अध्याय $adhyayaNum • पावन चरित्र',
              'mr': 'अध्याय $adhyayaNum • पावन चरित्र',
              'ta': 'அத்தியாயம் $adhyayaNum • புனித வரலாறு',
              'ml': 'അധ്യായം $adhyayaNum • പാവന ചരിതം',
              'en': 'Chapter $adhyayaNum • Sacred Discourse',
            };

      final theme = info != null
          ? {
              'kn': info['theme_kn'] ?? info['kn']!,
              'en': info['theme_en'] ?? info['en'] ?? '',
            }
          : {
              'kn': '${skandha.getName('kn')} ಲೀಲಾ ನಿರೂಪಣೆ',
              'hi': '${skandha.getName('hi')} लीला',
              'te': '${skandha.getName('te')} లీల',
              'ta': '${skandha.getName('ta')} லீலை',
              'en': '${skandha.sanskritName} Chapter $adhyayaNum',
            };

      final shlokas = curatedShlokas
          .where((s) => s.skandha == skandhaNumber && s.adhyaya == adhyayaNum)
          .toList();

      return BhagavatamAdhyaya(
        skandha: skandhaNumber,
        adhyaya: adhyayaNum,
        title: title,
        theme: theme,
        totalVerses: (shlokas.isNotEmpty ? shlokas.length : 35),
        isFeaturedParayana: shlokas.isNotEmpty,
        shlokas: shlokas,
      );
    });
  }

  /// Canonical traditional Adhyaya titles for prominent chapters
  static const Map<int, Map<int, Map<String, String>>> _canonicalAdhyayaNames = {
    1: {
      1: {'kn': 'ಶೌನಕಾದಿ ಋಷಿಗಳ ಪ್ರಶ್ನೆಗಳು (ಮಂಗಳಾಚರಣೆ)', 'en': 'Questions by the Sages & Mangalacharana', 'theme_kn': 'ಭಾಗವತ ಮಹಿಮೆ', 'theme_en': 'Glory of Bhagavatam'},
      2: {'kn': 'ದಿವ್ಯ ಭಕ್ತಿ ಯೋಗದ ಶ್ರೇಷ್ಠತೆ', 'en': 'Divinity and Divine Service', 'theme_kn': 'ಭಕ್ತಿ ಯೋಗ', 'theme_en': 'Bhakti Yoga'},
      3: {'kn': 'ಭಗವಂತನ ಇಪ್ಪತ್ನಾಲ್ಕು ಅವತಾರಗಳು', 'en': 'Krishna is the Source of All Incarnations', 'theme_kn': 'ಅವತಾರ ಲೀಲೆ', 'theme_en': 'Avataras'},
      4: {'kn': 'ವ್ಯಾಸ ಮುನಿಗಳ ವಿಷಾದ', 'en': 'Appearance of Sri Narada', 'theme_kn': 'ವ್ಯಾಸ ನಾರದ ಸಂವಾದ', 'theme_en': 'Vyasa & Narada'},
      5: {'kn': 'ನಾರದರ ಉಪದೇಶ', 'en': 'Narada Instructions on Srimad-Bhagavatam', 'theme_kn': 'ಭಾಗವತ ರಚನೆ', 'theme_en': 'Composition'},
      6: {'kn': 'ನಾರದರ ಪೂರ್ವ ಜನ್ಮ ಚರಿತ್ರೆ', 'en': 'Conversation Between Narada and Vyasa', 'theme_kn': 'ನಾರದ ಸಿದ್ಧಿ', 'theme_en': 'Narada Enlightenment'},
      7: {'kn': 'ಅಶ್ವತ್ಥಾಮನ ದಂಡನೆ', 'en': 'The Punishment of Asvatthama', 'theme_kn': 'ದ್ರೌಪದೀ ಕ್ಷಮೆ', 'theme_en': 'Draupadi Forgiveness'},
      8: {'kn': 'ಕುಂತೀದೇವಿಯ ಪರಮ ಭಕ್ತಿ ಸ್ತುತಿ', 'en': 'Prayers by Queen Kunti & Parikshit Saved', 'theme_kn': 'ಕುಂತೀ ಸ್ತುತಿ', 'theme_en': 'Kunti Stuti'},
      9: {'kn': 'ಭೀಷ್ಮ ಪಿತಾಮಹರ ನಿರ್ಯಾಣ ಸ್ತುತಿ', 'en': 'The Passing of Bhishmadeva', 'theme_kn': 'ಭೀಷ್ಮ ಮುಕ್ತಿ', 'theme_en': 'Bhishma Nirvana'},
      10: {'kn': 'ಶ್ರೀಕೃಷ್ಣನ ದ್ವಾರಕಾ ಪ್ರಸ್ಥಾನ', 'en': 'Departure of Lord Krishna for Dvaraka', 'theme_kn': 'ದ್ವಾರಕಾ ಗಮನ', 'theme_en': 'Dvaraka'},
      19: {'kn': 'ಶುಕದೇವರ ಆಗಮನ & ಪರೀಕ್ಷಿತ ಶರಣಾಗತಿ', 'en': 'The Appearance of Sukadeva Gosvami', 'theme_kn': 'ಶುಕಾಗಮನ', 'theme_en': 'Sukadeva Arrival'},
    },
    2: {
      1: {'kn': 'ವಿರಾಟ ರೂಪದ ಪಾವನ ಧ್ಯಾನ', 'en': 'The First Step in God Realization', 'theme_kn': 'ವಿರಾಟ ಧ್ಯಾನ', 'theme_en': 'Cosmic Form'},
      2: {'kn': 'ಹೃದಯಸ್ಥ ಪರಮಾತ್ಮನ ಸಾಕ್ಷಾತ್ಕಾರ', 'en': 'The Lord in the Heart', 'theme_kn': 'ಆತ್ಮಸಾಕ್ಷಾತ್ಕಾರ', 'theme_en': 'Inner Lord'},
      9: {'kn': 'ಚತುಶ್ಶ್ಲೋಕೀ ಭಾಗವತ (೪ ಬೀಜ ಶ್ಲೋಕಗಳು)', 'en': 'Answers by Citing the Lord Version (Chatushloki)', 'theme_kn': 'ಚತುಶ್ಶ್ಲೋಕೀ', 'theme_en': 'Chatushloki'},
      10: {'kn': 'ಮಹಾಪುರಾಣದ ಹತ್ತು ಲಕ್ಷಣಗಳು', 'en': 'Bhagavatam is the Answer to All Questions', 'theme_kn': 'ಭಾಗವತ ಲಕ್ಷಣ', 'theme_en': '10 Characteristics'},
    },
    3: {
      13: {'kn': 'ವರಾಹ ಅವತಾರ ಪ್ರಾದುರ್ಭಾವ', 'en': 'The Appearance of Lord Varaha', 'theme_kn': 'ವರಾಹ ಲೀಲೆ', 'theme_en': 'Lord Varaha'},
      25: {'kn': 'ಕಪಿಲ ದೇವಹೂತಿ ಭಕ್ತಿ ಯೋಗೋಪದೇಶ', 'en': 'The Glories of Devotional Service', 'theme_kn': 'ಕಪಿಲ ಗೀತೆ', 'theme_en': 'Kapila Gita'},
      28: {'kn': 'ಧ್ಯಾನ ಯೋಗ & ಭಗವತ್ಸ್ವರೂಪ ದರ್ಶನ', 'en': 'Kapila Instructions on the Execution of Devotional Service', 'theme_kn': 'ಅಷ್ಟಾಂಗ ಯೋಗ', 'theme_en': 'Meditation'},
    },
    4: {
      4: {'kn': 'ಸತೀ ದೇವಿಯ ಪ್ರಾಣತ್ಯಾಗ', 'en': 'Sati Quits Her Body', 'theme_kn': 'ದಕ್ಷ ಯಜ್ಞ ಭಂಗ', 'theme_en': 'Daksha Sacrifice'},
      8: {'kn': 'ಬಾಲಕ ಧ್ರುವನ ತಪಸ್ಸು', 'en': 'Dhruva Leaves Home for the Forest', 'theme_kn': 'ಧ್ರುವ ತಪಸ್ಸು', 'theme_en': 'Dhruva Tapasya'},
      9: {'kn': 'ಧ್ರುವ ಮಹಾರಾಜರ ಪರಮ ಸ್ತುತಿ', 'en': 'Dhruva Returns Home & Sings Prayers', 'theme_kn': 'ಧ್ರುವ ಸ್ತುತಿ', 'theme_en': 'Dhruva Stuti'},
      15: {'kn': 'ಪೃಥು ಮಹಾರಾಜರ ಅವತಾರ', 'en': 'Birth and Kingly Coronation of King Prthu', 'theme_kn': 'ಪೃಥು ಅವತಾರ', 'theme_en': 'King Prthu'},
    },
    5: {
      5: {'kn': 'ಋಷಭದೇವರ ಪರಮಹಂಸ ಉಪದೇಶ', 'en': 'Lord Rsabhadeva Teachings to His Sons', 'theme_kn': 'ಋಷಭೋಪದೇಶ', 'theme_en': 'Rishabhadeva'},
      9: {'kn': 'ಜಡ ಭರತ ಚರಿತ್ರೆ', 'en': 'The Supreme Character of Jada Bharata', 'theme_kn': 'ಜಡಭರತ', 'theme_en': 'Jada Bharata'},
      11: {'kn': 'ರಹೂಗಣ ರಾಜನಿಗೆ ಜ್ಞಾನೋಪದೇಶ', 'en': 'Jada Bharata Instructs King Rahugana', 'theme_kn': 'ಆತ್ಮ ಜ್ಞಾನ', 'theme_en': 'Enlightenment'},
    },
    6: {
      1: {'kn': 'ಅಜಾಮಿಳನ ಕಥೆ & ಯಮದೂತರ ಸಂವಾದ', 'en': 'The History of the Life of Ajamila', 'theme_kn': 'ಅಜಾಮಿಳ ಕಥೆ', 'theme_en': 'Ajamila'},
      2: {'kn': 'ನಾರಾಯಣ ನಾಮ ಮಹಿಮೆ', 'en': 'Ajamila Delivered by the Vishnudutas', 'theme_kn': 'ನಾಮ ಮಹಿಮೆ', 'theme_en': 'Holy Name'},
      11: {'kn': 'ವೃತ್ರಾಸುರನ ಭಕ್ತಿ ಸ್ತುತಿ', 'en': 'The Transcendental Qualities of Vritrasura', 'theme_kn': 'ವೃತ್ರಾಸುರ ಸ್ತುತಿ', 'theme_en': 'Vritrasura Prayers'},
    },
    7: {
      5: {'kn': 'ಪ್ರಹ್ಲಾದನ ನವವಿಧ ಭಕ್ತಿ ಬೋಧನೆ', 'en': 'Prahlada Maharaja, the Saintly Son of Hiranyakasipu', 'theme_kn': 'ನವವಿಧ ಭಕ್ತಿ', 'theme_en': '9 Limbs of Bhakti'},
      8: {'kn': 'ಕಂಬದಿಂದ ಉಗ್ರ ನರಸಿಂಹ ಅವತಾರ', 'en': 'Lord Nrsimhadeva Slays the King of the Demons', 'theme_kn': 'ನರಸಿಂಹ ಪ್ರಕಟ', 'theme_en': 'Narasimha Appearance'},
      9: {'kn': 'ಪ್ರಹ್ಲಾದ ಮಹಾರಾಜರ ಶಾಂತ ಸ್ತುತಿ', 'en': 'Prahlada Pacifies Lord Nrsimhadeva with Prayers', 'theme_kn': 'ಪ್ರಹ್ಲಾದ ಸ್ತುತಿ', 'theme_en': 'Prahlada Stuti'},
    },
    8: {
      2: {'kn': 'ಮೊಸಳೆ ಹಿಡಿದ ಗಜೇಂದ್ರನ ಆಕ್ರಂದನ', 'en': 'The Elephant Gajendra in Great Distress', 'theme_kn': 'ಗಜೇಂದ್ರ ಸಂಕಟ', 'theme_en': 'Gajendra Distress'},
      3: {'kn': 'ಗಜೇಂದ್ರ ಮೋಕ್ಷ ಪರಮ ಸ್ತೋತ್ರ', 'en': 'Gajendra Prayers of Surrender', 'theme_kn': 'ಗಜೇಂದ್ರ ಮೋಕ್ಷ', 'theme_en': 'Gajendra Moksha'},
      18: {'kn': 'ವಾಮನಾವತಾರ ಪ್ರಾದುರ್ಭಾವ', 'en': 'Lord Vamanadeva, the Dwarf Incarnation', 'theme_kn': 'ವಾಮನ ಲೀಲೆ', 'theme_en': 'Vamana Avatara'},
      19: {'kn': 'ವಾಮನ-ಬಲಿ ಚಕ್ರವರ್ತಿ ಸಂವಾದ', 'en': 'Lord Vamanadeva Begs Charity from Bali Maharaja', 'theme_kn': 'ಬಲಿ ಶರಣಾಗತಿ', 'theme_en': 'Bali Surrender'},
    },
    9: {
      4: {'kn': 'ಅಂಬರೀಷ ರಾಜ & ದೂರ್ವಾಸ ಮುನಿ', 'en': 'Durvasa Muni Cursed by the Sudarshana Chakra', 'theme_kn': 'ಅಂಬರೀಷ ರಕ್ಷಣೆ', 'theme_en': 'Ambarisha'},
      10: {'kn': 'ಮರ್ಯಾದಾ ಪುರುಷೋತ್ತಮ ಶ್ರೀರಾಮ ಚರಿತ್ರೆ', 'en': 'The Pastimes of the Supreme Lord, Ramacandra', 'theme_kn': 'ಶ್ರೀರಾಮ ಲೀಲೆ', 'theme_en': 'Sri Rama Leela'},
      11: {'kn': 'ಶ್ರೀರಾಮ ರಾಜ್ಯ ಪಟ್ಟಾಭಿಷೇಕ', 'en': 'Lord Ramacandra Rules the World', 'theme_kn': 'ರಾಮರಾಜ್ಯ', 'theme_en': 'Rama Rajya'},
    },
    10: {
      3: {'kn': 'ಶ್ರೀಕೃಷ್ಣ ಕಾರಾಗೃಹ ಜನನ & ದಿವ್ಯ ಸ್ತುತಿ', 'en': 'The Birth of Lord Krishna', 'theme_kn': 'ಕೃಷ್ಣ ಜನ್ಮ', 'theme_en': 'Krishna Birth'},
      9: {'kn': 'ದಾಮೋದರ ಲೀಲೆ (ಉಖಲ ಬಂಧನ)', 'en': 'Mother Yasoda Binds Lord Damodara', 'theme_kn': 'ದಾಮೋದರ ಲೀಲೆ', 'theme_en': 'Damodara Lila'},
      21: {'kn': 'ವೇಣು ಗೀತೆ (ದಿವ್ಯ ಮುರಳಿ ಗಾನ)', 'en': 'The Gopis Glorify the Song of Krishna Flute', 'theme_kn': 'ವೇಣು ಗೀತೆ', 'theme_en': 'Venu Gita'},
      25: {'kn': 'ಗೋವರ್ಧನೋದ್ಧಾರ ಲೀಲೆ', 'en': 'Lord Krishna Lifts Govardhana Hill', 'theme_kn': 'ಗೋವರ್ಧನ ಧಾರಿ', 'theme_en': 'Govardhana'},
      31: {'kn': 'ಗೋಪೀ ಗೀತೆ (ತವ ಕಥಾಮೃತಂ)', 'en': 'The Gopis Songs of Separation (Gopi Gita)', 'theme_kn': 'ಗೋಪೀ ಗೀತೆ', 'theme_en': 'Gopi Gita'},
      47: {'kn': 'ಭ್ರಮರ ಗೀತೆ & ಉದ್ಧವ ಆಗಮನ', 'en': 'The Delivery of the Message of Krishna to the Gopis', 'theme_kn': 'ಭ್ರಮರ ಗೀತೆ', 'theme_en': 'Bhramara Gita'},
      53: {'kn': 'ರುಕ್ಮಿಣೀ ಸಂದೇಶ & ಹರಣ', 'en': 'Krishna Kidnaps Rukmini', 'theme_kn': 'ರುಕ್ಮಿಣೀ ಕಲ್ಯಾಣ', 'theme_en': 'Rukmini Kalyana'},
      81: {'kn': 'ಸುದಾಮ ವಿಪ್ರ ಚರಿತ್ರೆ (ಕುಚೇಲ ಸಖ್ಯ)', 'en': 'The Lord Blesses the Brahmana Sudama', 'theme_kn': 'ಸುದಾಮ ಸಖ್ಯ', 'theme_en': 'Sudama Vipra'},
    },
    11: {
      7: {'kn': 'ಅವಧೂತರ ೨೪ ಗುರುಗಳ ಉಪದೇಶ', 'en': 'Lord Krishna Instructs Uddhava (24 Gurus)', 'theme_kn': '೨೪ ಗುರುಗಳು', 'theme_en': '24 Gurus'},
      14: {'kn': 'ಭಕ್ತಿ ಯೋಗದ ಪರಮ ಶ್ರೇಷ್ಠತೆ', 'en': 'Lord Krishna Explains the Superiority of Bhakti', 'theme_kn': 'ಉದ್ಧವ ಗೀತೆ', 'theme_en': 'Bhakti Superiority'},
      29: {'kn': 'ಉದ್ಧವನಿಗೆ ಅಂತಿಮ ಸಂದೇಶ & ಬದರಿಕಾ ಗಮನ', 'en': 'Uddhava Concludes His Prayers & Departs for Badarikasrama', 'theme_kn': 'ಉದ್ಧವ ಮುಕ್ತಿ', 'theme_en': 'Uddhava Departure'},
    },
    12: {
      2: {'kn': 'ಕಲಿಯುಗದ ಲಕ್ಷಣಗಳು & ಭವಿಷ್ಯವಾಣಿ', 'en': 'The Symptoms of the Age of Kali', 'theme_kn': 'ಕಲಿಯುಗ ಧರ್ಮ', 'theme_en': 'Kali Yuga'},
      3: {'kn': 'ಕಲಿ ದೋಷ ನಿವಾರಣೆ: ಹರಿನಾಮ ಸಂಕೀರ್ತನ', 'en': 'The Bhumi-gita & Holy Name as Sole Remedy', 'theme_kn': 'ಹರಿನಾಮ ಸಂಕೀರ್ತನ', 'theme_en': 'Nama Sankirtana'},
      6: {'kn': 'ಪರೀಕ್ಷಿತ ಮಹಾರಾಜರ ಪರಮ ಮೋಕ್ಷ', 'en': 'The Passing of King Parikshit', 'theme_kn': 'ಪರೀಕ್ಷಿತ ಮುಕ್ತಿ', 'theme_en': 'Parikshit Liberation'},
      13: {'kn': 'ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾತ್ಮ್ಯ & ದಿವ್ಯ ಫಲಶ್ರುತಿ', 'en': 'The Glories of Srimad-Bhagavatam & Phala Shruti', 'theme_kn': 'ಫಲಶ್ರುತಿ', 'theme_en': 'Phala Shruti'},
    },
  };

  /// Fetches a specific Bhagavatam Shloka with target language translation & local persistence
  static Future<BhagavatamShloka> fetchShloka({
    required int skandha,
    required int adhyaya,
    required int verse,
    String? targetLang,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final effectiveTargetLang = (targetLang != null && targetLang.isNotEmpty)
        ? targetLang
        : (prefs.getString(AppConstants.keySelectedLanguage) ?? AppConstants.langKannada);

    final key = 'sb_${skandha}_${adhyaya}_$verse';

    // 1. Check in-memory cache
    if (_memoryCache.containsKey(key)) {
      final cached = _memoryCache[key]!;
      if (effectiveTargetLang == 'en' ||
          (cached.meaningByLang.containsKey(effectiveTargetLang) &&
              cached.meaningByLang[effectiveTargetLang]!.isNotEmpty)) {
        return cached;
      }
    }

    // 2. Check curated repository
    for (final s in curatedShlokas) {
      if (s.skandha == skandha && s.adhyaya == adhyaya && s.verse == verse) {
        if (effectiveTargetLang != 'en' &&
            (!s.meaningByLang.containsKey(effectiveTargetLang) ||
                s.meaningByLang[effectiveTargetLang]!.isEmpty)) {
          final enMeaning = s.getMeaning('en');
          if (enMeaning.isNotEmpty) {
            final translated = await SongTranslationService.instance.translate(
              enMeaning,
              effectiveTargetLang,
            );
            if (translated.isNotEmpty && translated != enMeaning) {
              final updated = Map<String, String>.from(s.meaningByLang);
              updated[effectiveTargetLang] = translated;
              final res = s.copyWith(meaningByLang: updated);
              _memoryCache[key] = res;
              return res;
            }
          }
        }
        _memoryCache[key] = s;
        return s;
      }
    }

    // 3. Check SharedPreferences
    final prefKey = 'bhagavatam_shloka_v1_${skandha}_${adhyaya}_$verse';
    try {
      final raw = prefs.getString(prefKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final verseObj = BhagavatamShloka.fromJson(decoded);
        if (effectiveTargetLang != 'en') {
          if (verseObj.meaningByLang.containsKey(effectiveTargetLang) &&
              verseObj.meaningByLang[effectiveTargetLang]!.isNotEmpty &&
              verseObj.meaningByLang[effectiveTargetLang] != verseObj.meaningByLang['en']) {
            _memoryCache[key] = verseObj;
            return verseObj;
          }
          final enMeaning = verseObj.getMeaning('en');
          if (enMeaning.isNotEmpty) {
            final translated = await SongTranslationService.instance.translate(
              enMeaning,
              effectiveTargetLang,
            );
            if (translated.isNotEmpty && translated != enMeaning) {
              final updated = Map<String, String>.from(verseObj.meaningByLang);
              updated[effectiveTargetLang] = translated;
              final res = verseObj.copyWith(meaningByLang: updated);
              await prefs.setString(prefKey, jsonEncode(res.toJson()));
              _memoryCache[key] = res;
              return res;
            }
          }
        }
        _memoryCache[key] = verseObj;
        return verseObj;
      }
    } catch (e) {
      debugPrint('[SrimadBhagavatamService] Cache read error: $e');
    }

    // 4. Fallback to curated Shloka
    final fallback = getTodayShloka();
    _memoryCache[key] = fallback;
    return fallback;
  }

  static int _parseVerseNumber(dynamic rawVerse) {
    final str = (rawVerse ?? '1').toString().trim();
    final match = RegExp(r'\d+').firstMatch(str);
    return match != null ? (int.tryParse(match.group(0)!) ?? 1) : 1;
  }

  /// Parses chapter JSON list from gita/Datasets ("With Purport" or "verse_texts" schemas).
  static List<BhagavatamShloka> parseChapterJson({
    required int skandha,
    required int adhyaya,
    required List<dynamic> items,
  }) {
    final curatedMap = <int, BhagavatamShloka>{
      for (final s in curatedShlokas)
        if (s.skandha == skandha && s.adhyaya == adhyaya) s.verse: s,
    };

    final result = <BhagavatamShloka>[];
    for (final raw in items) {
      if (raw is! Map) continue;
      final verseLabel = (raw['verse'] ?? raw['verse_id'] ?? '').toString().trim();
      final verseNum = _parseVerseNumber(verseLabel);

      if (curatedMap.containsKey(verseNum)) {
        result.add(curatedMap[verseNum]!);
        continue;
      }

      final devanagari = (raw['devanagari'] ?? '').toString().trim();
      final iast = (raw['english_devnagari'] ?? '').toString().trim();
      final translation = (raw['translation'] ?? raw['text'] ?? '').toString().trim();
      final purport = (raw['purport'] ?? '').toString().trim();

      if (devanagari.isEmpty && translation.isEmpty) continue;

      final sanskritText = devanagari.isNotEmpty ? devanagari : iast;
      final rangeTag = verseLabel.contains('-') ? 'Verses $verseLabel' : null;

      result.add(
        BhagavatamShloka(
          id: 'sb_${skandha}_${adhyaya}_$verseNum',
          skandha: skandha,
          adhyaya: adhyaya,
          verse: verseNum,
          sanskrit: sanskritText,
          verseByLang: {
            'sa': sanskritText,
            if (iast.isNotEmpty) 'en': iast,
          },
          meaningByLang: {
            if (translation.isNotEmpty) 'en': translation,
          },
          commentary: purport.isNotEmpty ? {'en': purport} : null,
          significance: rangeTag,
        ),
      );
    }

    // Ensure any curated verses not matched by number are still included in sorted order
    final existingVerses = result.map((e) => e.verse).toSet();
    for (final curated in curatedMap.values) {
      if (!existingVerses.contains(curated.verse)) {
        result.add(curated);
      }
    }
    result.sort((a, b) => a.verse.compareTo(b.verse));
    return result;
  }

  /// Fetches all verses for any Skandha & Adhyaya (1..335) with SharedPreferences offline cache.
  static Future<List<BhagavatamShloka>> fetchAdhyayaShlokas({
    required int skandha,
    required int adhyaya,
    http.Client? client,
  }) async {
    final cacheKey = 'sb_ch_${skandha}_$adhyaya';
    if (_chapterCache.containsKey(cacheKey) && _chapterCache[cacheKey]!.isNotEmpty) {
      return _chapterCache[cacheKey]!;
    }

    final curatedForChapter = curatedShlokas
        .where((s) => s.skandha == skandha && s.adhyaya == adhyaya)
        .toList();

    final prefs = await SharedPreferences.getInstance();
    final prefKey = 'bhagavatam_chapter_v1_${skandha}_$adhyaya';
    try {
      final cachedRaw = prefs.getString(prefKey);
      if (cachedRaw != null && cachedRaw.isNotEmpty) {
        final decoded = jsonDecode(cachedRaw) as List<dynamic>;
        final parsed = decoded
            .whereType<Map>()
            .map((e) => BhagavatamShloka.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (parsed.isNotEmpty) {
          _chapterCache[cacheKey] = parsed;
          return parsed;
        }
      }
    } catch (e) {
      debugPrint('[SrimadBhagavatamService] Chapter cache read error: $e');
    }

    final httpClient = client ?? http.Client();
    final ownsClient = client == null;
    try {
      final primaryUri = Uri.parse(
        'https://raw.githubusercontent.com/gita/Datasets/main/srimad-bhagavatam/With%20Purport/Canto%20$skandha/chapter$adhyaya.json',
      );
      var response = await httpClient
          .get(primaryUri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        final fallbackUri = Uri.parse(
          'https://raw.githubusercontent.com/gita/Datasets/main/srimad-bhagavatam/verse_texts/Canto_$skandha/chapter_$adhyaya.json',
        );
        response = await httpClient
            .get(fallbackUri, headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 8));
      }

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes, allowMalformed: true));
        if (decoded is List) {
          final parsed = parseChapterJson(
            skandha: skandha,
            adhyaya: adhyaya,
            items: decoded,
          );
          if (parsed.isNotEmpty) {
            _chapterCache[cacheKey] = parsed;
            await prefs.setString(
              prefKey,
              jsonEncode(parsed.map((e) => e.toJson()).toList()),
            );
            return parsed;
          }
        }
      }
    } catch (e) {
      debugPrint('[SrimadBhagavatamService] Chapter fetch error ($skandha.$adhyaya): $e');
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }

    return curatedForChapter;
  }

  /// Translates an English shloka meaning into targetLang (e.g. kn/te/hi/ta/ml/mr) in safe chunks.
  static Future<BhagavatamShloka> localizeShlokaMeaning(
    BhagavatamShloka shloka,
    String targetLang,
  ) async {
    if (targetLang == 'en' || targetLang == 'sa') return shloka;
    final existing = shloka.meaningByLang[targetLang];
    if (existing != null && existing.isNotEmpty) return shloka;

    final enText = shloka.getMeaning('en');
    if (enText.isEmpty) return shloka;

    // Split long prose safely at sentence boundaries (MyMemory works reliably <= 450 chars per call)
    final chunks = <String>[];
    if (enText.length <= 450) {
      chunks.add(enText);
    } else {
      final sentences = enText.split(RegExp(r'(?<=[.!?])\s+'));
      final buffer = StringBuffer();
      for (final sentence in sentences) {
        if (buffer.length + sentence.length + 1 > 450 && buffer.isNotEmpty) {
          chunks.add(buffer.toString().trim());
          buffer.clear();
        }
        if (sentence.length > 450) {
          chunks.add(sentence.substring(0, 450));
        } else {
          if (buffer.isNotEmpty) buffer.write(' ');
          buffer.write(sentence);
        }
      }
      if (buffer.isNotEmpty) {
        chunks.add(buffer.toString().trim());
      }
    }

    final translatedParts = <String>[];
    for (final chunk in chunks) {
      final translated = await SongTranslationService.instance.translate(chunk, targetLang);
      translatedParts.add(translated);
    }

    final combined = translatedParts.join(' ').trim();
    if (combined.isEmpty || combined == enText) return shloka;

    final updatedMeanings = Map<String, String>.from(shloka.meaningByLang);
    updatedMeanings[targetLang] = combined;
    return shloka.copyWith(meaningByLang: updatedMeanings);
  }
}

