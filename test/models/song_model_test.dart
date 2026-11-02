import 'package:flutter_test/flutter_test.dart';
import 'package:bhakti/models/song_model.dart';
import 'package:bhakti/models/category_model.dart';
import 'package:bhakti/models/language_model.dart';
import 'package:bhakti/models/deity_model.dart';

void main() {
  group('SongModel Tests', () {
    test('Serializes to and from JSON correctly', () {
      final song = SongModel(
        id: 'test_1',
        title: 'Lalitha Sahasranamam',
        titleLocalized: {
          'en': 'Lalitha Sahasranamam',
          'kn': 'ಲಲಿತಾ ಸಹಸ್ರನಾಮ',
          'hi': 'ललिता सहस्रनाम',
        },
        language: 'kn',
        categoryId: 'sahasranamam',
        categoryName: 'Sahasranamam',
        deity: 'Goddess Lalitha',
        deityLocalized: {
          'en': 'Goddess Lalitha',
          'kn': 'ಶ್ರೀ ಲಲಿತಾ ದೇವಿ',
        },
        description: 'Sacred hymn of 1000 names',
        artist: 'Traditional Vedic Chants',
        album: 'Divine Mother',
        imageUrl: 'assets/images/lalitha_sahasranamam.jpg',
        audioUrl: 'https://example.com/lalitha.mp3',
        duration: 1800,
        lyrics: 'Om Sri Matre Namah',
        published: true,
      );

      final json = song.toJson();
      expect(json['id'], 'test_1');
      expect(json['title'], 'Lalitha Sahasranamam');
      expect(json['duration'], 1800);

      final restored = SongModel.fromJson(json);
      expect(restored.id, song.id);
      expect(restored.title, song.title);
      expect(restored.getLocalizedTitle('kn'), 'ಲಲಿತಾ ಸಹಸ್ರನಾಮ');
      expect(restored.getLocalizedDeity('kn'), 'ಶ್ರೀ ಲಲಿತಾ ದೇವಿ');
      expect(restored.formattedDuration, '30:00');
    });

    test('CategoryModel handles localized names', () {
      final category = CategoryModel(
        id: 'stotras',
        name: {
          'en': 'Stotras',
          'kn': 'ಸ್ತೋತ್ರಗಳು',
          'hi': 'स्तोत्र',
        },
        icon: 'temple',
        order: 1,
      );

      expect(category.getLocalizedName('kn'), 'ಸ್ತೋತ್ರಗಳು');
      expect(category.getLocalizedName('hi'), 'स्तोत्र');
      expect(category.getLocalizedName('ta'), 'Stotras'); // Fallback to en
    });

    test('LanguageModel contains all 7 supported sacred languages', () {
      expect(LanguageModel.supported.length, 7);
      final codes = LanguageModel.supported.map((l) => l.code).toList();
      expect(codes, containsAll(['kn', 'te', 'en', 'hi', 'ta', 'ml', 'mr']));
    });

    test('DeityModel accurately bifurcates songs without cross-contamination', () {
      final ganeshaDeity = DeityModel.defaultDeities.firstWhere((d) => d.id == 'ganesha');
      final vishnuDeity = DeityModel.defaultDeities.firstWhere((d) => d.id == 'vishnu');
      final parvatiDeity = DeityModel.defaultDeities.firstWhere((d) => d.id == 'parvati');

      expect(vishnuDeity.imageAsset, 'assets/images/deities/vishnu.jpg');

      final sampleSongs = [
        SongModel(
          id: '1',
          title: 'Ganapati Mantra',
          language: 'kn',
          categoryId: 'mantras',
          deity: 'Lord Ganesha',
          description: 'Ganesha prayer',
          imageUrl: '',
          audioUrl: '',
          duration: 100,
        ),
        SongModel(
          id: '2',
          title: 'Sri Lalitha Sahasranama Stotram',
          language: 'kn',
          categoryId: 'stotras',
          deity: 'Goddess Lalitha',
          description: 'Lalitha Sahasranama',
          imageUrl: '',
          audioUrl: '',
          duration: 800,
          lyrics: 'ಓಮ್ ಅಸ್ಯ ಶ್ರೀ ಲಲಿತಾ ದಿವ್ಯ ಸಹಸ್ರನಾಮ ಗಣೇಶಮಾತಾ', // Contains 'ಗಣೇಶ' in lyrics
        ),
        SongModel(
          id: '3',
          title: 'Sri Vishnu Sahasranama Stotra',
          language: 'kn',
          categoryId: 'stotras',
          deity: 'Sri Vishnu',
          description: 'Vishnu Sahasranama',
          imageUrl: '',
          audioUrl: '',
          duration: 900,
          lyrics: 'ಶುಕ್ಲಾಂಬರಧರಂ ವಿಷ್ಣುಂ ಸರ್ವವಿಘ್ನೋಪಶಾಂತಯೇ ಗಣೇಶ', // Contains 'ಗಣೇಶ' in lyrics
        ),
      ];

      final ganeshaMatches = ganeshaDeity.filterSongs(sampleSongs);
      expect(ganeshaMatches.length, 1);
      expect(ganeshaMatches.first.title, 'Ganapati Mantra');

      final vishnuMatches = vishnuDeity.filterSongs(sampleSongs);
      expect(vishnuMatches.length, 1);
      expect(vishnuMatches.first.title, 'Sri Vishnu Sahasranama Stotra');

      final parvatiMatches = parvatiDeity.filterSongs(sampleSongs);
      expect(parvatiMatches.length, 1);
      expect(parvatiMatches.first.title, 'Sri Lalitha Sahasranama Stotram');
    });
  });
}
