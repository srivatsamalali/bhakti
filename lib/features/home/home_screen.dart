import 'dart:convert';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../repositories/song_repository.dart';
import '../../services/audio/audio_player_service.dart';
import '../../services/panchanga/panchanga_service.dart';
import '../../services/preferences/preferences_service.dart';
import '../../services/widgets/home_widget_service.dart';
import '../../services/wisdom/daily_gita_service.dart';
import '../ai/bhakti_ai_screen.dart';
import '../language/language_selection_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../songs/song_details_screen.dart';
import '../../widgets/divine_music_visualizer.dart';
import '../../widgets/shimmer_song_tile.dart';
import '../../widgets/sacred_filigree_border.dart';
import 'widgets/celestial_sky_backdrop.dart';
import 'widgets/daily_panchanga_card.dart';
import 'widgets/daily_shloka_card.dart';
import 'widgets/nitya_vidhi_card.dart';
import 'widgets/sarala_darshana_view.dart';
import 'widgets/srimad_bhagavatha_section.dart';
import '../../core/theme/temple_theme.dart';
import '../pooja/sacred_temple_map_screen.dart';
import '../premium/bhakti_premium_screen.dart';
import 'package:flutter/services.dart';
import '../../services/premium/premium_service.dart';
import '../../services/wisdom/special_day_intelligence_service.dart';
import 'widgets/special_day_modal_dialog.dart';
import '../japa/japa_mala_screen.dart';
import '../sankalpa/sankalpa_screen.dart';
import '../sankalpa/sankalpa_service.dart';
import '../../core/localization/devotional_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _checkedSpecialDay = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncDailyWidgetEssentials();
      _checkAndShowSpecialDayModal();
    });
  }

  Future<void> _syncDailyWidgetEssentials() async {
    try {
      final prefs = context.read<PreferencesService>();
      final lang = prefs.getSelectedLanguage();
      final panchanga = context.read<PanchangaService>().getTodayPanchanga(lang);
      final gita = DailyBhagavadGitaService.getTodayGitaShloka();
      final activeSankalpa = context.read<SankalpaService>().activeSankalpa;
      await HomeWidgetService.syncDailyEssentials(
        tithi: panchanga.tithi,
        nakshatra: panchanga.nakshatra,
        rahuKalam: panchanga.rahuKalam,
        gitaLine: gita.getMeaning(lang),
        sankalpaProgress: activeSankalpa != null
            ? '${activeSankalpa.completedDays}/${activeSankalpa.targetDays}'
            : null,
      );
    } catch (_) {}
  }

  Future<void> _checkAndShowSpecialDayModal() async {
    if (_checkedSpecialDay || !mounted) return;
    _checkedSpecialDay = true;

    try {
      final prefs = context.read<PreferencesService>();
      final currentLang = prefs.getSelectedLanguage();

      // Dynamically extract day's sacred significance on-device
      final specialDay = await SpecialDayIntelligenceService.getTodaySpecialDay(currentLang);
      if (mounted) {
        await SpecialDayModalDialog.show(context, specialDay, currentLang);
      }
    } catch (_) {
      // Graceful fallback: Never block app startup
    }
  }

  Widget _buildSongImage(String imageUrl, {double size = 56, double radius = 14}) {
    Widget fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.heroMaroonGradient,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: const Center(
        child: Icon(Icons.wb_sunny, color: AppColors.goldLight, size: 28),
      ),
    );

    if (imageUrl.trim().isEmpty) return fallback;

    Widget imageWidget;
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',').last;
        final bytes = base64Decode(base64String);
        imageWidget = Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback,
        );
      } catch (_) {
        imageWidget = fallback;
      }
    } else if (imageUrl.startsWith('blob:')) {
      imageWidget = Image.network(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else if (imageUrl.startsWith('http')) {
      imageWidget = CachedNetworkImage(
        imageUrl: imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          width: size,
          height: size,
          color: const Color(0xFFF0EBE1),
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.maroonPrimary),
            ),
          ),
        ),
        errorWidget: (_, __, ___) => fallback,
      );
    } else if (imageUrl.startsWith('assets/')) {
      imageWidget = Image.asset(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else if (!kIsWeb) {
      try {
        final file = File(imageUrl);
        imageWidget = Image.file(
          file,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback,
        );
      } catch (_) {
        imageWidget = fallback;
      }
    } else {
      imageWidget = fallback;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: imageWidget,
    );
  }

  static String _homeStr(String key, String lang) {
    const map = {
      'featuredStotrams': {
        'kn': 'ಮುಖ್ಯ ಸ್ತೋತ್ರಗಳು',
        'te': 'ముఖ్యమైన స్తోత్రాలు',
        'hi': 'विशेष स्तोत्र',
        'mr': 'विशेष स्तोत्रे',
        'ta': 'சிறப்பு ஸ்தோத்திரங்கள்',
        'ml': 'പ്രധാന സ്തോത്രങ്ങൾ',
        'en': 'Featured Stotrams',
      },
      'sacredStotrams': {
        'kn': 'ಪವಿತ್ರ ಸ್ತೋತ್ರಗಳು',
        'te': 'పవిత్ర స్తోత్రాలు',
        'hi': 'पवित्र स्तोत्र',
        'mr': 'पवित्र स्तोत्रे',
        'ta': 'புனித ஸ்தோத்திரங்கள்',
        'ml': 'പവിത്ര സ്തോത്രങ്ങൾ',
        'en': 'Sacred Stotrams',
      },
      'sacredStotramsSub': {
        'kn': 'ಉತ್ತಮ ಗುಣಮಟ್ಟದ ನಿರಂತರ ದೈವಿಕ ಪಠಣ',
        'te': 'స్పష్టమైన శబ్దంతో నిరంతర దివ్య పఠనం',
        'hi': 'उच्च ध्वनि गुणवत्ता के साथ निरंतर दिव्य जप',
        'mr': 'उत्कृष्ट ऑडिओ स्पष्टतेसह अखंड नामस्मरण',
        'ta': 'தெளிவான ஒலியுடன் தொடர் பக்தி பாராயணம்',
        'ml': 'ഉയർന്ന വ്യക്തതയോടെയുള്ള നിരന്തര നാಮജപം',
        'en': 'Continuous divine chanting with high audio clarity',
      },
      'playAll': {
        'kn': 'ಎಲ್ಲಾ ಪ್ಲೇ ಮಾಡಿ',
        'te': 'అన్నీ ప్లే చేయండి',
        'hi': 'सभी चलाएं',
        'mr': 'सर्व प्ले करा',
        'ta': 'அனைத்தும் இயக்கு',
        'ml': 'എല്ലാം പ്ലേ ചെയ്യുക',
        'en': 'Play all',
      },
      'noSongs': {
        'kn': 'ಇನ್ನೂ ಯಾವುದೇ ಹಾಡುಗಳು ಲಭ್ಯವಿಲ್ಲ',
        'te': 'ఇంకా పాటలు అందుబాటులో లేవు',
        'hi': 'अभी कोई भजन उपलब्ध नहीं है',
        'mr': 'अद्याप कोणतीही गीते उपलब्ध नाहीत',
        'ta': 'இன்னும் பாடல்கள் கிடைக்கவில்லை',
        'ml': 'ഗാനങ്ങൾ ലഭ്യമായിട്ടില്ല',
        'en': 'No Songs Available Yet',
      },
      'noSongsSub': {
        'kn': 'ಹಾಡುಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಕೆಳಕ್ಕೆ ಎಳೆಯಿರಿ.',
        'te': 'పాటలను లోడ్ చేయడానికి క్రిందికి లాగండి.',
        'hi': 'भजन लोड करने के लिए नीचे खींचें।',
        'mr': 'भक्तीगीते लोड करण्यासाठी खाली ओढा.',
        'ta': 'பாடல்களைப் புதுப்பிக்க கீழே இழுக்கவும்.',
        'ml': 'ഗാനങ്ങൾക്കായി താഴേക്ക് വലിക്കുക.',
        'en': 'Pull down to refresh and load divine stotras.',
      },
    };
    return map[key]?[lang] ?? map[key]?['kn'] ?? map[key]?['en'] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final songRepo = context.watch<SongRepository>();
    final prefs = context.watch<PreferencesService>();
    final player = context.watch<AudioPlayerService>();
    final currentLang = prefs.getSelectedLanguage();

    final allSongs = songRepo.allSongs;
    final displayedSongs = allSongs;

    final templeTheme = TempleTheme.fromId(prefs.getTempleThemeId());
    final panchangaService = context.watch<PanchangaService>();
    final regionalNow = panchangaService.getRegionalNow();
    final todayPanchanga = panchangaService.getTodayPanchanga(currentLang);
    final eclipseInfo = panchangaService.getEclipseInfoForDate(regionalNow, currentLang);
    final skyState = CelestialSkyState.resolve(
      now: regionalNow,
      panchanga: todayPanchanga,
      lang: currentLang,
      eclipseInfo: eclipseInfo,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: skyState.isDarkTopSky ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            // Full-screen flowing celestial gradient + Sun, Moon, Stars, Sunrise, Sunset & Eclipse effects
            Positioned.fill(
              child: CelestialSkyBackdrop(skyState: skyState),
            ),
            SafeArea(
              bottom: false,
              child: RefreshIndicator(
                color: templeTheme.primaryColor,
                backgroundColor: Colors.white,
                onRefresh: () async {
                  await songRepo.loadSongs();
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  slivers: [
                    // --- Top Header Over Full-Screen Living Sky ---
                    SliverToBoxAdapter(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isDesktop = constraints.maxWidth >= 700;
                          final isCompact = constraints.maxWidth < 420;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                                child: Row(
                        children: [
                          // Show logo and title only on mobile when left sidebar is absent
                          if (!isDesktop) ...[
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: templeTheme.primaryColor.withOpacity(0.12),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'images/logo.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Image.asset(
                                    'assets/images/logo.png',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: templeTheme.primaryColor,
                                      child: Icon(Icons.wb_sunny, color: templeTheme.accentGold, size: 18),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'BHAKTI',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: skyState.isDarkTopSky
                                    ? const Color(0xFFFFE082)
                                    : templeTheme.primaryColor,
                                letterSpacing: 1.1,
                                shadows: skyState.isDarkTopSky
                                    ? [const Shadow(color: Colors.black38, blurRadius: 4)]
                                    : null,
                              ),
                            ),
                            const Spacer(),
                          ] else ...[
                            // Desktop: Spacious Clean Search Field
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                                  );
                                },
                                borderRadius: BorderRadius.circular(24),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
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
                                      Icon(Icons.search_rounded, color: templeTheme.primaryColor, size: 20),
                                      const SizedBox(width: 10),
                                      Text(
                                        context.tr('searchPlaceholder'),
                                        style: const TextStyle(color: Color(0xFF7A685D), fontSize: 13.5, fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                          ],

                          // VIP Gold Ad-Free / Premium Pill
                          if (PremiumService.isFeatureEnabled)
                            Consumer<PremiumService>(
                              builder: (context, premium, _) {
                                final isPrem = premium.isPremium;
                                return InkWell(
                                  onTap: () => BhaktiPremiumScreen.show(context),
                                  borderRadius: BorderRadius.circular(17),
                                  child: Container(
                                    height: 34,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    margin: const EdgeInsets.only(right: 6),
                                    decoration: BoxDecoration(
                                      gradient: isPrem
                                          ? const LinearGradient(colors: [Color(0xFF2E1500), Color(0xFF150A00)])
                                          : const LinearGradient(colors: [Color(0xFFFFF9E8), Color(0xFFFFF0D0)]),
                                      borderRadius: BorderRadius.circular(17),
                                      border: Border.all(color: const Color(0xFFE0B850), width: 1.2),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.goldPrimary.withOpacity(0.14),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.diamond_rounded, color: Color(0xFFC89010), size: 14),
                                        if (!isCompact || isDesktop) ...[
                                          const SizedBox(width: 3),
                                          Text(
                                            isPrem ? 'VIP' : 'PRO',
                                            style: const TextStyle(
                                              color: Color(0xFF8A5500),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                          // Ask Bhakti AI Harmonized Pill
                          InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const BhaktiAiScreen()),
                              );
                            },
                            borderRadius: BorderRadius.circular(17),
                            child: Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(horizontal: 9),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFDF8),
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(color: const Color(0xFFE8D7B8), width: 1.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFD4AF37).withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: SweepGradient(
                                        colors: [
                                          Color(0xFFFF4070),
                                          Color(0xFFFFB300),
                                          Color(0xFF00E5FF),
                                          Color(0xFF7C4DFF),
                                          Color(0xFFFF4070),
                                        ],
                                      ),
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.auto_awesome, color: Colors.white, size: 10),
                                    ),
                                  ),
                                  if (!isCompact || isDesktop) ...[
                                    const SizedBox(width: 4),
                                    Text(
                                      'AI',
                                      style: TextStyle(
                                        color: templeTheme.primaryColor,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Search Icon Button
                          InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const SearchScreen()),
                              );
                            },
                            borderRadius: BorderRadius.circular(17),
                            child: Container(
                              height: 34,
                              width: 34,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFDF8),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFE8D7B8), width: 1.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFD4AF37).withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Icon(Icons.search_rounded, color: templeTheme.primaryColor, size: 18),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Language Switcher Pill
                          InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const LanguageSelectionScreen()),
                              );
                            },
                            borderRadius: BorderRadius.circular(17),
                            child: Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(horizontal: 9),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFDF8),
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(color: const Color(0xFFE8D7B8), width: 1.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFD4AF37).withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.language_rounded, size: 15, color: templeTheme.primaryColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    currentLang.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: templeTheme.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Sacred Temple Map & Yatra Button
                          Tooltip(
                            message: 'Sacred Temple Map & Yatra',
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const SacredTempleMapScreen()),
                                );
                              },
                              borderRadius: BorderRadius.circular(17),
                              child: Container(
                                height: 34,
                                padding: const EdgeInsets.symmetric(horizontal: 9),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFDF8),
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(color: const Color(0xFFE8D7B8), width: 1.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFD4AF37).withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.public_rounded, size: 15, color: templeTheme.primaryColor),
                                    const SizedBox(width: 4),
                                    Text(
                                      'MAP',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: templeTheme.primaryColor,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          if (isDesktop) ...[
                            const SizedBox(width: 6),
                            IconButton(
                              icon: Icon(Icons.settings_outlined, color: templeTheme.primaryColor, size: 20),
                              tooltip: 'Settings',
                              padding: const EdgeInsets.all(2),
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                              ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                                decoration: BoxDecoration(
                                  color: skyState.isDarkTopSky
                                      ? Colors.black.withOpacity(0.28)
                                      : Colors.white.withOpacity(0.62),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: skyState.isDarkTopSky
                                        ? const Color(0xFFFFE082).withOpacity(0.35)
                                        : const Color(0xFFD4AF37).withOpacity(0.45),
                                  ),
                                ),
                                child: Text(
                                  skyState.label,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: skyState.isDarkTopSky
                                        ? const Color(0xFFFFE082)
                                        : templeTheme.primaryColor,
                                    letterSpacing: 0.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

              // --- Conditional Elders Sarala Darshana Sanctuary ---
              if (prefs.isSaralaMode()) ...[
                const SliverToBoxAdapter(child: SaralaDarshanaView()),
              ] else ...[
                // --- 1-Tap Morning / Sandhya Nitya Vidhi ---
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: NityaVidhiCard(),
                  ),
                ),

              // --- Daily Vedic Panchanga & Festivals ---
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 4, bottom: 2),
                  child: DailyPanchangaCard(),
                ),
              ),

              // --- Sacred Shloka of the Day ---
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: DailyShlokaCard(),
                ),
              ),

              // --- Sri Mad-Bhagavatha Mahapurana (12 Skandhas, 335 Adhyayas) ---
              const SliverToBoxAdapter(
                child: SrimadBhagavathaSection(),
              ),

              // --- Sacred Daily Sadhana (Japa Mala & Sankalpa Tracker) ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Builder(
                    builder: (context) {
                      final sankalpaService = context.watch<SankalpaService>();
                      final activeSankalpa = sankalpaService.activeSankalpa;

                      return Row(
                        children: [
                          // 1. Digital Japa Mala Card
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const JapaMalaScreen()),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: templeTheme.borderColor,
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: templeTheme.accentGold.withOpacity(0.10),
                                      blurRadius: 12,
                                      offset: const Offset(0, 3),
                                    ),
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.02),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: SacredCornerFiligree(
                                  borderRadius: BorderRadius.circular(20),
                                  color: templeTheme.accentGold,
                                  cornerSize: 16,
                                  strokeWidth: 1.2,
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                gradient: templeTheme.heroGradient,
                                                borderRadius: BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: templeTheme.primaryColor.withOpacity(0.25),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: const Center(
                                                child: Icon(Icons.fingerprint_rounded, color: Colors.white, size: 22),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFAF4EB),
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(color: templeTheme.borderColor),
                                              ),
                                              child: Text(
                                                DevotionalLocalizations.beadsBadge(currentLang, 108),
                                                style: TextStyle(
                                                  color: templeTheme.primaryColor,
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          DevotionalLocalizations.japaMalaTitle(currentLang),
                                          style: TextStyle(
                                            color: templeTheme.primaryColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          DevotionalLocalizations.japaMalaSubtitle(currentLang),
                                          style: const TextStyle(
                                            color: Color(0xFF6B584C),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // 2. Sacred Sankalpa Card
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const SankalpaScreen()),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: templeTheme.borderColor,
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: templeTheme.accentGold.withOpacity(0.10),
                                      blurRadius: 12,
                                      offset: const Offset(0, 3),
                                    ),
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.02),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: SacredCornerFiligree(
                                  borderRadius: BorderRadius.circular(20),
                                  color: templeTheme.accentGold,
                                  cornerSize: 16,
                                  strokeWidth: 1.2,
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                gradient: templeTheme.heroGradient,
                                                borderRadius: BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: templeTheme.primaryColor.withOpacity(0.25),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: Icon(
                                                activeSankalpa?.isCompletedToday == true
                                                    ? Icons.verified_rounded
                                                    : Icons.local_fire_department_rounded,
                                                color: const Color(0xFFFFD54F),
                                                size: 20,
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFAF4EB),
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: templeTheme.borderColor,
                                                ),
                                              ),
                                              child: Text(
                                                activeSankalpa != null
                                                    ? (activeSankalpa.isCompletedToday
                                                        ? DevotionalLocalizations.doneToday(currentLang)
                                                        : DevotionalLocalizations.streakText(currentLang, activeSankalpa.currentStreak))
                                                    : DevotionalLocalizations.newVow(currentLang),
                                                style: TextStyle(
                                                  color: templeTheme.primaryColor,
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          DevotionalLocalizations.sankalpaTitle(currentLang),
                                          style: TextStyle(
                                            color: templeTheme.primaryColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          activeSankalpa != null
                                              ? DevotionalLocalizations.dayProgress(currentLang, activeSankalpa.completedDays, activeSankalpa.targetDays)
                                              : DevotionalLocalizations.sankalpaSubtitle(currentLang),
                                          style: const TextStyle(
                                            color: Color(0xFF6B584C),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // --- Featured Sahasranamas Carousel (Placed Above Sacred Sahasranamas) ---
              if (allSongs.isNotEmpty) ...[
                const SliverToBoxAdapter(child: SizedBox(height: 14)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _homeStr('featuredStotrams', currentLang),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 278,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: allSongs.length,
                            itemBuilder: (context, index) {
                              final song = allSongs[index];
                              final isCurrentPlaying = player.currentSong?.id == song.id && player.isPlaying;

                              return GestureDetector(
                                onTap: () {
                                  if (isCurrentPlaying) {
                                    player.pause();
                                  } else if (player.currentSong?.id == song.id) {
                                    player.resume();
                                  } else {
                                    player.playSong(song, newQueue: allSongs);
                                  }
                                },
                                behavior: HitTestBehavior.opaque,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  width: 180,
                                  margin: const EdgeInsets.only(right: 14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isCurrentPlaying ? AppColors.goldPrimary : const Color(0xFFEADBCE),
                                      width: isCurrentPlaying ? 1.8 : 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isCurrentPlaying
                                            ? AppColors.goldPrimary.withOpacity(0.25)
                                            : Colors.black.withOpacity(0.04),
                                        blurRadius: isCurrentPlaying ? 14 : 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: SacredCornerFiligree(
                                    borderRadius: BorderRadius.circular(20),
                                    color: isCurrentPlaying
                                        ? const Color(0xFFD4AF37)
                                        : const Color(0x99D4AF37),
                                    cornerSize: 18,
                                    strokeWidth: 1.4,
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            // Album Cover Card with Tanjore Soft-Edge Vignette
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(16),
                                              child: Stack(
                                                children: [
                                                  _buildSongImage(song.imageUrl, size: 156, radius: 16),
                                                  // Tanjore Soft-Edge Gold & Amber Vignette Overlay
                                                  Positioned.fill(
                                                    child: IgnorePointer(
                                                      child: DecoratedBox(
                                                        decoration: BoxDecoration(
                                                          borderRadius: BorderRadius.circular(16),
                                                          border: Border.all(
                                                            color: const Color(0xFFD4AF37).withOpacity(0.35),
                                                            width: 1.0,
                                                          ),
                                                          gradient: RadialGradient(
                                                            center: Alignment.center,
                                                            radius: 0.95,
                                                            colors: [
                                                              Colors.transparent,
                                                              const Color(0xFF4A2800).withOpacity(0.08),
                                                              const Color(0xFF2C1300).withOpacity(0.32),
                                                            ],
                                                            stops: const [0.55, 0.85, 1.0],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  if (isCurrentPlaying)
                                                    Positioned(
                                                      top: 8,
                                                      left: 8,
                                                      child: Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                                        decoration: BoxDecoration(
                                                          color: Colors.black.withOpacity(0.7),
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        child: const DivineMusicVisualizer(
                                                          isPlaying: true,
                                                          height: 10,
                                                          width: 14,
                                                          barColor: AppColors.goldLight,
                                                        ),
                                                      ),
                                                    ),
                                                  Positioned(
                                                    bottom: 8,
                                                    right: 8,
                                                    child: Container(
                                                      width: 38,
                                                      height: 38,
                                                      decoration: BoxDecoration(
                                                        gradient: AppColors.heroMaroonGradient,
                                                        shape: BoxShape.circle,
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: AppColors.maroonPrimary.withOpacity(0.4),
                                                            blurRadius: 6,
                                                          ),
                                                        ],
                                                      ),
                                                      child: IconButton(
                                                        icon: Icon(
                                                          isCurrentPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                                          color: Colors.white,
                                                          size: 22,
                                                        ),
                                                        padding: EdgeInsets.zero,
                                                        tooltip: isCurrentPlaying ? 'Pause' : 'Play',
                                                        onPressed: () {
                                                          if (isCurrentPlaying) {
                                                            player.pause();
                                                          } else if (player.currentSong?.id == song.id) {
                                                            player.resume();
                                                          } else {
                                                            player.playSong(song, newQueue: allSongs);
                                                          }
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            // 2-Line Sacred Titles (no truncation)
                                            SizedBox(
                                              height: 38,
                                              child: Text(
                                                song.getLocalizedTitle(currentLang),
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.textDark,
                                                  height: 1.25,
                                                  letterSpacing: -0.2,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              song.getLocalizedDeity(currentLang),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: Color(0xFF7A583A),
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // --- Quick Picks Section Header ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _homeStr('sacredStotrams', currentLang),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _homeStr('sacredStotramsSub', currentLang),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF5A4438),
                                height: 1.25,
                              ),
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: allSongs.isEmpty
                            ? null
                            : () {
                                player.playAll(allSongs, shuffle: false);
                              },
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: Text(_homeStr('playAll', currentLang), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: templeTheme.primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          minimumSize: Size.zero,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Sacred Sahasranama Track Cards ---
              if (songRepo.isLoading && displayedSongs.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => const ShimmerSongTile(),
                      childCount: 4,
                    ),
                  ),
                )
              else if (displayedSongs.isEmpty)
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: templeTheme.borderColor),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.music_off_rounded, size: 48, color: templeTheme.primaryColor.withOpacity(0.5)),
                        const SizedBox(height: 12),
                        Text(
                          _homeStr('noSongs', currentLang),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _homeStr('noSongsSub', currentLang),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final song = displayedSongs[index];
                      final isPlaying = player.currentSong?.id == song.id && player.isPlaying;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isPlaying ? templeTheme.primaryColor : templeTheme.borderColor,
                            width: isPlaying ? 1.8 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isPlaying
                                  ? templeTheme.primaryColor.withOpacity(0.2)
                                  : Colors.black.withOpacity(0.03),
                              blurRadius: isPlaying ? 14 : 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => SongDetailsScreen(song: song)),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  // Album Artwork with active aura & Tanjore gold frame
                                  Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      _buildSongImage(song.imageUrl, size: 58, radius: 13),
                                      Positioned.fill(
                                        child: IgnorePointer(
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(13),
                                              border: Border.all(
                                                color: const Color(0xFFD4AF37).withOpacity(0.3),
                                                width: 0.8,
                                              ),
                                              gradient: RadialGradient(
                                                center: Alignment.center,
                                                radius: 0.95,
                                                colors: [
                                                  Colors.transparent,
                                                  const Color(0xFF2C1300).withOpacity(0.18),
                                                ],
                                                stops: const [0.65, 1.0],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (isPlaying)
                                        Positioned(
                                          bottom: 3,
                                          right: 3,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(0.65),
                                              borderRadius: BorderRadius.circular(5),
                                            ),
                                            child: DivineMusicVisualizer(
                                              isPlaying: true,
                                              height: 9,
                                              width: 12,
                                              barColor: templeTheme.accentGold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(width: 13),

                                  // Title & Deity
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                song.getLocalizedTitle(currentLang),
                                                style: TextStyle(
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.bold,
                                                  height: 1.22,
                                                  color: isPlaying ? templeTheme.primaryColor : AppColors.textDark,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (isPlaying) ...[
                                              const SizedBox(width: 4),
                                              Padding(
                                                padding: const EdgeInsets.only(top: 2),
                                                child: DivineMusicVisualizer(
                                                  isPlaying: true,
                                                  height: 13,
                                                  width: 16,
                                                  barColor: templeTheme.primaryColor,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Builder(
                                          builder: (context) {
                                            final liveDuration = (isPlaying && player.totalDuration != null && player.totalDuration!.inSeconds > 0)
                                                ? '${player.totalDuration!.inMinutes}:${(player.totalDuration!.inSeconds % 60).toString().padLeft(2, '0')}'
                                                : song.formattedDuration;
                                            return Text(
                                              '${song.getLocalizedDeity(currentLang)} • $liveDuration',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: isPlaying ? templeTheme.primaryColor.withOpacity(0.85) : const Color(0xFF6B5B52),
                                                fontWeight: isPlaying ? FontWeight.w600 : FontWeight.w500,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // Favorite Heart Button
                                  IconButton(
                                    icon: Icon(
                                      prefs.isFavorite(song.id) ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                                      color: prefs.isFavorite(song.id) ? templeTheme.primaryColor : const Color(0xFF8B776A),
                                      size: 22,
                                    ),
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(8),
                                    tooltip: 'Favorite',
                                    onPressed: () async {
                                      await prefs.toggleFavorite(song.id);
                                    },
                                  ),
                                  const SizedBox(width: 4),

                                  // Play/Pause Circular Action Button
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: isPlaying ? templeTheme.primaryColor : const Color(0xFFF3EDE3),
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: Icon(
                                        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                        color: isPlaying ? Colors.white : templeTheme.primaryColor,
                                        size: 24,
                                      ),
                                      padding: EdgeInsets.zero,
                                      tooltip: isPlaying ? 'Pause' : 'Play',
                                      onPressed: () {
                                        if (isPlaying) {
                                          player.pause();
                                        } else if (player.currentSong?.id == song.id) {
                                          player.resume();
                                        } else {
                                          player.playSong(song, newQueue: allSongs);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: displayedSongs.length,
                  ),
                ),
              ),

              // 1-Tap Switch to Elders / Grandma Easy Mode
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      prefs.setSaralaMode(true);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: templeTheme.primaryColor,
                      backgroundColor: const Color(0xFFFFF8E8),
                      side: const BorderSide(color: Color(0xFFD4AF37), width: 1.2),
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Text('🪷', style: TextStyle(fontSize: 18)),
                    label: Text(
                      currentLang == 'kn'
                          ? 'ಸರಳ ದರ್ಶನ (ಹಿರಿಯರ ಸುಲಭ ಮೋಡ್)'
                          : 'Switch to Sarala Darshana (Elders Easy Mode)',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 150)),
              ],
            ],
          ),
        ),
      ),
          ],
        ),
      ),
    );
  }

}

