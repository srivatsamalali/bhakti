import 'package:flutter/material.dart';
import 'song_model.dart';

/// Representation of a Sacred Deity for the Library Grid Bifurcation
class DeityModel {
  final String id;
  final String nameKn;
  final String nameEn;
  final Map<String, String> localizedNames;
  final String imageAsset;
  final List<String> keywords;
  final bool isSearchTile;
  final Color cardColor;

  const DeityModel({
    required this.id,
    required this.nameKn,
    required this.nameEn,
    required this.localizedNames,
    required this.imageAsset,
    required this.keywords,
    this.isSearchTile = false,
    this.cardColor = const Color(0xFFFFF8E7),
  });

  /// Name based on current locale code with graceful fallbacks
  String getName(String langCode) {
    if (localizedNames.containsKey(langCode) && localizedNames[langCode]!.isNotEmpty) {
      return localizedNames[langCode]!;
    }
    if (langCode == 'kn') return nameKn;
    return localizedNames['kn'] ?? nameEn;
  }

  /// Filters songs that match this deity accurately by assigned deity and title
  List<SongModel> filterSongs(List<SongModel> allSongs) {
    if (isSearchTile) return allSongs;
    final lowerKeywords = keywords.map((k) => k.toLowerCase().trim()).toList();

    return allSongs.where((song) {
      final title = song.title.toLowerCase();
      final deity = song.deity.toLowerCase();

      final localizedTitles = song.titleLocalized?.values.map((v) => v.toLowerCase()).toList() ?? [];
      final localizedDeities = song.deityLocalized?.values.map((v) => v.toLowerCase()).toList() ?? [];

      // 1. Primary check: Does the song's assigned deity match this deity's keywords?
      final deityMatches = lowerKeywords.any((keyword) {
        if (deity.contains(keyword)) return true;
        if (localizedDeities.any((d) => d.contains(keyword))) return true;
        return false;
      });

      // 2. Secondary check: Does the song title explicitly mention this deity?
      final titleMatches = lowerKeywords.any((keyword) {
        if (title.contains(keyword)) return true;
        if (localizedTitles.any((t) => t.contains(keyword))) return true;
        return false;
      });

      if (!deityMatches && !titleMatches) return false;

      // Disambiguation:
      // Venkateshwara/Srinivasa songs (e.g. Govinda Namavali, Suprabhatam) should go to Srinivasa, not generic Vishnu/Krishna
      if ((id == 'vishnu' || id == 'krishna') &&
          (deity.contains('venkateswara') ||
           deity.contains('venkateshwara') ||
           deity.contains('balaji') ||
           deity.contains('srinivasa') ||
           title.contains('venkateswara') ||
           title.contains('venkateshwara'))) {
        return false;
      }

      return true;
    }).toList();
  }

