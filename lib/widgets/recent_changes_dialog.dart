import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../services/preferences/preferences_service.dart';
import '../services/update/recent_changes_service.dart';
import 'deepam_loader.dart';

class RecentChangesDialog extends StatelessWidget {
  final RecentChangesModel changes;

  const RecentChangesDialog({super.key, required this.changes});

  static Future<void> show(BuildContext context, {required RecentChangesModel changes}) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Recent Changes',
      barrierColor: Colors.black.withOpacity(0.75),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, anim1, anim2) => RecentChangesDialog(changes: changes),
      transitionBuilder: (ctx, anim1, anim2, child) {
        final curve = CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curve),
          child: FadeTransition(
            opacity: curve,
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.read<PreferencesService>();
    final langCode = prefs.getSelectedLanguage();

    final title = changes.getTitle(langCode);
    final changeItems = changes.getChanges(langCode);
    final versionStr = changes.versionName.isNotEmpty ? changes.versionName : changes.version;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 36),
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 620),
        decoration: BoxDecoration(
          color: const Color(0xFF1E0B0A), // Deep temple maroon base
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.goldDark.withOpacity(0.6),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.goldDark.withOpacity(0.25),
              blurRadius: 30,
              spreadRadius: 2,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Banner with Deepam and Glow
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.maroonLight.withOpacity(0.9),
                        const Color(0xFF1E0B0A),
                      ],
                    ),
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.goldDark.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      const DeepamLoader(size: 64, showAura: true, showRays: false),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.goldLight,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.goldDark.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.goldDark.withOpacity(0.4),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'ಆವೃತ್ತಿ • Version $versionStr',
                          style: TextStyle(
                            color: AppColors.goldLight.withOpacity(0.9),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Changes List (Elder-friendly, large text & high readability)
                Flexible(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                    shrinkWrap: true,
                    itemCount: changeItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final itemText = changeItems[index];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.goldDark.withOpacity(0.2),
                              border: Border.all(
                                color: AppColors.goldDark.withOpacity(0.5),
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.spa_rounded,
                              size: 15,
                              color: AppColors.goldLight,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              itemText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                height: 1.45,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Bottom Action Button
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF170807),
                    border: Border(
                      top: BorderSide(
                        color: AppColors.goldDark.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.goldDark,
                            foregroundColor: Colors.black,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            langCode == 'kn'
                                ? 'ಸರಿ, ಮುಂದುವರಿಯಿರಿ'
                                : (langCode == 'hi'
                                    ? 'ठीक है, आगे बढ़ें'
                                    : (langCode == 'te'
                                        ? 'సరే, ముందుకు సాగండి'
                                        : (langCode == 'ta' ? 'சரி, தொடரவும்' : 'Got it, Continue'))),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
