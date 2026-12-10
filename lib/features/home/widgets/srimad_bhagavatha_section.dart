import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/temple_theme.dart';
import '../../../services/preferences/preferences_service.dart';
import '../../../services/wisdom/srimad_bhagavatam_service.dart';
import '../../../widgets/sacred_filigree_border.dart';
import '../../bhagavata/bhagavatam_screen.dart';

/// Compact, royal sanctum tile on the Home page for "Sri mad-bhagavatha".
/// Seamlessly matches DailyPanchangaCard & DailyShlokaCard styling.
/// Tapping anywhere on the tile navigates directly to the full BhagavatamScreen
/// (resuming the last-read Skandha bookmark if present).
class SrimadBhagavathaSection extends StatelessWidget {
  const SrimadBhagavathaSection({super.key});

  static String _localizedTitle(String lang) {
    switch (lang) {
      case 'kn':
        return 'ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾಪುರಾಣ';
      case 'te':
        return 'శ్రీమద్భాగవత మహాపురాణము';
      case 'hi':
      case 'mr':
        return 'श्रीमद्भागवत महापुराण';
      case 'ta':
        return 'ஸ்ரீமத் பாகவத மகாபுராணம்';
      case 'ml':
        return 'ശ്രീമദ്ഭാഗവത മഹാപുരാണം';
      default:
        return 'Sri Mad-Bhagavatha';
    }
  }

  static String _localizedSubtitle(String lang) {
    switch (lang) {
      case 'kn':
        return 'ದ್ವಾದಶ ಸ್ಕಂಧಗಳು • ೩೩೫ ಅಧ್ಯಾಯಗಳು • ೧೮,೦೦೦ ಶ್ಲೋಕಗಳು';
      case 'te':
        return 'ద్వాదశ స్కంధములు • 335 అధ్యాయాలు • 18,000 శ్లోకాలు';
      case 'hi':
      case 'mr':
        return 'द्वादश स्कन्ध • ३३५ अध्याय • १८,००० श्लोक';
      case 'ta':
        return '12 ஸ்கந்தங்கள் • 335 அத்தியாயங்கள் • 18,000 சுலோகங்கள்';
      case 'ml':
        return '12 സ്കന്ധങ്ങൾ • 335 അധ്യായങ്ങൾ • 18,000 ശ്ലോകങ്ങൾ';
      default:
        return '12 Skandhas • 335 Adhyayas • 18,000 Verses';
    }
  }

  static String _localizedHintPrefix(String lang) {
    switch (lang) {
      case 'kn':
        return 'ಇಂದಿನ ಪಾರಾಯಣ';
      case 'te':
        return 'నేటి పారాయణం';
      case 'hi':
      case 'mr':
        return 'आज का पारायण';
      case 'ta':
        return 'இன்றைய பாராயணம்';
      case 'ml':
        return 'ഇന്നത്തെ പാരായണം';
      default:
        return 'Today’s Parayana';
    }
  }

  static String _localizedAction(String lang) {
    switch (lang) {
      case 'kn':
        return 'ದರ್ಶನ';
      case 'te':
        return 'దర్శనం';
      case 'hi':
      case 'mr':
        return 'दर्शन';
      case 'ta':
        return 'தரிசனம்';
      case 'ml':
        return 'ദർശനം';
      default:
        return 'Open';
    }
  }

  static String _localizedResumeLabel(String lang, int skandha, int? adhyaya) {
    final hasCh = adhyaya != null && adhyaya > 0;
    switch (lang) {
      case 'kn':
        return hasCh ? 'ಮುಂದುವರಿಸಿ: ಸ್ಕಂಧ $skandha • ಅಧ್ಯಾಯ $adhyaya' : 'ಮುಂದುವರಿಸಿ: ಸ್ಕಂಧ $skandha';
      case 'te':
        return hasCh ? 'కొనసాగించు: స్కంధం $skandha • అధ్యాయం $adhyaya' : 'కొనసాగించు: స్కంధం $skandha';
      case 'hi':
      case 'mr':
        return hasCh ? 'जारी रखें: स्कन्ध $skandha • अध्याय $adhyaya' : 'जारी रखें: स्कन्ध $skandha';
      case 'ta':
        return hasCh ? 'தொடரவும்: ஸ்கந்தம் $skandha • அத்தியாயம் $adhyaya' : 'தொடரவும்: ஸ்கந்தம் $skandha';
      case 'ml':
        return hasCh ? 'തുടരുക: സ്കന്ധം $skandha • അധ്യായം $adhyaya' : 'തുടരുക: സ്കന്ധം $skandha';
      default:
        return hasCh ? 'Continue: Canto $skandha • Ch. $adhyaya' : 'Continue: Canto $skandha';
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesService>();
    final currentLang = prefs.getSelectedLanguage();
    final bookmarkedSkandha = prefs.getBhagavatamLastSkandha();
    final bookmarkedAdhyaya = prefs.getBhagavatamLastAdhyaya();
    final templeTheme = TempleTheme.fromId(prefs.getTempleThemeId());
    final todayShloka = SrimadBhagavatamService.getTodayShloka();

    final title = _localizedTitle(currentLang);
    final subtitle = _localizedSubtitle(currentLang);
    final todayHint = todayShloka.significance ?? todayShloka.getReference(currentLang);
    final hintLine = bookmarkedSkandha != null
        ? _localizedResumeLabel(currentLang, bookmarkedSkandha, bookmarkedAdhyaya)
        : '${_localizedHintPrefix(currentLang)}: $todayHint';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFDF9),
            Color(0xFFFAF4E8),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: templeTheme.primaryColor.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: SacredCornerFiligreePainter(
          filigreeColor: templeTheme.accentGold.withOpacity(0.4),
          cornerSize: 18.0,
          strokeWidth: 1.2,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.mediumImpact();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BhagavatamScreen(
                    initialSkandha: bookmarkedSkandha ?? 1,
                    initialAdhyaya: bookmarkedAdhyaya,
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: templeTheme.heroGradient,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.6), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: templeTheme.primaryColor.withOpacity(0.28),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('📜', style: TextStyle(fontSize: 20)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: templeTheme.primaryColor,
                            letterSpacing: 0.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B584C),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Text(
                              bookmarkedSkandha != null ? '🔖 ' : '✨ ',
                              style: const TextStyle(fontSize: 10),
                            ),
                            Expanded(
                              child: Text(
                                hintLine,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFB8860B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(
                      color: templeTheme.primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: templeTheme.accentGold.withOpacity(0.4), width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _localizedAction(currentLang),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: templeTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 11,
                          color: templeTheme.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
