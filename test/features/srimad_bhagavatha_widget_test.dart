import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhakti/core/constants/app_constants.dart';
import 'package:bhakti/core/theme/app_theme.dart';
import 'package:bhakti/features/bhagavata/bhagavatam_screen.dart';
import 'package:bhakti/features/home/widgets/special_day_modal_dialog.dart';
import 'package:bhakti/features/home/widgets/srimad_bhagavatha_section.dart';
import 'package:bhakti/repositories/song_repository.dart';
import 'package:bhakti/services/audio/audio_player_service.dart';
import 'package:bhakti/services/audio/bhagavatam_speech_engine.dart';
import 'package:bhakti/services/firebase/firestore_service.dart';
import 'package:bhakti/services/preferences/preferences_service.dart';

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
  });
}
