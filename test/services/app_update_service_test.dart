import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhakti/services/preferences/preferences_service.dart';
import 'package:bhakti/services/update/recent_changes_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RecentChangesService Tests', () {
    late PreferencesService prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await PreferencesService.create();
    });

    test('Loads recent changes from bundled JSON asset and provides localized text', () async {
      final sampleJson = {
        'version': '1.0.37+111',
        'version_name': '1.0.37',
        'build_number': 111,
        'release_date': '2026-10-27',
        'title': "What's New in Bhakti",
        'localized_titles': {
          'kn': 'ಭಕ್ತಿ ಆ್ಯಪ್‌ನಲ್ಲಿ ಹೊಸದೇನಿದೆ?',
          'en': "What's New in Bhakti"
        },
        'changes': [
          'Automatic In-App Updates',
          'Devotional Audio Enhancements'
        ],
        'localized_changes': {
          'kn': [
            'ಸ್ವಯಂಚಾಲಿತ ಆ್ಯಪ್ ಅಪ್‌ಡೇಟ್',
            'ಭಕ್ತಿ ಗೀತೆಗಳ ಆಲಿಸುವಿಕೆಯಲ್ಲಿ ಸುಧಾರಣೆ'
          ],
          'en': [
            'Automatic In-App Updates',
            'Devotional Audio Enhancements'
          ]
        }
      };

      final model = RecentChangesModel.fromJson(sampleJson);
      expect(model.version, '1.0.37+111');
      expect(model.versionName, '1.0.37');
      expect(model.buildNumber, 111);

      // Kannada localization
      expect(model.getTitle('kn'), 'ಭಕ್ತಿ ಆ್ಯಪ್‌ನಲ್ಲಿ ಹೊಸದೇನಿದೆ?');
      expect(model.getChanges('kn').length, 2);
      expect(model.getChanges('kn')[0], 'ಸ್ವಯಂಚಾಲಿತ ಆ್ಯಪ್ ಅಪ್‌ಡೇಟ್');

      // English fallback
      expect(model.getTitle('en'), "What's New in Bhakti");
      expect(model.getChanges('en')[0], 'Automatic In-App Updates');

      // Unspecified language fallback to default changes
      expect(model.getTitle('fr'), "What's New in Bhakti");
      expect(model.getChanges('fr')[0], 'Automatic In-App Updates');
    });

    test('PreferencesService tracks last seen app version accurately', () async {
      expect(prefs.getLastSeenAppVersion(), isNull);

      await prefs.setLastSeenAppVersion('1.0.37+111');
      expect(prefs.getLastSeenAppVersion(), '1.0.37+111');

      await prefs.setLastSeenAppVersion('1.0.38+112');
      expect(prefs.getLastSeenAppVersion(), '1.0.38+112');
    });
  });
}
