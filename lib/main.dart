import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'core/constants/app_constants.dart';
import 'core/localization/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/temple_theme.dart';
import 'features/splash/splash_screen.dart';
import 'repositories/category_repository.dart';
import 'repositories/song_repository.dart';
import 'services/ads/ad_service.dart';
import 'services/analytics/analytics_service.dart';
import 'services/audio/audio_player_service.dart';
import 'services/audio/bhagavatam_speech_engine.dart';
import 'services/audio/offline_download_service.dart';
import 'services/notifications/devotional_reminder_service.dart';
import 'services/panchanga/panchanga_service.dart';
import 'services/ai/ai_tools_service.dart';
import 'services/ai/bhakti_ai_service.dart';
import 'services/ai/voice_service.dart';
import 'services/firebase/auth_service.dart';
import 'services/firebase/firestore_service.dart';
import 'services/preferences/preferences_service.dart';
import 'services/premium/premium_service.dart';
import 'services/rewards/seva_token_service.dart';
import 'services/firebase/song_request_service.dart';
import 'services/widgets/home_widget_service.dart';
import 'services/translation/song_translation_service.dart';
import 'features/sankalpa/sankalpa_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize JustAudioBackground before runApp (required for iOS background audio lifecycle)
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.bhakti.devotional.audio',
      androidNotificationChannelName: 'Bhakti Devotional Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    );
  } catch (e) {
    debugPrint('JustAudioBackground init notice: $e');
  }

  // 2. Initialize SharedPreferences local persistence & Home Screen Widgets
  final prefsService = await PreferencesService.create();
  try {
    await HomeWidgetService.initialize();
  } catch (e) {
    debugPrint('HomeWidget initialization notice: $e');
  }

  // Initialize On-Device Song Translation Service
  try {
    await SongTranslationService.instance.init();
  } catch (e) {
    debugPrint('SongTranslationService init notice: $e');
  }

  // 3. Initialize Firebase (safely wrapped)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization notice: $e');
  }

  // 4. Launch Flutter Application UI
  runApp(BhaktiApp(prefsService: prefsService));

  // 5. Initialize AdMob & Analytics asynchronously after first frame
  WidgetsBinding.instance.addPostFrameCallback((_) {
    try {
      AdService.instance.initialize().catchError((e) {
        debugPrint('AdMob initialization notice: $e');
      });
    } catch (e) {
      debugPrint('AdMob initialization error: $e');
    }

    try {
      AnalyticsService.instance.initialize();
    } catch (e) {
      debugPrint('Analytics initialization notice: $e');
    }
  });
}

class BhaktiApp extends StatefulWidget {
  final PreferencesService prefsService;

  const BhaktiApp({super.key, required this.prefsService});

  @override
  State<BhaktiApp> createState() => _BhaktiAppState();
}

class _BhaktiAppState extends State<BhaktiApp> {
  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<PreferencesService>.value(value: widget.prefsService),
        ChangeNotifierProvider<AuthService>(
          create: (_) => AuthService(widget.prefsService),
        ),
        ChangeNotifierProvider<CategoryRepository>(
          create: (_) => CategoryRepository(firestoreService),
        ),
        ChangeNotifierProvider<SongRepository>(
          create: (_) => SongRepository(firestoreService, widget.prefsService),
        ),
        ChangeNotifierProxyProvider<SongRepository, AudioPlayerService>(
          create: (ctx) {
            final p = AudioPlayerService(widget.prefsService)..setDependencies(null, firestoreService);
            BhagavatamSpeechEngine.instance.setPauseBackgroundMusicHook(() async {
              if (p.isPlaying) await p.pause();
            });
            return p;
          },
          update: (ctx, songRepo, player) {
            final p = player ?? AudioPlayerService(widget.prefsService);
            p.setDependencies(songRepo, firestoreService);
            BhagavatamSpeechEngine.instance.setPauseBackgroundMusicHook(() async {
              if (p.isPlaying) await p.pause();
            });
            return p;
          },
        ),
        ChangeNotifierProvider<VoiceService>(
          create: (_) => VoiceService(),
        ),
        ProxyProvider3<SongRepository, AudioPlayerService, CategoryRepository, AiToolsService>(
          create: (ctx) => AiToolsService(
            songRepository: ctx.read<SongRepository>(),
            audioPlayerService: ctx.read<AudioPlayerService>(),
            categoryRepository: ctx.read<CategoryRepository>(),
          ),
          update: (ctx, songRepo, player, catRepo, prev) =>
              AiToolsService(songRepository: songRepo, audioPlayerService: player, categoryRepository: catRepo),
        ),

        ChangeNotifierProxyProvider3<PreferencesService, AiToolsService, VoiceService, BhaktiAiService>(
          create: (ctx) => BhaktiAiService(
            preferencesService: ctx.read<PreferencesService>(),
            toolsService: ctx.read<AiToolsService>(),
            voiceService: ctx.read<VoiceService>(),
          ),
          update: (ctx, prefs, tools, voice, prev) =>
              prev ?? BhaktiAiService(preferencesService: prefs, toolsService: tools, voiceService: voice),
        ),
        ChangeNotifierProvider<PanchangaService>(
          create: (_) => PanchangaService()
            ..setRegionId(widget.prefsService.getClockRegionId(), notify: false),
        ),
        ChangeNotifierProvider<DevotionalReminderService>(
          create: (_) => DevotionalReminderService(),
        ),
        ChangeNotifierProvider<PremiumService>(
          create: (_) => PremiumService(widget.prefsService),
        ),
        ChangeNotifierProvider<OfflineDownloadService>(
          create: (_) => OfflineDownloadService(),
        ),
        ChangeNotifierProvider<SevaTokenService>(
          create: (_) => SevaTokenService(widget.prefsService),
        ),
        ChangeNotifierProxyProvider<SevaTokenService, SongRequestService>(
          create: (ctx) => SongRequestService(ctx.read<SevaTokenService>()),
          update: (ctx, sevaService, prev) => prev ?? SongRequestService(sevaService),
        ),
        ChangeNotifierProvider<SankalpaService>(
          create: (_) => SankalpaService(),
        ),
      ],

      child: Consumer<PreferencesService>(
        builder: (context, prefs, _) {
          final currentLangCode = prefs.getSelectedLanguage();
          final activeTheme = TempleTheme.fromId(prefs.getTempleThemeId());

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getTheme(activeTheme),
            darkTheme: AppTheme.getTheme(activeTheme),
            themeMode: ThemeMode.light,
            locale: Locale(currentLangCode),
            supportedLocales: const [
              Locale(AppConstants.langKannada),
              Locale(AppConstants.langTelugu),
              Locale(AppConstants.langEnglish),
              Locale(AppConstants.langHindi),
              Locale(AppConstants.langTamil),
              Locale(AppConstants.langMalayalam),
              Locale(AppConstants.langMarathi),
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: mediaQuery.textScaler.clamp(
                    minScaleFactor: 0.85,
                    maxScaleFactor: 1.15,
                  ),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
