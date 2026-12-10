import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhakti/core/constants/app_constants.dart';
import 'package:bhakti/services/wisdom/srimad_bhagavatam_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      AppConstants.keySelectedLanguage: AppConstants.langKannada,
    });
  });

  group('SrimadBhagavatamService Tests', () {
    test('Contains all 12 Skandhas with canonical Vedic metadata', () {
      expect(SrimadBhagavatamService.skandhas.length, equals(12));

      // Test Skandha 1 - Adhikara
      final sk1 = SrimadBhagavatamService.getSkandha(1)!;
      expect(sk1.number, equals(1));
      expect(sk1.totalAdhyayas, equals(19));
      expect(sk1.getName('kn'), contains('ಪ್ರಥಮ ಸ್ಕಂಧ'));
      expect(sk1.sanskritName, contains('अधिकार लीला'));

      // Test Skandha 10 - Nirodha / Krishna Leela
      final sk10 = SrimadBhagavatamService.getSkandha(10)!;
      expect(sk10.number, equals(10));
      expect(sk10.totalAdhyayas, equals(90));
      expect(sk10.getName('kn'), contains('ದಶಮ ಸ್ಕಂಧ'));
      expect(sk10.getTheme('kn'), contains('ಶ್ರೀಕೃಷ್ಣ'));

      // Test Skandha 12 - Ashraya / Mahatmya
      final sk12 = SrimadBhagavatamService.getSkandha(12)!;
      expect(sk12.number, equals(12));
      expect(sk12.totalAdhyayas, equals(13));
    });

    test('getTodayShloka returns an authentic Bhagavatam shloka with Kannada text and meaning', () {
      final shloka = SrimadBhagavatamService.getTodayShloka();
      expect(shloka.sanskrit, isNotEmpty);
      expect(shloka.getVerse('kn'), isNotEmpty);
      expect(shloka.getMeaning('kn'), isNotEmpty);
      expect(shloka.skandha, inInclusiveRange(1, 12));
    });

    test('Curated shlokas include Chatushloki, Gajendra Moksha, Gopi Gita, and Phala Shruti', () {
      final shlokas = SrimadBhagavatamService.curatedShlokas;
      expect(shlokas.length, greaterThanOrEqualTo(10));

      final chatushloki = shlokas.where((s) => s.skandha == 2 && s.adhyaya == 9).toList();
      expect(chatushloki.length, equals(4)); // 2.9.33 - 2.9.36

      final gajendra = shlokas.where((s) => s.skandha == 8 && s.adhyaya == 3).toList();
      expect(gajendra, isNotEmpty);

      final gopiGita = shlokas.where((s) => s.skandha == 10 && s.adhyaya == 31).toList();
      expect(gopiGita, isNotEmpty);

      final phalaShruti = shlokas.where((s) => s.skandha == 12 && s.adhyaya == 13).toList();
      expect(phalaShruti, isNotEmpty);
    });

    test('fetchShloka returns requested verse with target language resolution', () async {
      final shloka = await SrimadBhagavatamService.fetchShloka(
        skandha: 2,
        adhyaya: 9,
        verse: 33,
        targetLang: 'kn',
      );
      expect(shloka.skandha, equals(2));
      expect(shloka.adhyaya, equals(9));
      expect(shloka.verse, equals(33));
      expect(shloka.getMeaning('kn'), contains('ಸೃಷ್ಟಿಗೆ ಮುಂಚೆ ಕೇವಲ ನಾನೊಬ್ಬನೇ ಇದ್ದೆನು'));
    });

    test('filterShlokas matches queries across Sanskrit, meaning, and significance', () {
      final sk2Shlokas = SrimadBhagavatamService.getShlokasForSkandha(2);
      final filtered = SrimadBhagavatamService.filterShlokas(sk2Shlokas, 'Chatushloki', 'en');
      expect(filtered, isNotEmpty);

      final emptyFilter = SrimadBhagavatamService.filterShlokas(sk2Shlokas, 'nonexistent_xyz', 'en');
      expect(emptyFilter, isEmpty);
    });

    test('parseChapterJson handles remote chapter schema, verse ranges, and curated merge', () {
      final parsed = SrimadBhagavatamService.parseChapterJson(
        skandha: 1,
        adhyaya: 1,
        items: [
          {
            'verse': '1',
            'devanagari': 'Remote 1',
            'english_devnagari': 'Remote 1 IAST',
            'translation': 'Remote translation',
          },
          {
            'verse': '4-5',
            'devanagari': 'नैमिषेऽनिमिषक्षेत्रे',
            'english_devnagari': 'naimiṣe ’nimiṣa-kṣetre',
            'translation': 'Once upon a time in Naimisaranya...',
          },
        ],
      );

      // Verse 1 should keep the handcrafted curated verse with Kannada meaning
      final v1 = parsed.firstWhere((v) => v.verse == 1);
      expect(v1.getMeaning('kn'), isNotEmpty);

      // Verse range 4-5 should be parsed with significance label
      final v4 = parsed.firstWhere((v) => v.verse == 4);
      expect(v4.significance, equals('Verses 4-5'));
      expect(v4.getMeaning('en'), contains('Naimisaranya'));
    });

    test('fetchAdhyayaShlokas fetches remote chapter JSON and caches in SharedPreferences', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode([
            {
              'verse': '1',
              'devanagari': 'श्रीशुक उवाच',
              'english_devnagari': 'śrī-śuka uvāca',
              'translation': 'Sri Sukadeva Gosvami said...',
            },
          ]),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final shlokas = await SrimadBhagavatamService.fetchAdhyayaShlokas(
        skandha: 3,
        adhyaya: 2,
        client: mockClient,
      );
      expect(shlokas.length, equals(1));
      expect(shlokas.first.sanskrit, equals('श्रीशुक उवाच'));
      expect(shlokas.first.getMeaning('en'), contains('Sukadeva'));

      // Verify persistence in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('bhagavatam_chapter_v1_3_2'), isNotNull);
    });
  });
}

