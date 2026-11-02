import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/temple_theme.dart';
import '../../models/deity_model.dart';
import '../../models/song_model.dart';
import '../../repositories/song_repository.dart';
import '../../services/audio/audio_player_service.dart';
import '../../services/audio/offline_download_service.dart';
import '../../services/preferences/preferences_service.dart';
import '../../widgets/adaptive_button.dart';
import '../../widgets/deepam_loader.dart';
import '../../widgets/devotional_app_bar.dart';
import '../../widgets/devotional_card.dart';
import '../../widgets/empty_state_view.dart';
import '../player/full_player_screen.dart';
import '../requests/song_request_dialog.dart';
import '../search/search_screen.dart';
import 'song_details_screen.dart';

enum SongLibraryFilter { deities, all, favorites, downloads }

class SongLibraryScreen extends StatefulWidget {
  final String? initialCategory;
  final String? initialLanguage;

  const SongLibraryScreen({
    super.key,
    this.initialCategory,
    this.initialLanguage,
  });

  @override
  State<SongLibraryScreen> createState() => _SongLibraryScreenState();
}

class _SongLibraryScreenState extends State<SongLibraryScreen> {
  SongLibraryFilter _activeFilter = SongLibraryFilter.deities;
  DeityModel? _selectedDeity;
  String? _selectedLanguage;

