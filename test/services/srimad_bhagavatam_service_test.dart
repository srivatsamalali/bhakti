import 'package:flutter_test/flutter_test.dart';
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
  });
}

