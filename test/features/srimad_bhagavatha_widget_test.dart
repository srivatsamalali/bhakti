import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhakti/core/constants/app_constants.dart';
import 'package:bhakti/core/theme/app_theme.dart';
import 'package:bhakti/features/bhagavata/bhagavatam_screen.dart';
import 'package:bhakti/features/home/widgets/celestial_sky_backdrop.dart';
import 'package:bhakti/features/home/widgets/daily_panchanga_card.dart';
import 'package:bhakti/features/home/widgets/nitya_vidhi_card.dart';
import 'package:bhakti/features/home/widgets/sarala_darshana_view.dart';
import 'package:bhakti/features/home/widgets/special_day_modal_dialog.dart';
import 'package:bhakti/features/home/widgets/srimad_bhagavatha_section.dart';
import 'package:bhakti/features/japa/japa_mala_screen.dart';
import 'package:bhakti/features/sankalpa/sankalpa_model.dart';
import 'package:bhakti/features/sankalpa/sankalpa_screen.dart';
import 'package:bhakti/features/sankalpa/sankalpa_service.dart';
import 'package:bhakti/repositories/song_repository.dart';
import 'package:bhakti/services/audio/audio_player_service.dart';
import 'package:bhakti/services/audio/bhagavatam_speech_engine.dart';
import 'package:bhakti/services/firebase/firestore_service.dart';
import 'package:bhakti/services/notifications/devotional_reminder_service.dart';
import 'package:bhakti/services/panchanga/panchanga_service.dart';
import 'package:bhakti/services/preferences/preferences_service.dart';
import 'package:bhakti/services/widgets/home_widget_service.dart';
import 'package:bhakti/widgets/highlighted_chant_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PreferencesService prefsService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AppConstants.keySelectedLanguage: AppConstants.langKannada,
      'bhakti_temple_theme_id': 'tirumala',
    });
    prefsService = await PreferencesService.create();
  });

  Widget createWidgetUnderTest(Widget child) {
    return ChangeNotifierProvider<PreferencesService>.value(
      value: prefsService,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: child,
      ),
    );
  }

  group('SrimadBhagavathaSection & BhagavatamScreen Widget Tests', () {
    testWidgets('SrimadBhagavathaSection renders compact tile with title, subtitle, and navigation pill', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
        const Scaffold(body: SingleChildScrollView(child: SrimadBhagavathaSection())),
      ));
      await tester.pumpAndSettle();

      // Check compact tile elements
      expect(find.text('ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾಪುರಾಣ'), findsOneWidget);
      expect(find.textContaining('ದ್ವಾದಶ ಸ್ಕಂಧಗಳು'), findsOneWidget);
      expect(find.text('ದರ್ಶನ'), findsOneWidget);
    });

    testWidgets('BhagavatamScreen renders 12 Skandhas tabs, hero card, and parayana shlokas', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(const BhagavatamScreen(initialSkandha: 1)));
      await tester.pumpAndSettle();

      expect(find.text('ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾಪುರಾಣ'), findsOneWidget);
      expect(find.text('ಪ್ರಥಮ ಸ್ಕಂಧ • ಅಧಿಕಾರ ಲೀಲೆ'), findsOneWidget);
      expect(find.text('ಸ್ಕಂಧ 1'), findsOneWidget);
      expect(find.text('ಸ್ಕಂಧ 12'), findsOneWidget);
    });

    test('BhagavatamSpeechEngine correctly preprocesses Sandhi, Avagrahas, and pauses', () {
      const rawSanskrit = 'सोऽस्म्यहम् ॥१-५॥';
      final processed = BhagavatamSpeechEngine.prepareSacredChantText(rawSanskrit);
      // Avagraha should be smoothed into vowel pause
      expect(processed, contains('..'));
      // Verse numbering should be stripped so TTS doesn't say "one dash five"
      expect(processed, isNot(contains('१-५')));
    });

    test('BhagavatamSpeechEngine detects authentic devotional Bhava emotion', () {
      expect(
        BhagavatamSpeechEngine.detectBhava('Gajendra Moksha Stuti'),
        equals(BhavaEmotion.sharanagati),
      );
      expect(
        BhagavatamSpeechEngine.detectBhava('Gopi Gita'),
        equals(BhavaEmotion.madhuryaAnanda),
      );
      expect(
        BhagavatamSpeechEngine.detectBhava('Chatushloki Bhagavata'),
        equals(BhavaEmotion.tattvaJnana),
      );
      expect(
        BhagavatamSpeechEngine.detectBhava('Kaler Dosa-Nidhe Hari Nama'),
        equals(BhavaEmotion.sankirtanaMahima),
      );
    });

    test('BhagavatamSpeechEngine resolves all 7 languages and softens visarga & invocations', () {
      expect(BhagavatamSpeechEngine.resolveTtsLanguage('ml'), equals('ml-IN'));
      expect(BhagavatamSpeechEngine.resolveTtsLanguage('mr'), equals('mr-IN'));
      expect(BhagavatamSpeechEngine.resolveTtsLanguage('ta'), equals('ta-IN'));
      expect(BhagavatamSpeechEngine.resolveTtsLanguage('te'), equals('te-IN'));
      expect(BhagavatamSpeechEngine.resolveTtsLanguage('kn', isChant: true), equals('kn-IN'));
      expect(BhagavatamSpeechEngine.resolveTtsLanguage('sa', isChant: true), equals('sa-IN'));

      final visargaText = BhagavatamSpeechEngine.prepareSacredChantText('नमः शिवाय।');
      expect(visargaText, contains('नमः'));

      final enMeaning = BhagavatamSpeechEngine.prepareMeaningText('O Supreme Lord protect us.');
      expect(enMeaning, contains('O Supreme Lord,'));
    });

    testWidgets('SrimadBhagavathaSection respects English locale and Skandha bookmark', (tester) async {
      await prefsService.setSelectedLanguage(AppConstants.langEnglish);
      await prefsService.setBhagavatamLastSkandha(10);

      await tester.pumpWidget(createWidgetUnderTest(
        const Scaffold(body: SingleChildScrollView(child: SrimadBhagavathaSection())),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Sri Mad-Bhagavatha'), findsOneWidget);
      expect(find.text('Continue: Canto 10'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('BhagavatamScreen renders Chant All, Speed control, and persists font scale', (tester) async {
      await prefsService.setSelectedLanguage(AppConstants.langEnglish);

      await tester.pumpWidget(createWidgetUnderTest(const BhagavatamScreen(initialSkandha: 2)));
      await tester.pumpAndSettle();

      expect(find.text('1.0x'), findsOneWidget);
      expect(find.textContaining('Chant All'), findsOneWidget);
      expect(find.text('12 Cantos • 335 Chapters • 18,000 Verses'), findsOneWidget);

      await tester.tap(find.text('1.0x'));
      await tester.pumpAndSettle();
      expect(find.text('1.15x'), findsOneWidget);

      await prefsService.setScriptureFontScale(1.2);
      expect(prefsService.getScriptureFontScale(), closeTo(1.2, 0.001));
    });

    testWidgets('Tapping any Adhyaya opens Chapter Reader instead of dead toast', (tester) async {
      await prefsService.setSelectedLanguage(AppConstants.langEnglish);

      await tester.pumpWidget(createWidgetUnderTest(const BhagavatamScreen(initialSkandha: 1)));
      await tester.pumpAndSettle();

      // Switch to All Chapters catalog
      await tester.tap(find.textContaining('All Chapters'));
      await tester.pumpAndSettle();

      // Tap Chapter 1
      final chapterTile = find.textContaining('Chapter 1 •');
      await tester.ensureVisible(chapterTile);
      await tester.tap(chapterTile);
      await tester.pumpAndSettle();

      expect(find.text('Back to All Chapters'), findsOneWidget);
      expect(find.textContaining('Detailed verses will be added soon'), findsNothing);
      expect(prefsService.getBhagavatamLastAdhyaya(), equals(1));
    });

    test('BhagavatamSpeechEngine triggers audio focus pause hook before speaking', () async {
      var pausedBackgroundAudio = false;
      BhagavatamSpeechEngine.instance.setPauseBackgroundMusicHook(() async {
        pausedBackgroundAudio = true;
      });

      await BhagavatamSpeechEngine.instance.chantVerse(
        id: 'focus_test',
        verseText: 'ॐ नमो भगवते वासुदेवाय',
        targetLang: 'kn',
      );
      expect(pausedBackgroundAudio, isTrue);

      BhagavatamSpeechEngine.instance.setPauseBackgroundMusicHook(null);
      await BhagavatamSpeechEngine.instance.stop();
    });

    testWidgets('SrimadBhagavathaSection displays exact Skandha & Adhyaya bookmark', (tester) async {
      await prefsService.setSelectedLanguage(AppConstants.langEnglish);
      await prefsService.setBhagavatamLastSkandha(10, adhyayaNumber: 31);

      await tester.pumpWidget(createWidgetUnderTest(
        const Scaffold(body: SingleChildScrollView(child: SrimadBhagavathaSection())),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Continue: Canto 10 • Ch. 31'), findsOneWidget);
    });

    testWidgets('SpecialDayModalDialog renders Chant Verse & Listen Meaning on Bhagavad Gita page', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      const ttsChannel = MethodChannel('flutter_tts');
      final spokenTexts = <String>[];
      final ttsLanguages = <String>[];
      Completer<int>? activeSpeakCompleter;
      BhagavatamSpeechEngine.instance.resetVoiceCacheForTest();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ttsChannel, (MethodCall call) async {
        if (call.method == 'setLanguage') {
          ttsLanguages.add(call.arguments.toString());
        } else if (call.method == 'speak') {
          spokenTexts.add(call.arguments.toString());
          activeSpeakCompleter = Completer<int>();
          return activeSpeakCompleter!.future;
        } else if (call.method == 'stop') {
          if (activeSpeakCompleter != null && !activeSpeakCompleter!.isCompleted) {
            activeSpeakCompleter!.complete(1);
          }
        }
        return 1;
      });

      addTearDown(() {
        if (activeSpeakCompleter != null && !activeSpeakCompleter!.isCompleted) {
          activeSpeakCompleter!.complete(1);
        }
        BhagavatamSpeechEngine.instance.resetVoiceCacheForTest();
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(ttsChannel, null);
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await prefsService.setSelectedLanguage(AppConstants.langKannada);
      final songRepo = SongRepository(FirestoreService(), prefsService);
      final audioPlayer = AudioPlayerService(prefsService);
      addTearDown(() {
        songRepo.dispose();
        audioPlayer.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<PreferencesService>.value(value: prefsService),
            ChangeNotifierProvider<SongRepository>.value(value: songRepo),
            ChangeNotifierProvider<AudioPlayerService>.value(value: audioPlayer),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SpecialDayModalDialog(initialLang: 'kn'),
          ),
        ),
      );
      await tester.pump();

      // Switch to Page 2 (Bhagavad Gita)
      await tester.tap(find.textContaining('ಭಗವದ್ಗೀತೆ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('ಶ್ಲೋಕ ಪಠಣ ಆಲಿಸಿ'), findsOneWidget);
      expect(find.text('ಭಾವಾರ್ಥ ಆಲಿಸಿ'), findsOneWidget);

      await tester.tap(find.text('ಭಾವಾರ್ಥ ಆಲಿಸಿ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('ವಿವರಣೆ ನಿಲ್ಲಿಸಿ'), findsOneWidget);
      expect(ttsLanguages, contains('kn-IN'));
      expect(spokenTexts, isNotEmpty);

      // Tap Stop button in UI directly
      await tester.tap(find.text('ವಿವರಣೆ ನಿಲ್ಲಿಸಿ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('ಭಾವಾರ್ಥ ಆಲಿಸಿ'), findsOneWidget);
    }, timeout: const Timeout(Duration(seconds: 10)));

    test('buildHumanSpeechSegments splits Kannada Gita meaning & verse by punctuation with human prosody', () {
      const knMeaning =
          'ಕರ್ತವ್ಯವನ್ನು ಶ್ರದ್ಧೆಯಿಂದ ನಿರ್ವಹಿಸುವುದರಲ್ಲಿ ಮಾತ್ರ ನಿನಗೆ ಅಧಿಕಾರವಿದೆ; '
          'ಅದರ ಫಲದಲ್ಲಿ ಎಂದಿಗೂ ಇಲ್ಲ. ಫಲದ ಆಸೆಯಿಂದ ಕರ್ಮ ಮಾಡಬೇಡ, ಹಾಗೆಯೇ ನಿಷ್ಕ್ರಿಯತೆಯಲ್ಲೂ ಆಸಕ್ತಿ ತೋರಬೇಡ.';
      final meaningSegments = BhagavatamSpeechEngine.buildHumanSpeechSegments(
        knMeaning,
        lang: 'kn',
        style: SpeechStyle.meaning,
        bhava: BhavaEmotion.sharanagati,
      );

      expect(meaningSegments.length, equals(4));
      expect(meaningSegments[0].pauseAfterMs, greaterThanOrEqualTo(320)); // ; clause pause
      expect(meaningSegments[1].pauseAfterMs, greaterThanOrEqualTo(500)); // . full stop pause
      expect(meaningSegments[2].pauseAfterMs, greaterThanOrEqualTo(250)); // , comma pause
      expect(meaningSegments[3].pauseAfterMs, equals(0));
      // Expressive pitch contour: first clause lifts gently while concluding clause settles warmly
      expect(meaningSegments[0].pitch, greaterThan(meaningSegments[3].pitch));

      const knVerse =
          'ಕರ್ಮಣ್ಯೇವಾಧಿಕಾರಸ್ತೇ ಮಾ ಫಲೇಷು ಕದಾಚನ ।\n'
          'ಮಾ ಕರ್ಮಫಲಹೇತುರ್ಭೂರ್ಮಾ ತೇ ಸಙ್ಗೋಽಸ್ತ್ವಕರ್ಮಣಿ ॥';
      final verseSegments = BhagavatamSpeechEngine.buildHumanSpeechSegments(
        knVerse,
        lang: 'kn',
        style: SpeechStyle.chant,
        bhava: BhavaEmotion.tattvaJnana,
      );

      expect(verseSegments.length, equals(2));
      expect(verseSegments[0].pauseAfterMs, greaterThanOrEqualTo(400)); // । half-verse breath
      expect(verseSegments[1].text, isNot(contains('ಽ')));
      expect(verseSegments[1].text, isNot(contains('..')));
      expect(verseSegments[1].text, contains('ಸಙ್ಗೋಸ್ತ್ವಕರ್ಮಣಿ'));
    });

    test('buildHumanSpeechSegments lifts pitch on questions and strips conversational markdown', () {
      final segments = BhagavatamSpeechEngine.buildHumanSpeechSegments(
        '**ಶ್ರೀಕೃಷ್ಣ** ಏಕೆ ಹೀಗೆ ಹೇಳಿದನು? ಶಾಂತ ಮನಸ್ಸಿನಿಂದ ಕೇಳಿ.',
        lang: 'kn',
        style: SpeechStyle.conversational,
      );

      expect(segments.length, equals(2));
      expect(segments[0].text, isNot(contains('**')));
      expect(segments[0].text, endsWith('?'));
      expect(segments[1].text, isNot(endsWith('?')));
      expect(segments[0].pitch, greaterThan(segments[1].pitch));
    });

    test('BhagavatamSpeechEngine selects highest quality regional voice (premium > enhanced > compact)', () async {
      const ttsChannel = MethodChannel('flutter_tts');
      Map<dynamic, dynamic>? chosenVoice;

      BhagavatamSpeechEngine.instance.resetVoiceCacheForTest();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ttsChannel, (MethodCall call) async {
        if (call.method == 'getVoices') {
          return [
            {'name': 'Compact-KN', 'locale': 'kn-IN', 'quality': 'default', 'identifier': 'com.apple.ttsbundle.compact'},
            {'name': 'Vani-Enhanced', 'locale': 'kn-IN', 'quality': 'enhanced', 'identifier': 'com.apple.voice.enhanced.kn-IN.Vani'},
            {'name': 'Siri-Premium', 'locale': 'kn-IN', 'quality': 'premium', 'identifier': 'com.apple.voice.premium.kn-IN.Siri'},
          ];
        } else if (call.method == 'setVoice') {
          chosenVoice = call.arguments as Map<dynamic, dynamic>;
        }
        return 1;
      });

      await BhagavatamSpeechEngine.instance.narrateMeaning(
        id: 'voice_rank_test',
        meaningText: 'ಶಾಂತಿ',
        targetLang: 'kn',
      );
      await BhagavatamSpeechEngine.instance.stop();
      BhagavatamSpeechEngine.instance.resetVoiceCacheForTest();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ttsChannel, null);

      expect(chosenVoice, isNotNull);
      expect(chosenVoice!['name'], equals('Siri-Premium'));
      expect(chosenVoice!['locale'], equals('kn-IN'));
    });

    testWidgets('BhagavatamScreen Now Chanting bar stays compact within 390px phone viewport under AppTheme', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      const ttsChannel = MethodChannel('flutter_tts');
      Completer<int>? activeSpeakCompleter;
      BhagavatamSpeechEngine.instance.resetVoiceCacheForTest();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ttsChannel, (MethodCall call) async {
        if (call.method == 'speak') {
          activeSpeakCompleter = Completer<int>();
          return activeSpeakCompleter!.future;
        } else if (call.method == 'stop') {
          if (activeSpeakCompleter != null && !activeSpeakCompleter!.isCompleted) {
            activeSpeakCompleter!.complete(1);
          }
        }
        return 1;
      });

      addTearDown(() {
        if (activeSpeakCompleter != null && !activeSpeakCompleter!.isCompleted) {
          activeSpeakCompleter!.complete(1);
        }
        BhagavatamSpeechEngine.instance.resetVoiceCacheForTest();
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(ttsChannel, null);
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await prefsService.setSelectedLanguage(AppConstants.langKannada);
      await tester.pumpWidget(createWidgetUnderTest(const BhagavatamScreen(initialSkandha: 1)));
      await tester.pumpAndSettle();

      // Tap Chant All button (ನಿರಂತರ ಪಾರಾಯಣ)
      await tester.tap(find.textContaining('ನಿರಂತರ ಪಾರಾಯಣ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Verify sticky Now Chanting bar displays both header, ref, and compact Stop button within 390px width
      final stopText = find.text('ನಿಲ್ಲಿಸಿ');
      expect(stopText, findsOneWidget);
      final stopRect = tester.getRect(stopText);
      expect(stopRect.right, lessThanOrEqualTo(390.0));
      expect(stopRect.top, greaterThan(720.0)); // Stays compact at bottom instead of expanding tall

      // Clean stop
      await tester.tap(stopText);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(stopText, findsNothing);
    });

    test('PanchangaService evaluateLiveMuhurta detects Abhijit auspicious & Rahu caution windows', () {
      const sample = PanchangaData(
        tithi: 'Ekadashi',
        paksha: 'Shukla Paksha',
        nakshatra: 'Rohini',
        yoga: 'Siddha',
        karana: 'Bava',
        dayOfWeek: 'Thursday',
        deityOfTheDay: 'Sri Hari',
        specialOccasion: 'Vaikunta Ekadashi',
        brahmaMuhurta: '04:32 AM – 05:20 AM',
        abhijitMuhurta: '11:48 AM – 12:36 PM',
        rahuKalam: '01:30 PM – 03:00 PM',
        yamaGandam: '06:00 AM – 07:30 AM',
        gulikaKalam: '09:00 AM – 10:30 AM',
        upcomingFestivals: [],
        sunrise: '06:08 AM',
        sunset: '06:12 PM',
      );

      final insideAbhijit = PanchangaService.evaluateLiveMuhurta(
        sample,
        'en',
        now: DateTime(2026, 12, 10, 12, 10),
      );
      expect(insideAbhijit.kind, equals('abhijit'));
      expect(insideAbhijit.isAuspiciousNow, isTrue);
      expect(insideAbhijit.isCautionNow, isFalse);
      expect(insideAbhijit.countdownLabel, equals('26m left'));

      final insideRahu = PanchangaService.evaluateLiveMuhurta(
        sample,
        'kn',
        now: DateTime(2026, 12, 10, 14, 0),
      );
      expect(insideRahu.kind, equals('rahu'));
      expect(insideRahu.isCautionNow, isTrue);
      expect(insideRahu.countdownLabel, contains('1 ಗಂ'));

      final spokenKn = PanchangaService.buildSpokenPanchangaSummary(sample, 'kn');
      expect(spokenKn, contains('Vaikunta Ekadashi'));
      expect(spokenKn, contains('ರಾಹುಕಾಲ'));
    });

    test('BhagavatamSpeechEngine Call-and-Response Memorize mode emits segment repeats & HighlightedChantText splits clauses', () async {
      const ttsChannel = MethodChannel('flutter_tts');
      BhagavatamSpeechEngine.instance.resetVoiceCacheForTest();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ttsChannel, (MethodCall call) async => 1);

      final events = <(int, int, bool)>[];
      await BhagavatamSpeechEngine.instance.chantVerse(
        id: 'memorize_test',
        verseText: 'ಧರ್ಮಕ್ಷೇತ್ರೇ ಕುರುಕ್ಷೇತ್ರೇ ।\nಸಮವೇತಾ ಯುಯುತ್ಸವಃ ॥',
        targetLang: 'kn',
        repeatCount: 2,
        repeatPauseMs: 5,
        onSegmentChanged: (idx, _, rep, isGap) {
          events.add((idx, rep, isGap));
        },
      );
      await BhagavatamSpeechEngine.instance.stop();
      BhagavatamSpeechEngine.instance.resetVoiceCacheForTest();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ttsChannel, null);

      // Expect 2 segments x 2 repeats x 2 phases (speak + pause gap) = 8 events
      expect(events.length, equals(8));
      expect(events.any((e) => e.$1 == 0 && e.$2 == 2 && e.$3 == true), isTrue);
      expect(events.any((e) => e.$1 == 1 && e.$2 == 2 && e.$3 == false), isTrue);

      final clauses = HighlightedChantText.splitVisualClauses('ಧರ್ಮಕ್ಷೇತ್ರೇ ಕುರುಕ್ಷೇತ್ರೇ ।\nಸಮವೇತಾ ಯುಯುತ್ಸವಃ ॥');
      expect(clauses.length, equals(2));
    });

    test('SankalpaModel celebrates fulfilled short 5-day vows as Sankalpa Siddha', () {
      final fiveDayVow = SankalpaModel(
        id: 'vow_5',
        title: '5-Day Morning Gayatri',
        intention: 'Peace',
        targetDays: 5,
        completedDays: 5,
        startDate: '2026-12-01',
        category: 'japa',
      );
      expect(fiveDayVow.isVowFulfilled, isTrue);
      expect(fiveDayVow.progressPercentage, equals(1.0));
      expect(fiveDayVow.getSpiritualBadge('kn'), contains('ಸಂಕಲ್ಪ ಸಿದ್ಧ'));
    });

    testWidgets('SankalpaScreen custom days picker lets user pick 5 days, 7 days, or any custom day count', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final sankalpaService = SankalpaService();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<PreferencesService>.value(value: prefsService),
            ChangeNotifierProvider<SankalpaService>.value(value: sankalpaService),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SankalpaScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Open create modal via AppBar add_circle_outline_rounded button
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('5 ದಿನಗಳು'), findsOneWidget);
      expect(find.text('7 ದಿನಗಳು'), findsOneWidget);
      expect(find.text('ಸ್ವಂತ ಆಯ್ಕೆ'), findsOneWidget);

      await tester.tap(find.text('5 ದಿನಗಳು'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Increment custom days stepper once (5 -> 6 custom days)
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.ensureVisible(find.text('ಸಂಕಲ್ಪ ಸ್ವೀಕರಿಸಿ'));
      await tester.tap(find.text('ಸಂಕಲ್ಪ ಸ್ವೀಕರಿಸಿ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(sankalpaService.sankalpas.any((s) => s.targetDays == 6), isTrue);
    });

    testWidgets('NityaVidhiCard & DailyPanchangaCard render cleanly at 390px phone viewport without overflow', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final panchangaService = PanchangaService();
      final reminderService = DevotionalReminderService();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<PreferencesService>.value(value: prefsService),
            ChangeNotifierProvider<PanchangaService>.value(value: panchangaService),
            ChangeNotifierProvider<DevotionalReminderService>.value(value: reminderService),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    NityaVidhiCard(),
                    DailyPanchangaCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NityaVidhiCard), findsOneWidget);
      expect(find.byType(DailyPanchangaCard), findsOneWidget);
    });

    testWidgets('SaralaDarshanaView renders 4 accessible elder cards cleanly at 390px and syncs preferences', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      final songRepo = SongRepository(FirestoreService(), prefsService);
      final audioPlayer = AudioPlayerService(prefsService);
      final panchangaService = PanchangaService();
      addTearDown(() {
        songRepo.dispose();
        audioPlayer.dispose();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await prefsService.setSaralaMode(true);
      expect(prefsService.isSaralaMode(), isTrue);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<PreferencesService>.value(value: prefsService),
            ChangeNotifierProvider<PanchangaService>.value(value: panchangaService),
            ChangeNotifierProvider<SongRepository>.value(value: songRepo),
            ChangeNotifierProvider<AudioPlayerService>.value(value: audioPlayer),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: SingleChildScrollView(child: SaralaDarshanaView())),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.textContaining('ಸರಳ ದರ್ಶನ'), findsOneWidget);
      expect(find.textContaining('ದಿನದ ಭಗವದ್ಗೀತೆ'), findsOneWidget);
      expect(find.textContaining('ಇಂದಿನ ಪಂಚಾಂಗ ಕೇಳಿ'), findsOneWidget);

      await tester.tap(find.text('ಪೂರ್ಣ ನೋಟ'));
      await tester.pump();
      expect(prefsService.isSaralaMode(), isFalse);
    });

    testWidgets('JapaMalaScreen renders Eyes-Closed Pacer pills and smart Sankalpa link cleanly at 390px', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final sankalpaService = SankalpaService();
      await sankalpaService.init();
      await sankalpaService.createSankalpa(
        title: '5-Day Gayatri Japa',
        intention: 'Peace',
        targetDays: 5,
        category: 'japa',
      );
      expect(sankalpaService.findCheckInEligibleForCategory('japa')?.targetDays, equals(5));

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<PreferencesService>.value(value: prefsService),
            ChangeNotifierProvider<SankalpaService>.value(value: sankalpaService),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const JapaMalaScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.textContaining('ಸ್ವಯಂ 3s'), findsOneWidget);
      expect(find.textContaining('ಸ್ವಯಂ 5s'), findsOneWidget);
      expect(find.textContaining('ಸ್ವಯಂ 8s'), findsOneWidget);
    });

    test('HomeWidgetService syncDailyEssentials executes safely on non-mobile host', () async {
      await HomeWidgetService.syncDailyEssentials(
        tithi: 'Ekadashi',
        nakshatra: 'Rohini',
        rahuKalam: '01:30 PM – 03:00 PM',
        gitaLine: 'Do your duty without attachment.',
        sankalpaProgress: '3/5',
      );
      await HomeWidgetService.syncSankalpaProgress('4/5');
    });

    test('CelestialSkyState resolves Dawn, Noon, Sunset, Sandhya, Night & Solar/Lunar Eclipses accurately', () {
      final service = PanchangaService();
      final pan = service.getTodayPanchanga('kn');

      final dawn = CelestialSkyState.resolve(
        panchanga: pan,
        lang: 'kn',
        now: DateTime(2026, 12, 10, 6, 20),
      );
      expect(dawn.phase, equals(CelestialPhase.dawnSunrise));
      expect(dawn.showSun, isTrue);
      expect(dawn.isSunriseGlow, isTrue);

      final noon = CelestialSkyState.resolve(
        panchanga: pan,
        lang: 'kn',
        now: DateTime(2026, 12, 10, 12, 30),
      );
      expect(noon.phase, equals(CelestialPhase.morningNoon));
      expect(noon.showSun, isTrue);
      expect(noon.isDarkTopSky, isFalse);

      final sunset = CelestialSkyState.resolve(
        panchanga: pan,
        lang: 'kn',
        now: DateTime(2026, 12, 10, 18, 0),
      );
      expect(sunset.phase, equals(CelestialPhase.goldenSunset));
      expect(sunset.isSunsetGlow, isTrue);
      expect(sunset.showSun, isTrue);
      expect(sunset.showMoon, isTrue);

      final sandhya = CelestialSkyState.resolve(
        panchanga: pan,
        lang: 'kn',
        now: DateTime(2026, 12, 10, 19, 19),
      );
      expect(sandhya.phase, equals(CelestialPhase.sandhyaTwilight));
      expect(sandhya.isDarkTopSky, isTrue);
      expect(sandhya.showMoon, isTrue);
      expect(sandhya.showStars, isTrue);

      final night = CelestialSkyState.resolve(
        panchanga: pan,
        lang: 'kn',
        now: DateTime(2026, 12, 10, 22, 30),
      );
      expect(night.phase, equals(CelestialPhase.ekantaNight));
      expect(night.showMoon, isTrue);
      expect(night.showStars, isTrue);

      final solarEc = service.getEclipseInfoForDate(DateTime(2026, 8, 12), 'kn');
      final solarState = CelestialSkyState.resolve(panchanga: pan, lang: 'kn', eclipseInfo: solarEc);
      expect(solarState.phase, equals(CelestialPhase.solarEclipse));
      expect(solarState.showSun, isTrue);
      expect(solarState.isDarkTopSky, isTrue);

      final lunarEc = service.getEclipseInfoForDate(DateTime(2026, 3, 3), 'kn');
      final lunarState = CelestialSkyState.resolve(panchanga: pan, lang: 'kn', eclipseInfo: lunarEc);
      expect(lunarState.phase, equals(CelestialPhase.lunarEclipse));
      expect(lunarState.showMoon, isTrue);
      expect(lunarState.showStars, isTrue);
    });

    testWidgets('CelestialSkyBackdrop renders full-screen gradient and solar/lunar/eclipse painters cleanly', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final service = PanchangaService();
      final pan = service.getTodayPanchanga('kn');

      for (final state in [
        CelestialSkyState.resolve(panchanga: pan, lang: 'kn', now: DateTime(2026, 12, 10, 6, 20)),
        CelestialSkyState.resolve(
          panchanga: pan,
          lang: 'kn',
          eclipseInfo: service.getEclipseInfoForDate(DateTime(2026, 8, 12), 'kn'),
        ),
        CelestialSkyState.resolve(
          panchanga: pan,
          lang: 'kn',
          eclipseInfo: service.getEclipseInfoForDate(DateTime(2026, 3, 3), 'kn'),
        ),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox.expand(child: CelestialSkyBackdrop(skyState: state)),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.byType(CelestialSkyBackdrop), findsOneWidget);
      }
    });

    testWidgets('DailyPanchangaCard displays live DD/MM/YYYY & HH:MM:SS clock in ASCII numerals and switches country dynamically', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await prefsService.setSelectedLanguage('kn');
      await prefsService.setClockRegionId('IN');

      final panchangaService = PanchangaService()..setRegionId('IN', notify: false);
      final reminderService = DevotionalReminderService();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<PreferencesService>.value(value: prefsService),
            ChangeNotifierProvider<PanchangaService>.value(value: panchangaService),
            ChangeNotifierProvider<DevotionalReminderService>.value(value: reminderService),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: DailyPanchangaCard(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final dateFinder = find.byKey(const ValueKey('panchanga_clock_date'));
      final timeFinder = find.byKey(const ValueKey('panchanga_clock_time'));
      final regionBtnFinder = find.byKey(const ValueKey('panchanga_clock_region_btn'));

      expect(dateFinder, findsOneWidget);
      expect(timeFinder, findsOneWidget);
      expect(regionBtnFinder, findsOneWidget);

      final dateText = tester.widget<Text>(dateFinder).data!;
      final timeText = tester.widget<Text>(timeFinder).data!;
      expect(RegExp(r'^[0-9]{2}/[0-9]{2}/[0-9]{4}$').hasMatch(dateText), isTrue);
      expect(RegExp(r'^(0[1-9]|1[0-2]):[0-9]{2}:[0-9]{2} (AM|PM)$').hasMatch(timeText), isTrue);

      // Open region picker & switch to USA East
      await tester.tap(regionBtnFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final usEastFinder = find.byKey(const ValueKey('region_option_US_EAST'));
      expect(usEastFinder, findsOneWidget);
      await tester.tap(usEastFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(prefsService.getClockRegionId(), 'US_EAST');
      expect(panchangaService.regionId, 'US_EAST');
      expect(find.textContaining('US •'), findsOneWidget);
    });
  });
}