  /// Master list of deities matching user's requested grid layout with full multi-language support
  static const List<DeityModel> defaultDeities = [
    // Row 1
    DeityModel(
      id: 'search_favorites',
      nameKn: 'ಹುಡುಕಿ / ಇಚ್ಛೆ',
      nameEn: 'Search / Wishlist',
      localizedNames: {
        'kn': 'ಹುಡುಕಿ / ಇಚ್ಛೆ',
        'te': 'వెతకండి / ఇష్టమైనవి',
        'hi': 'खोजें / पसंदीदा',
        'mr': 'शोधा / आवडते',
        'ta': 'தேடு / விருப்பம்',
        'ml': 'തിരയുക / ഇഷ്ടപ്പെട്ടവ',
        'en': 'Search / Wishlist',
      },
      imageAsset: '',
      keywords: [],
      isSearchTile: true,
      cardColor: Color(0xFF6B48D6),
    ),
    DeityModel(
      id: 'ganesha',
      nameKn: 'ಗಣೇಶ',
      nameEn: 'Lord Ganesha',
      localizedNames: {
        'kn': 'ಗಣೇಶ',
        'te': 'గణేశుడు',
        'hi': 'गणेश',
        'mr': 'गणेश',
        'ta': 'விநாயகர்',
        'ml': 'ഗണേശൻ',
        'en': 'Lord Ganesha',
      },
      imageAsset: 'assets/images/pooja/ganesha.png',
      keywords: [
        'ganesha', 'ganesh', 'ganapati', 'ganapathi', 'vinayaka', 'vighnaharta',
        'ಗಣೇಶ', 'ಗಣಪತಿ', 'ವಿನಾಯಕ', 'ವಿಘ್ನಹರ್ತ', 'गणेश', 'గణేశ'
      ],
      cardColor: Color(0xFFFFF3E0),
    ),
    DeityModel(
      id: 'gayatri',
      nameKn: 'ಗಾಯತ್ರಿ',
      nameEn: 'Gayatri Devi',
      localizedNames: {
        'kn': 'ಗಾಯತ್ರಿ',
        'te': 'గాయత్రి',
        'hi': 'गायत्री',
        'mr': 'गायत्री',
        'ta': 'காயத்ரி',
        'ml': 'ഗായത്രി',
        'en': 'Gayatri Devi',
      },
      imageAsset: 'assets/images/deities/gayatri.jpg',
      keywords: [
        'gayatri', 'gayathri', 'universal mother', 'savitri',
        'ಗಾಯತ್ರಿ', 'ವೇದಮಾತೆ', 'ಸಾವಿತ್ರಿ', 'गायत्री', 'గాయత్రి'
      ],
      cardColor: Color(0xFFFFF9C4),
    ),

    // Row 2
    DeityModel(
      id: 'parvati',
      nameKn: 'ಪಾರ್ವತಿ',
      nameEn: 'Goddess Parvati',
      localizedNames: {
        'kn': 'ಪಾರ್ವತಿ',
        'te': 'పార్వతి',
        'hi': 'पार्वती',
        'mr': 'पार्वती',
        'ta': 'பார்வதி',
        'ml': 'പാർവതി',
        'en': 'Goddess Parvati',
      },
      imageAsset: 'assets/images/pooja/chamundi.png',
      keywords: [
        'parvati', 'lalitha', 'chamundi', 'durga', 'devi', 'bhavani', 'amba', 'vasavi', 'parameshwari', 'kanika',
        'ಪಾರ್ವತಿ', 'ಚಾಮುಂಡಿ', 'ದುರ್ಗಾ', 'ಲಲಿತಾ', 'ದೇವಿ', 'ಭವಾನಿ', 'पार्वती'
      ],
      cardColor: Color(0xFFFFEBEE),
    ),
    DeityModel(
      id: 'lakshmi',
      nameKn: 'ಲಕ್ಷ್ಮಿ',
      nameEn: 'Goddess Lakshmi',
      localizedNames: {
        'kn': 'ಲಕ್ಷ್ಮಿ',
        'te': 'లక్ష్మి',
        'hi': 'लक्ष्मी',
        'mr': 'लक्ष्मी',
        'ta': 'லட்சுமி',
        'ml': 'ലക്ഷ്മി',
        'en': 'Goddess Lakshmi',
      },
      imageAsset: 'assets/images/pooja/lakshmi.png',
      keywords: [
        'lakshmi', 'laxmi', 'mahalakshmi', 'ashtalakshmi', 'bhagya', 'bhagyada',
        'ಲಕ್ಷ್ಮಿ', 'ಮಹಾಲಕ್ಷ್ಮಿ', 'ಅಷ್ಟಲಕ್ಷ್ಮಿ', 'ಭಾಗ್ಯದ', 'लक्ष्मी', 'లక్ష్మి'
      ],
      cardColor: Color(0xFFFCE4EC),
    ),
    DeityModel(
      id: 'saraswati',
      nameKn: 'ಸರಸ್ವತಿ',
      nameEn: 'Goddess Saraswati',
      localizedNames: {
        'kn': 'ಸರಸ್ವತಿ',
        'te': 'సరస్వతి',
        'hi': 'सरस्वती',
        'mr': 'सरस्वती',
        'ta': 'சரஸ்வதி',
        'ml': 'സരസ്വതി',
        'en': 'Goddess Saraswati',
      },
      imageAsset: 'assets/images/deities/saraswati.jpg',
      keywords: [
        'saraswati', 'saraswathi', 'sharada', 'sharadamba',
        'ಸರಸ್ವತಿ', 'ಶಾರದೆ', 'ಶಾರದಾಂಬ', 'ವಿದ್ಯಾ', 'सरस्वती'
      ],
      cardColor: Color(0xFFFFFDE7),
    ),

    // Row 3
    DeityModel(
      id: 'vishnu',
      nameKn: 'ವಿಷ್ಣು',
      nameEn: 'Lord Vishnu',
      localizedNames: {
        'kn': 'ವಿಷ್ಣು',
        'te': 'విష్ణువు',
        'hi': 'विष्णु',
        'mr': 'विष्णू',
        'ta': 'விஷ்ணு',
        'ml': 'വിഷ്ണു',
        'en': 'Lord Vishnu',
      },
      imageAsset: 'assets/images/deities/vishnu.jpg',
      keywords: [
        'vishnu', 'narayana', 'jagadish', 'madhava', 'keshava',
        'ವಿಷ್ಣು', 'ನಾರಾಯಣ', 'ಜಗದೀಶ', 'ಮಾಧವ', 'विष्णु', 'విష్ణు'
      ],
      cardColor: Color(0xFFE8EAF6),
    ),
    DeityModel(
      id: 'srinivasa',
      nameKn: 'ಶ್ರೀನಿವಾಸ',
      nameEn: 'Lord Srinivasa',
      localizedNames: {
        'kn': 'ಶ್ರೀನಿವಾಸ',
        'te': 'శ్రీనివాసుడు',
        'hi': 'श्रीनिवास',
        'mr': 'श्रीनिवास',
        'ta': 'சீனிவாசன்',
        'ml': 'ശ്രീനിവാസൻ',
        'en': 'Lord Srinivasa',
      },
      imageAsset: 'assets/images/pooja/venkateshwara.png',
      keywords: [
        'srinivasa', 'venkateshwara', 'venkateswara', 'balaji', 'tirupati', 'govinda',
        'ಶ್ರೀನಿವಾಸ', 'ವೆಂಕಟೇಶ್ವರ', 'ತಿರುಪತಿ', 'ಬಾಲಾಜಿ', 'ಗೋವಿಂದ', 'वेंकटेश्वर'
      ],
      cardColor: Color(0xFFEDE7F6),
    ),
    DeityModel(
      id: 'narasimha',
      nameKn: 'ನರಸಿಂಹ',
      nameEn: 'Lord Narasimha',
      localizedNames: {
        'kn': 'ನರಸಿಂಹ',
        'te': 'నరసింహ',
        'hi': 'नरसिंह',
        'mr': 'नरसिंह',
        'ta': 'நரசிம்மர்',
        'ml': 'നരസിംഹം',
        'en': 'Lord Narasimha',
      },
      imageAsset: 'assets/images/deities/narasimha.jpg',
      keywords: [
        'narasimha', 'nrsimha', 'lakshmi narasimha', 'prahlada',
        'ನರಸಿಂಹ', 'ಲಕ್ಷ್ಮೀ ನರಸಿಂಹ', 'नरसिंह'
      ],
      cardColor: Color(0xFFFFF3E0),
    ),

    // Row 4
    DeityModel(
      id: 'rama',
      nameKn: 'ಶ್ರೀರಾಮ',
      nameEn: 'Lord Sri Rama',
      localizedNames: {
        'kn': 'ಶ್ರೀರಾಮ',
        'te': 'శ్రీరాముడు',
        'hi': 'श्रीराम',
        'mr': 'श्रीराम',
        'ta': 'ஸ்ரீராமர்',
        'ml': 'ശ്രീരാമൻ',
        'en': 'Lord Sri Rama',
      },
      imageAsset: 'assets/images/deities/rama.jpg',
      keywords: [
        'rama', 'ramachandra', 'raghava', 'raghupati', 'sri rama', 'seetha',
        'ರಾಮ', 'ಶ್ರೀರಾಮ', 'ರಾಘವ', 'ರಾಮಚಂದ್ರ', 'राम', 'రాముడు'
      ],
      cardColor: Color(0xFFFFF8E1),
    ),
    DeityModel(
      id: 'krishna',
      nameKn: 'ಶ್ರೀಕೃಷ್ಣ',
      nameEn: 'Lord Sri Krishna',
      localizedNames: {
        'kn': 'ಶ್ರೀಕೃಷ್ಣ',
        'te': 'శ్రీకృష్ణుడు',
        'hi': 'श्रीकृष्ण',
        'mr': 'श्रीकृष्ण',
        'ta': 'ஸ்ரீகிருஷ்ணர்',
        'ml': 'ശ്രീകൃഷ്ണൻ',
        'en': 'Lord Sri Krishna',
      },
      imageAsset: 'assets/images/deities/krishna.jpg',
      keywords: [
        'krishna', 'achyutam', 'govinda', 'gopala', 'muralidhara', 'vasudeva',
        'ಕೃಷ್ಣ', 'ಶ್ರೀಕೃಷ್ಣ', 'ಗೋವಿಂದ', 'ಗೋಪಾಲ', 'ಅಚ್ಯುತ', 'कृष्ण'
      ],
      cardColor: Color(0xFFE1F5FE),
    ),
    DeityModel(
      id: 'hanuman',
      nameKn: 'ಆಂಜನೇಯ',
      nameEn: 'Lord Anjaneya',
      localizedNames: {
        'kn': 'ಆಂಜನೇಯ',
        'te': 'ఆంజనేయుడు',
        'hi': 'हनुमान',
        'mr': 'हनुमान',
        'ta': 'ஆஞ்சநேயர்',
        'ml': 'ആഞ്ജനേയൻ',
        'en': 'Lord Anjaneya',
      },
      imageAsset: 'assets/images/deities/hanuman.jpg',
      keywords: [
        'hanuman', 'anjaneya', 'maruti', 'bajrangbali', 'chalisa', 'sankatmochan',
        'ಆಂಜನೇಯ', 'ಹನುಮಾನ್', 'ಮಾರುತಿ', 'ಬಜರಂಗಬಲಿ', 'हनुमान'
      ],
      cardColor: Color(0xFFFFE0B2),
    ),

    // Row 5
    DeityModel(
      id: 'shiva',
      nameKn: 'ಈಶ್ವರ',
      nameEn: 'Lord Shiva',
      localizedNames: {
        'kn': 'ಈಶ್ವರ',
        'te': 'ఈశ్వరుడు',
        'hi': 'शिव / ईश्वर',
        'mr': 'शिव / ईश्वर',
        'ta': 'ஈஸ்வரன் / சிவன்',
        'ml': 'ഈശ്വരൻ / ശിവൻ',
        'en': 'Lord Shiva',
      },
      imageAsset: 'assets/images/deities/shiva.jpg',
      keywords: [
        'shiva', 'rudra', 'mahadeva', 'shankara', 'mrityunjaya', 'lingashtakam',
        'ಈಶ್ವರ', 'ಶಿವ', 'ಮಹಾದೇವ', 'ಶಂಕರ', 'ರುದ್ರ', 'शिव', 'శివుడు'
      ],
      cardColor: Color(0xFFE0F2F1),
    ),
    DeityModel(
      id: 'subrahmanya',
      nameKn: 'ಸುಬ್ರಹ್ಮಣ್ಯ',
      nameEn: 'Lord Subrahmanya',
      localizedNames: {
        'kn': 'ಸುಬ್ರಹ್ಮಣ್ಯ',
        'te': 'సుబ్రహ్మణ్యుడు',
        'hi': 'सुब्रह्मण्य',
        'mr': 'सुब्रह्मण्य',
        'ta': 'சுப்பிரமணியர்',
        'ml': 'സുബ്രഹ്മണ്യൻ',
        'en': 'Lord Subrahmanya',
      },
      imageAsset: 'assets/images/deities/subrahmanya.jpg',
      keywords: [
        'subrahmanya', 'muruga', 'kartikeya', 'skanda', 'shanmukha', 'saravanabhava',
        'ಸುಬ್ರಹ್ಮಣ್ಯ', 'ಮುರುಗ', 'ಕಾರ್ತಿಕೇಯ', 'ಸ್ಕಂದ', 'कार्तिकेय'
      ],
      cardColor: Color(0xFFFFF3E0),
    ),
    DeityModel(
      id: 'bhagavad_gita',
      nameKn: 'ಭಗವದ್ಗೀತೆ',
      nameEn: 'Bhagavad Gita',
      localizedNames: {
        'kn': 'ಭಗವದ್ಗೀತೆ',
        'te': 'భగవద్గీత',
        'hi': 'भगवद्गीता',
        'mr': 'भगवद्गीता',
        'ta': 'பகவத் கீதை',
        'ml': 'ഭഗവദ്ഗീത',
        'en': 'Bhagavad Gita',
      },
      imageAsset: 'assets/images/deities/bhagavad_gita.jpg',
      keywords: [
        'gita', 'bhagavad gita', 'geeta',
        'ಭಗವದ್ಗೀತೆ', 'ಗೀತೆ', 'ಗೀತಾ', 'गीता'
      ],
      cardColor: Color(0xFFFFFDE7),
    ),

    // Row 6
    DeityModel(
      id: 'raghavendra',
      nameKn: 'ರಾಘವೇಂದ್ರ',
      nameEn: 'Guru Raghavendra Swamy',
      localizedNames: {
        'kn': 'ರಾಘವೇಂದ್ರ',
        'te': 'రాఘవేంద్రుడు',
        'hi': 'राघवेन्द्र स्वामी',
        'mr': 'राघवेंद्र स्वामी',
        'ta': 'ராகவேந்திரர்',
        'ml': 'രാഘവേന്ദ്രൻ',
        'en': 'Guru Raghavendra',
      },
      imageAsset: 'assets/images/deities/raghavendra.jpg',
      keywords: [
        'raghavendra', 'rayaru', 'mantralaya', 'guru raghavendra',
        'ರಾಘವೇಂದ್ರ', 'ರಾಯರು', 'ಮಂತ್ರಾಲಯ', 'ಗುರು ರಾಘವೇಂದ್ರ'
      ],
      cardColor: Color(0xFFFFF8E1),
    ),
    DeityModel(
      id: 'ayyappa',
      nameKn: 'ಅಯ್ಯಪ್ಪ',
      nameEn: 'Lord Ayyappa',
      localizedNames: {
        'kn': 'ಅಯ್ಯಪ್ಪ',
        'te': 'అయ్యప్ప',
        'hi': 'अय्यप्पा',
        'mr': 'अय्यप्पा',
        'ta': 'ஐயப்பன்',
        'ml': 'അയ്യപ്പൻ',
        'en': 'Lord Ayyappa',
      },
      imageAsset: 'assets/images/deities/ayyappa.jpg',
      keywords: [
        'ayyappa', 'ayyappan', 'shabarimala', 'swamy sharanam', 'harivarasanam',
        'ಅಯ್ಯಪ್ಪ', 'ಶಬರಿಮಲೆ', 'ಸ್ವಾಮಿ ಶರಣಂ'
      ],
      cardColor: Color(0xFFFFECB3),
    ),
  ];
}
