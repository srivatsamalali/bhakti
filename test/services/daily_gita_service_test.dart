import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhakti/core/constants/app_constants.dart';
import 'package:bhakti/services/wisdom/daily_gita_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      AppConstants.keySelectedLanguage: AppConstants.langKannada,
    });
  });

  group('DailyBhagavadGitaService Language & Shloka Tests', () {
    test('getInitialVerseForNumber returns valid initial verse with Kannada meaning', () {
      final verse = DailyBhagavadGitaService.getInitialVerseForNumber(5);
      expect(verse.chapter, equals(1));
      expect(verse.verse, equals(5));
      expect(verse.getMeaning('kn'), isNotEmpty);
      expect(verse.getMeaning('kn'), equals('ದೈವಿಕ ಭಗವದ್ಗೀತೆ ಜ್ಞಾನ...'));
    });

    test('getMeaning returns requested language when available', () {
      const verse = BhagavadGitaVerse(
        id: 'bg_1_5',
        chapter: 1,
        verse: 5,
        chapterName: {'kn': 'ಅರ್ಜುನ ವಿಷಾದ ಯೋಗ', 'en': 'Arjuna Vishada Yoga'},
        theme: {'kn': 'ಪವಿತ್ರ ಶ್ಲೋಕ 5', 'en': 'Sacred Shloka 5'},
        sanskrit: 'ॐ श्रीपरमात्मने नमः',
        verseByLang: {'sa': 'ॐ श्रीपरमात्मने नमः', 'kn': 'ಓಂ ಶ್ರೀಪರಮಾತ್ಮನೇ ನಮಃ'},
        meaningByLang: {
          'en': 'English divine meaning',
          'kn': 'ಕನ್ನಡ ದೈವಿಕ ಭಾವಾರ್ಥ',
        },
      );

      expect(verse.getMeaning('kn'), equals('ಕನ್ನಡ ದೈವಿಕ ಭಾವಾರ್ಥ'));
      expect(verse.getMeaning('en'), equals('English divine meaning'));
      expect(verse.getMeaning('te'), equals('English divine meaning')); // Falls back to en
    });

    test('fetchShlokaForNumber uses selected language when targetLang is omitted', () async {
      final verse = await DailyBhagavadGitaService.fetchShlokaForNumber(1);
      expect(verse.chapter, equals(1));
      expect(verse.verse, equals(1));
      // Curated or fetched verse has Kannada meaning
      expect(verse.getMeaning('kn'), isNotEmpty);
    });
  });
}
