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
/// Tapping anywhere on the tile navigates directly to the full BhagavatamScreen.
class SrimadBhagavathaSection extends StatelessWidget {
  const SrimadBhagavathaSection({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesService>();
    final currentLang = prefs.getSelectedLanguage();
    final templeTheme = TempleTheme.fromId(prefs.getTempleThemeId());
    final todayShloka = SrimadBhagavatamService.getTodayShloka();

    final title = currentLang == 'kn'
        ? 'ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾಪುರಾಣ'
        : currentLang == 'te'
            ? 'శ్రీమద్భాగవత మహాపురాణము'
            : currentLang == 'hi'
                ? 'श्रीमद्भागवत महापुराण'
                : currentLang == 'ta'
                    ? 'ஸ்ரீமத் பாகவத மகாபுராணம்'
                    : 'Sri Mad-Bhagavatha';

    final subtitle = currentLang == 'kn'
        ? 'ದ್ವಾದಶ ಸ್ಕಂಧಗಳು • ೩೩೫ ಅಧ್ಯಾಯಗಳು • ೧೮,೦೦೦ ಶ್ಲೋಕಗಳು'
        : currentLang == 'te'
            ? 'ద్వాదశ స్కంధములు • 335 అధ్యాయాలు'
            : currentLang == 'hi'
                ? 'द्वादश स्कन्ध • ३३५ अध्याय'
                : '12 Skandhas • 335 Adhyayas • 18,000 Verses';

    final todayHint = todayShloka.significance ?? todayShloka.getReference(currentLang);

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
                  builder: (_) => const BhagavatamScreen(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // 1. Sacred Scripture Icon Pill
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

                  // 2. Title, Subtitle & Today's Highlight
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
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
                            ),
                          ],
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
                            const Text('✨ ', style: TextStyle(fontSize: 10)),
                            Expanded(
                              child: Text(
                                'ಇಂದಿನ ಪಾರಾಯಣ: $todayHint',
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

                  // 3. Navigation Arrow Pill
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
                          currentLang == 'kn' ? 'ದರ್ಶನ' : 'Open',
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