  static String _libStr(String key, String lang) {
    const map = {
      'playAll': {
        'kn': 'ಎಲ್ಲವನ್ನೂ ಪ್ಲೇ ಮಾಡಿ',
        'te': 'అన్నీ ప్లే చేయండి',
        'hi': 'सभी चलाएं',
        'mr': 'सर्व प्ले करा',
        'ta': 'அனைத்தும் இயக்கு',
        'ml': 'എല്ലാം പ്ലേ ചെയ്യുക',
        'en': 'Play All',
      },
      'shuffle': {
        'kn': 'ಷಫಲ್',
        'te': 'షఫుల్',
        'hi': 'शफ़ल',
        'mr': 'शफल',
        'ta': 'கலக்கு',
        'ml': 'ഷഫിൾ',
        'en': 'Shuffle',
      },
      'deities': {
        'kn': 'ಸ್ತೋತ್ರಮಾಲಾ',
        'te': 'స్తోత్రమాల',
        'hi': 'स्तोत्रमाला',
        'mr': 'स्तोत्रमाळा',
        'ta': 'ஸ்தோத்திரமாலை',
        'ml': 'സ്തോത്രമാല',
        'en': 'Stotramala',
      },
      'allSongs': {
        'kn': 'ಎಲ್ಲಾ ಹಾಡುಗಳು',
        'te': 'అన్ని పాటలు',
        'hi': 'सभी भजन',
        'mr': 'सर्व गीते',
        'ta': 'அனைத்து பாடல்கள்',
        'ml': 'എല്ലാ ഗാനങ്ങളും',
        'en': 'All Songs',
      },
      'favorites': {
        'kn': 'ಮೆಚ್ಚಿನವು',
        'te': 'ఇష్టమైనవి',
        'hi': 'पसंदीदा',
        'mr': 'आवडते',
        'ta': 'விருப்பமானவை',
        'ml': 'പ്രിയപ്പെട്ടവ',
        'en': 'Favorites',
      },
      'downloads': {
        'kn': 'ಡೌನ್‌ಲೋಡ್‌ಗಳು',
        'te': 'డౌన్‌లోడ్‌లు',
        'hi': 'डाउनलोड्स',
        'mr': 'डाउनलोड्स',
        'ta': 'பதிவிறக்கங்கள்',
        'ml': 'ഡൗൺലോഡുകൾ',
        'en': 'Downloads',
      },
      'allDeities': {
        'kn': 'ಎಲ್ಲಾ ದೇವರುಗಳು',
        'te': 'అన్ని దేవతలు',
        'hi': 'सभी देवी-देवता',
        'mr': 'सर्व देवी-देवता',
        'ta': 'அனைத்து தெய்வங்கள்',
        'ml': 'എല്ലാ ദേവതകളും',
        'en': 'All Deities',
      },
      'tracksAvailable': {
        'kn': 'ಹಾಡುಗಳು ಲಭ್ಯವಿದೆ',
        'te': 'పాటలు అందుబాటులో ఉన్నాయి',
        'hi': 'भजन उपलब्ध हैं',
        'mr': 'गीते उपलब्ध आहेत',
        'ta': 'பாடல்கள் உள்ளன',
        'ml': 'ഗാനങ്ങൾ ലഭ്യമാണ്',
        'en': 'tracks available',
      },
      'favStotrams': {
        'kn': 'ಮೆಚ್ಚಿನ ಸ್ತೋತ್ರಗಳು',
        'te': 'ఇష్టమైన స్తోత్రాలు',
        'hi': 'पसंदीदा स्तोत्र',
        'mr': 'आवडती स्तोत्रे',
        'ta': 'விருப்பமான ஸ்தோத்திரங்கள்',
        'ml': 'പ്രിയപ്പെട്ട സ്തോത്രങ്ങൾ',
        'en': 'Favorite Stotrams',
      },
      'offlineLib': {
        'kn': 'ಆಫ್‌ಲೈನ್ ಗೀತೆಗಳು',
        'te': 'ఆఫ్‌లైన్ భక్తిగీతాలు',
        'hi': 'ऑफ़लाइन संग्रह',
        'mr': 'ऑफलाइन संग्रह',
        'ta': 'ஆஃப்லைன் பாடல்கள்',
        'ml': 'ഓഫ്‌ലൈൻ ഗാനങ്ങൾ',
        'en': 'Offline Library',
      },
      'divineChants': {
        'kn': 'ದಿವ್ಯ ಸ್ತೋತ್ರ ಸಂಗ್ರಹ',
        'te': 'దివ్య స్తోత్ర సంగ్రహం',
        'hi': 'दिव्य स्तोत्र संग्रह',
        'mr': 'दिव्य स्तोत्र संग्रह',
        'ta': 'தெய்வீக ஸ்தோத்திர சேகரிப்பு',
        'ml': 'ദിവ്യ സ്തോത്ര ശേഖരം',
        'en': 'Divine Chants Library',
      },
      'requestSong': {
        'kn': 'ಹಾಡನ್ನು ವಿನಂತಿಸಿ',
        'te': 'పాటను అభ్యర్థించండి',
        'hi': 'भजन का अनुरोध करें',
        'mr': 'गाण्याची विनंती करा',
        'ta': 'பாடல் கோரிக்கை',
        'ml': 'ഗാനം അഭ്യർത്ഥിക്കുക',
        'en': 'Request a Song',
      },
      'back': {
        'kn': 'ಹಿಂದಕ್ಕೆ',
        'te': 'వెనుకకు',
        'hi': 'पीछे',
        'mr': 'मागे',
        'ta': 'பின்செல்',
        'ml': 'തിരികെ',
        'en': 'Back',
      },
      'searchOrWishlist': {
        'kn': 'ಹುಡುಕಿ ಅಥವಾ ಇಚ್ಛೆ',
        'te': 'వెతకండి లేదా ఇష్టమైనవి',
        'hi': 'खोजें या पसंदीदा',
        'mr': 'शोधा किंवा आवडते',
        'ta': 'தேடு அல்லது விருப்பம்',
        'ml': 'തിരയുക അല്ലെങ്കിൽ ഇഷ്ടപ്പെട്ടവ',
        'en': 'Search or Wishlist',
      },
      'searchChants': {
        'kn': 'ಸ್ತೋತ್ರಗಳನ್ನು ಹುಡುಕಿ',
        'te': 'స్తోత్రాలను వెతకండి',
        'hi': 'स्तोत्र खोजें',
        'mr': 'स्तोत्रे शोधा',
        'ta': 'ஸ்தோத்திரங்களை தேடுங்கள்',
        'ml': 'സ്തോത്രങ്ങൾ തിരയുക',
        'en': 'Search Divine Chants',
      },
      'searchDesc': {
        'kn': 'ಶೀರ್ಷಿಕೆ, ದೇವರು ಅಥವಾ ಭಾಷೆಯ ಮೂಲಕ ಹುಡುಕಿ',
        'te': 'శీర్షిక, దేవత లేదా భాష ద్వారా వెతకండి',
        'hi': 'शीर्षक, देवता या भाषा के आधार पर खोजें',
        'mr': 'शीर्षक, दैवत किंवा भाषेनुसार शोधा',
        'ta': 'தலைப்பு, தெய்வம் அல்லது மொழி மூலம் தேடுங்கள்',
        'ml': 'ശീർഷകം, ദേവത അല്ലെങ്കിൽ ഭാഷ പ്രകാരം തിരയുക',
        'en': 'Find by title, deity or language',
      },
      'myWishlist': {
        'kn': 'ನನ್ನ ಮೆಚ್ಚಿನ ಸ್ತೋತ್ರಗಳು (ಇಚ್ಛೆ)',
        'te': 'నా ఇష్టమైన స్తోత్రాలు',
        'hi': 'मेरे पसंदीदा स्तोत्र',
        'mr': 'माझी आवडती स्तोत्रे',
        'ta': 'எனது விருப்பமான ஸ்தோத்திரங்கள்',
        'ml': 'എൻ്റെ പ്രിയപ്പെട്ട സ്തോത്രങ്ങൾ',
        'en': 'My Favorites (Wishlist)',
      },
      'myWishlistDesc': {
        'kn': 'ನೀವು ಉಳಿಸಿರುವ ಎಲ್ಲಾ ಗೀತೆಗಳು',
        'te': 'మీరు సేవ్ చేసిన అన్ని పాటలు',
        'hi': 'आपके सभी सहेजे गए भजन',
        'mr': 'तुम्ही सेव्ह केलेली सर्व भक्तीगीते',
        'ta': 'நீங்கள் சேமித்த அனைத்து பாடல்கள்',
        'ml': 'നിങ്ങൾ സംരക്ഷിച്ച എല്ലാ ഗാനങ്ങളും',
        'en': 'All your saved devotional chants',
      },
      'viewAllSongs': {
        'kn': 'ಎಲ್ಲಾ ಹಾಡುಗಳನ್ನು ವೀಕ್ಷಿಸಿ',
        'te': 'అన్ని పాటలను చూడండి',
        'hi': 'सभी भजन देखें',
        'mr': 'सर्व गीते पहा',
        'ta': 'அனைத்து பாடல்களையும் காண்க',
        'ml': 'എല്ലാ ഗാനങ്ങളും കാണുക',
        'en': 'View All Songs',
      },
      'viewAllSongsDesc': {
        'kn': 'ಸಂಪೂರ್ಣ ಸ್ತೋತ್ರಮಾಲಾ ಪಟ್ಟಿ',
        'te': 'పూర్తి స్తోత్రమాల జాబితా',
        'hi': 'पूरी स्तोत्रमाला सूची',
        'mr': 'संपूर्ण स्तोत्रमाला यादी',
        'ta': 'முழு ஸ்தோத்திரமாலை பட்டியல்',
        'ml': 'സമ്പൂർണ്ണ സ്തോത്രമാലാ പട്ടിക',
        'en': 'Full devotional tracklist',
      },
      'noDownloads': {
        'kn': 'ಯಾವುದೇ ಡೌನ್‌ಲೋಡ್ ಇಲ್ಲ',
        'te': 'డౌన్‌లోడ్‌లు లేవు',
        'hi': 'कोई डाउनलोड नहीं',
        'mr': 'डाउनलोड्स नाहीत',
        'ta': 'பதிவிறக்கங்கள் இல்லை',
        'ml': 'ഡൗൺലോഡുകൾ ഇല്ല',
        'en': 'No Downloads Yet',
      },
      'noDownloadsSub': {
        'kn': 'ಇಂಟರ್ನೆಟ್ ಇಲ್ಲದೆ ಕೇಳಲು ನಿಮ್ಮ ನೆಚ್ಚಿನ ಸ್ತೋತ್ರಗಳನ್ನು ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ.',
        'te': 'ఇంటర్నెట్ లేకుండా వినడానికి మీ ఇష్టమైన పాటలను డౌన్‌లోడ్ చేయండి.',
        'hi': 'बिना इंटरनेट सुनने के लिए अपने पसंदीदा भजनों को डाउनलोड करें।',
        'mr': 'इंटरनेटशिवाय ऐकण्यासाठी आपली आवडती गीते डाउनलोड करा.',
        'ta': 'இணையம் இல்லாமல் கேட்க உங்கள் விருப்பமான பாடல்களை பதிவிறக்கவும்.',
        'ml': 'ഇൻ്റർനെറ്റ് ഇല്ലാതെ കേൾക്കാൻ നിങ്ങളുടെ പ്രിയപ്പെട്ട ഗാനങ്ങൾ ഡൗൺലോഡ് ചെയ്യുക.',
        'en': 'Download your favorite devotional chants and sahasranamas to listen offline anytime.',
      },
      'noFavorites': {
        'kn': 'ಯಾವುದೇ ಮೆಚ್ಚಿನ ಗೀತೆಗಳಿಲ್ಲ',
        'te': 'ఇష్టమైన పాటలు లేవు',
        'hi': 'कोई पसंदीदा भजन नहीं',
        'mr': 'कोणतीही आवडती गीते नाहीत',
        'ta': 'விருப்பமான பாடல்கள் இல்லை',
        'ml': 'പ്രിയപ്പെട്ട ഗാനങ്ങൾ ഇല്ല',
        'en': 'No Favorites Yet',
      },
      'noFavoritesSub': {
        'kn': 'ಸ್ತೋತ್ರಗಳನ್ನು ಉಳಿಸಲು ಹೃದಯ ಐಕಾನ್ ಟ್ಯಾಪ್ ಮಾಡಿ.',
        'te': 'పాటలను సేవ్ చేయడానికి గుండె గుర్తును తాకండి.',
        'hi': 'भजन सहेजने के लिए दिल के आइकन पर टैप करें।',
        'mr': 'गीते सेव्ह करण्यासाठी हृदयाच्या चिन्हावर दाबा.',
        'ta': 'பாடல்களைச் சேமிக்க இதய ஐகானைத் தட்டவும்.',
        'ml': 'ഗാനങ്ങൾ സംരക്ഷിക്കാൻ ഹൃദയ ചിഹ്നത്തിൽ സ്പർശിക്കുക.',
        'en': 'Tap the heart icon on any stotram to save it to your favorites.',
      },
      'comingSoonDeity': {
        'kn': 'ಈ ದೇವರಿಗೆ ಸಂಬಂಧಿಸಿದ ಗೀತೆಗಳನ್ನು ಶೀಘ್ರದಲ್ಲೇ ಅಪ್‌ಲೋಡ್ ಮಾಡಲಾಗುವುದು.',
        'te': 'ఈ దేవతకు సంబంధించిన పాటలు త్వరలోనే జోడించబడతాయి.',
        'hi': 'इस देवता से संबंधित भजन जल्द ही उपलब्ध होंगे।',
        'mr': 'या दैवताशी संबंधित गीते लवकरच उपलब्ध होतील.',
        'ta': 'இந்த தெய்வத்திற்கான பாடல்கள் விரைவில் சேர்க்கப்படும்.',
        'ml': 'ഈ ദേവതയുടെ ഗാനങ്ങൾ ഉടൻ ലഭ്യമാകും.',
        'en': 'Chants for this deity are being curated and will be available soon.',
      },
      'backToGrid': {
        'kn': 'ಎಲ್ಲಾ ದೇವರುಗಳನ್ನು ವೀಕ್ಷಿಸಿ',
        'te': 'అన్ని దేవతల జాబితాకు వెళ్లండి',
        'hi': 'सभी देवी-देवता देखें',
        'mr': 'सर्व देवी-देवता पहा',
        'ta': 'அனைத்து தெய்வங்களையும் காண்க',
        'ml': 'എല്ലാ ദേവതകളെയും കാണുക',
        'en': 'Back to Deities Grid',
      },
    };
    return map[key]?[lang] ?? map[key]?['kn'] ?? map[key]?['en'] ?? key;
  }

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.initialLanguage;
  }

  void _showSearchOrWishlistModal(BuildContext context, String currentLang) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  _libStr('searchOrWishlist', currentLang),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.maroonPrimary),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6B48D6).withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.search_rounded, color: Color(0xFF6B48D6)),
                  ),
                  title: Text(
                    _libStr('searchChants', currentLang),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(_libStr('searchDesc', currentLang)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SearchScreen()),
                    );
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite_rounded, color: Colors.red),
                  ),
                  title: Text(
                    _libStr('myWishlist', currentLang),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(_libStr('myWishlistDesc', currentLang)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _activeFilter = SongLibraryFilter.favorites;
                      _selectedDeity = null;
                    });
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.all_inclusive_rounded, color: Colors.amber),
                  ),
                  title: Text(
                    _libStr('viewAllSongs', currentLang),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(_libStr('viewAllSongsDesc', currentLang)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _activeFilter = SongLibraryFilter.all;
                      _selectedDeity = null;
                    });
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final songRepo = context.watch<SongRepository>();
    final player = context.watch<AudioPlayerService>();
    final prefs = context.watch<PreferencesService>();
    final downloadService = context.watch<OfflineDownloadService>();
    final currentLang = prefs.getSelectedLanguage();
    final templeTheme = TempleTheme.fromId(prefs.getTempleThemeId());

    final downloadedSongsList = downloadService.downloadedSongs.values.toList();
    final favoriteSongsList = songRepo.getFavoriteSongs();

    List<SongModel> displayedSongs;
    switch (_activeFilter) {
      case SongLibraryFilter.deities:
        if (_selectedDeity != null) {
          displayedSongs = _selectedDeity!.filterSongs(songRepo.allSongs);
        } else {
          displayedSongs = songRepo.allSongs;
        }
        break;
      case SongLibraryFilter.favorites:
        displayedSongs = favoriteSongsList;
        break;
      case SongLibraryFilter.downloads:
        displayedSongs = downloadedSongsList;
        break;
      case SongLibraryFilter.all:
        displayedSongs = songRepo.allSongs;
        break;
    }

    if (_selectedLanguage != null && _selectedLanguage!.isNotEmpty) {
      displayedSongs = displayedSongs.where((s) => s.language == _selectedLanguage).toList();
    }

    final playAllLabel = _libStr('playAll', currentLang);
    final shuffleLabel = _libStr('shuffle', currentLang);
    final deitiesLabel = _libStr('deities', currentLang);
    final allSongsLabel = _libStr('allSongs', currentLang);
    final favoritesLabel = _libStr('favorites', currentLang);
    final downloadsLabel = _libStr('downloads', currentLang);

    final filterPills = [
      {
        'type': SongLibraryFilter.deities,
        'name': deitiesLabel,
        'icon': Icons.temple_hindu_rounded,
        'count': DeityModel.defaultDeities.length - 1, // minus search tile
      },
      {
        'type': SongLibraryFilter.all,
        'name': allSongsLabel,
        'icon': Icons.library_music_rounded,
        'count': songRepo.allSongs.length,
      },
      {
        'type': SongLibraryFilter.favorites,
        'name': favoritesLabel,
        'icon': Icons.favorite_rounded,
        'count': favoriteSongsList.length,
      },
      {
        'type': SongLibraryFilter.downloads,
        'name': downloadsLabel,
        'icon': Icons.cloud_download_rounded,
        'count': downloadedSongsList.length,
      },
    ];

    String appBarTitle;
    if (_activeFilter == SongLibraryFilter.deities) {
      if (_selectedDeity != null) {
        appBarTitle = _selectedDeity!.getName(currentLang);
      } else {
        appBarTitle = deitiesLabel;
      }
    } else {
      switch (_activeFilter) {
        case SongLibraryFilter.favorites:
          appBarTitle = favoritesLabel;
          break;
        case SongLibraryFilter.downloads:
          appBarTitle = downloadsLabel;
          break;
        case SongLibraryFilter.all:
          appBarTitle = allSongsLabel;
          break;
        default:
          appBarTitle = deitiesLabel;
      }
    }

    String bannerTitle;
    if (_activeFilter == SongLibraryFilter.deities && _selectedDeity != null) {
      bannerTitle = (currentLang == 'en')
          ? '${_selectedDeity!.getName(currentLang)} Chants'
          : 'ಶ್ರೀ ${_selectedDeity!.getName(currentLang)}';
    } else {
      switch (_activeFilter) {
        case SongLibraryFilter.favorites:
          bannerTitle = _libStr('favStotrams', currentLang);
          break;
        case SongLibraryFilter.downloads:
          bannerTitle = _libStr('offlineLib', currentLang);
          break;
        default:
          bannerTitle = _libStr('divineChants', currentLang);
      }
    }

    return PopScope(
      canPop: _activeFilter != SongLibraryFilter.deities || _selectedDeity == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectedDeity != null) {
          setState(() {
            _selectedDeity = null;
          });
        }
      },
      child: Scaffold(
        backgroundColor: templeTheme.backgroundColor,
        appBar: DevotionalAppBar(
          title: appBarTitle,
          showLogo: false,
          leading: (_activeFilter == SongLibraryFilter.deities && _selectedDeity != null)
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  tooltip: _libStr('back', currentLang),
                  onPressed: () {
                    setState(() {
                      _selectedDeity = null;
                    });
                  },
                )
              : null,
          actions: [
            IconButton(
              icon: const Icon(Icons.search_rounded),
              tooltip: context.tr('navSearch'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                );
              },
            ),
            if (displayedSongs.isNotEmpty &&
                (_activeFilter != SongLibraryFilter.deities || _selectedDeity != null))
              IconButton(
                icon: Icon(Icons.play_circle_fill_rounded, color: templeTheme.accentGold, size: 28),
                tooltip: playAllLabel,
                onPressed: () {
                  player.playAll(displayedSongs, shuffle: false);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FullPlayerScreen()),
                  );
                },
              ),
          ],
        ),
        body: Column(
          children: [
            // Filter Pills Row (Deities / All Songs / Favorites / Downloads)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: filterPills.map((pill) {
                  final pillType = pill['type'] as SongLibraryFilter;
                  final pillName = pill['name'] as String;
                  final pillIcon = pill['icon'] as IconData;
                  final pillCount = pill['count'] as int;
                  final isSelected = _activeFilter == pillType;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _activeFilter = pillType;
                          _selectedDeity = null;
                        });
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: isSelected ? templeTheme.primaryColor : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? templeTheme.primaryColor : templeTheme.borderColor,
                            width: 1.2,
                          ),
                          boxShadow: [
                            if (isSelected)
                              BoxShadow(
                                color: templeTheme.primaryColor.withOpacity(0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              )
                            else
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 3,
                                offset: const Offset(0, 1),
                              ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              pillIcon,
                              size: 15,
                              color: isSelected ? Colors.white : templeTheme.primaryColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              pillCount > 0 ? '$pillName ($pillCount)' : pillName,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                color: isSelected ? Colors.white : AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // When viewing a specific Deity or Filtered songs list, show the action bar
            if (_activeFilter != SongLibraryFilter.deities || _selectedDeity != null) ...[
              // Breadcrumb bar for Deity selection
              if (_selectedDeity != null)
                Container(
                  margin: const EdgeInsets.fromLTRB(14, 0, 14, 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: templeTheme.primaryColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: templeTheme.primaryColor.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedDeity = null;
                          });
                        },
                        child: Row(
                          children: [
                            Icon(Icons.arrow_back_rounded, size: 16, color: templeTheme.primaryColor),
                            const SizedBox(width: 4),
                            Text(
                              _libStr('allDeities', currentLang),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: templeTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('•', style: TextStyle(color: templeTheme.primaryColor)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _selectedDeity!.getName(currentLang),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: templeTheme.primaryColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

              // Prominent Play All & Shuffle Action Bar
              if (displayedSongs.isNotEmpty)
                Container(
                  margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white,
                        templeTheme.primaryColor.withOpacity(0.04),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: templeTheme.borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: templeTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Icon(
                            _activeFilter == SongLibraryFilter.downloads
                                ? Icons.download_done_rounded
                                : (_activeFilter == SongLibraryFilter.favorites
                                    ? Icons.favorite_rounded
                                    : Icons.library_music_rounded),
                            color: templeTheme.primaryColor,
                            size: 19,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bannerTitle,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: templeTheme.primaryColor,
                              ),
                            ),
                            Text(
                              '${displayedSongs.length} ${_libStr('tracksAvailable', currentLang)}',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF5A4438), fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Shuffle Button
                      AdaptiveButton.icon(
                        onPressed: () {
                          player.playAll(displayedSongs, shuffle: true);
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const FullPlayerScreen()),
                          );
                        },
                        icon: const Icon(Icons.shuffle_rounded, size: 15),
                        label: Text(shuffleLabel, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                        variant: AdaptiveButtonVariant.secondary,
                        color: templeTheme.primaryColor,
                        height: 34,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      const SizedBox(width: 5),

                      // Play All Button
                      AdaptiveButton.icon(
                        onPressed: () {
                          player.playAll(displayedSongs, shuffle: false);
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const FullPlayerScreen()),
                          );
                        },
                        icon: const Icon(Icons.play_arrow_rounded, size: 17),
                        label: Text(playAllLabel, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                        variant: AdaptiveButtonVariant.primary,
                        color: templeTheme.primaryColor,
                        height: 34,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ],
                  ),
                ),
            ],

            Divider(height: 1, color: templeTheme.borderColor),

            // Content Area: Either Deity 3-Column Grid OR Song List
            Expanded(
              child: songRepo.isLoading
                  ? const Center(
                      child: DeepamLoader(
                        size: 90,
                        message: 'Loading Divine Melodies...',
                        subtitle: 'ॐ ನಮೋ ನಾರಾಯಣಾಯ',
                      ),
                    )
                  : (_activeFilter == SongLibraryFilter.deities && _selectedDeity == null)
                      ? _buildDeityGrid(
                          context: context,
                          allSongs: songRepo.allSongs,
                          currentLang: currentLang,
                          templeTheme: templeTheme,
                        )
                      : displayedSongs.isEmpty
                          ? _buildEmptyState(
                              currentLang: currentLang,
                              filter: _activeFilter,
                              deity: _selectedDeity,
                            )
                          : ListView.builder(
                              itemCount: displayedSongs.length,
                              padding: const EdgeInsets.fromLTRB(0, 8, 0, 150),
                              physics: const BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                final song = displayedSongs[index];
                                return DevotionalCard(
                                  song: song,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => SongDetailsScreen(song: song),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3-Column Deity Grid directly matching the user's reference photograph
  Widget _buildDeityGrid({
    required BuildContext context,
    required List<SongModel> allSongs,
    required String currentLang,
    required TempleTheme templeTheme,
  }) {
    final deities = DeityModel.defaultDeities;

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 120),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 6,
        mainAxisSpacing: 8,
        childAspectRatio: 0.84,
      ),
      itemCount: deities.length,
      itemBuilder: (context, index) {
        final deity = deities[index];
        final songCount = deity.isSearchTile ? 0 : deity.filterSongs(allSongs).length;

        return _buildDeityTile(
          context: context,
          deity: deity,
          songCount: songCount,
          currentLang: currentLang,
          templeTheme: templeTheme,
          onTap: () {
            if (deity.isSearchTile) {
              _showSearchOrWishlistModal(context, currentLang);
            } else {
              setState(() {
                _selectedDeity = deity;
              });
            }
          },
        );
      },
    );
  }

  Widget _buildDeityTile({
    required BuildContext context,
    required DeityModel deity,
    required int songCount,
    required String currentLang,
    required TempleTheme templeTheme,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: deity.isSearchTile
                ? const Color(0xFF6B48D6)
                : const Color(0xFF1E3A8A).withOpacity(0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Tile Artwork Background
              if (deity.isSearchTile)
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF5B39A8), Color(0xFF7551C8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            size: 46,
                            color: Colors.white,
                          ),
                          Positioned(
                            right: -6,
                            bottom: -4,
                            child: Icon(
                              Icons.auto_awesome,
                              size: 18,
                              color: Colors.cyanAccent.shade100,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Image.asset(
                  deity.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: deity.cardColor,
                    child: Center(
                      child: Icon(
                        Icons.temple_hindu_rounded,
                        size: 34,
                        color: Colors.brown.shade400,
                      ),
                    ),
                  ),
                ),

              // Gradient vignette at bottom behind white pill badge
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 48,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.55),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),

              // White pill badge with localized deity name
              Positioned(
                bottom: 6,
                left: 5,
                right: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.97),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 4,
                        offset: Offset(0, 1.5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      deity.getName(currentLang),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1A1A),
                        letterSpacing: 0.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),

              // Subtle track count chip at top-right if chants exist
              if (songCount > 0)
                Positioned(
                  top: 5,
                  right: 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withOpacity(0.4), width: 0.6),
                    ),
                    child: Text(
                      '$songCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required String currentLang,
    required SongLibraryFilter filter,
    DeityModel? deity,
  }) {
    if (deity != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 90,
                  height: 90,
                  child: Image.asset(
                    deity.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.temple_hindu_rounded,
                      size: 60,
                      color: AppColors.maroonPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                (currentLang == 'en')
                    ? '${deity.getName(currentLang)} Chants'
                    : 'ಶ್ರೀ ${deity.getName(currentLang)}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 8),
              Text(
                _libStr('comingSoonDeity', currentLang),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
              AdaptiveButton.icon(
                onPressed: () {
                  SongRequestDialog.show(context);
                },
                icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                label: Text(
                  _libStr('requestSong', currentLang),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                variant: AdaptiveButtonVariant.primary,
                color: AppColors.maroonPrimary,
                height: 42,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedDeity = null;
                  });
                },
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: Text(_libStr('backToGrid', currentLang)),
              ),
            ],
          ),
        ),
      );
    }

    if (filter == SongLibraryFilter.downloads) {
      return EmptyStateView(
        title: _libStr('noDownloads', currentLang),
        subtitle: _libStr('noDownloadsSub', currentLang),
        icon: Icons.cloud_download_outlined,
      );
    }

    if (filter == SongLibraryFilter.favorites) {
      return EmptyStateView(
        title: _libStr('noFavorites', currentLang),
        subtitle: _libStr('noFavoritesSub', currentLang),
        icon: Icons.favorite_border_rounded,
      );
    }

    return EmptyStateView(
      title: context.tr('noSearchResults'),
      subtitle: context.tr('noFavoritesSubtitle'),
      icon: Icons.music_off_outlined,
    );
  }
}
