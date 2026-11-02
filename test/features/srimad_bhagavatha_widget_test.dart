import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhakti/core/constants/app_constants.dart';
import 'package:bhakti/features/bhagavata/bhagavatam_screen.dart';
import 'package:bhakti/features/home/widgets/srimad_bhagavatha_section.dart';
import 'package:bhakti/services/audio/bhagavatam_speech_engine.dart';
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
  });
}
