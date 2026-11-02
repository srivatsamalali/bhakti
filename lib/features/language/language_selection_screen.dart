import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_typography.dart';
import '../../core/localization/app_strings.dart';
import '../../models/language_model.dart';
import '../../services/analytics/analytics_service.dart';
import '../../services/notifications/devotional_reminder_service.dart';
import '../../services/preferences/preferences_service.dart';
import '../../widgets/sacred_back_button.dart';
import '../../widgets/sacred_geometry_watermark.dart';
import '../main_navigation_shell.dart';

class LanguageSelectionScreen extends StatefulWidget {
  final bool isInitialLaunch;

  const LanguageSelectionScreen({super.key, this.isInitialLaunch = false});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  late String _selectedCode;

  @override
  void initState() {
    super.initState();
    final prefs = context.read<PreferencesService>();
    _selectedCode = prefs.getSelectedLanguage();
  }

  Future<void> _saveAndProceed(String code) async {
    final prefs = context.read<PreferencesService>();
    await prefs.setSelectedLanguage(code);
    await prefs.setFirstLaunchComplete();
    AnalyticsService.instance.logLanguageSelected(code);

    try {
      final reminders = context.read<DevotionalReminderService>();
      await reminders.scheduleSmartDevotionalNotifications(code);
    } catch (_) {}

    if (!mounted) return;

    if (widget.isInitialLaunch) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationShell()),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  String _trSelected(String key) {
    return AppStrings.localizedValues[_selectedCode]?[key] ??
        AppStrings.localizedValues['en']?[key] ??
        key;
  }

  @override
  Widget build(BuildContext context) {
    final titleText = _trSelected('selectLanguage');
    final subtitleText = _trSelected('selectLanguageSubtitle');
    final continueBtnText = _trSelected('continueButton');

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: widget.isInitialLaunch
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              automaticallyImplyLeading: false,
              leadingWidth: 96,
              leading: const SacredBackButton(),
              title: Text(
                titleText,
                style: const TextStyle(
                  color: Color(0xFF7A1C28),
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
              elevation: 0,
            ),
      body: Stack(
        children: [
          // Background Sacred Geometry Watermark
          const Positioned.fill(
            child: Center(
              child: SacredGeometryWatermark(
                size: 380,
                color: Color(0xFFD4AF37),
                opacity: 0.08,
                animateSlowRotation: true,
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.isInitialLaunch) ...[
                    const SizedBox(height: 16),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF7A1C28).withOpacity(0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(40),
                          child: Image.asset(
                            'assets/images/app_icon.png',
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      titleText,
                      style: AppTypography.displayLarge.copyWith(
                        fontSize: 24,
                        color: const Color(0xFF7A1C28),
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitleText,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.5,
                        color: const Color(0xFF6B584C),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 2-Column Grid of Devotional Language Tiles
                  Expanded(
                    child: GridView.builder(
                      itemCount: LanguageModel.supported.length,
                      physics: const BouncingScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.18,
                      ),
                      itemBuilder: (context, index) {
                        final lang = LanguageModel.supported[index];
                        final isSelected = lang.code == _selectedCode;

                        return InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _selectedCode = lang.code;
                            });
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF7A1C28) : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFD4AF37)
                                    : const Color(0xFFE8DCC8),
                                width: isSelected ? 2.0 : 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isSelected
                                      ? const Color(0xFF7A1C28).withOpacity(0.3)
                                      : const Color(0xFFC8A050).withOpacity(0.08),
                                  blurRadius: isSelected ? 12 : 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Top Row: Script Medallion & Checkmark
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: isSelected
                                            ? const LinearGradient(
                                                colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                                              )
                                            : const LinearGradient(
                                                colors: [Color(0xFFFAF4EB), Color(0xFFF3EDE4)],
                                              ),
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFFFFE082)
                                              : const Color(0xFFE8DCC8),
                                          width: 1,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        lang.scriptSymbol,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? const Color(0xFF7A1C28)
                                              : const Color(0xFF7A1C28),
                                        ),
                                      ),
                                    ),
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSelected
                                            ? const Color(0xFFFFD54F)
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFFFFD54F)
                                              : const Color(0xFFC8A050).withOpacity(0.4),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: isSelected
                                          ? const Icon(
                                              Icons.check_rounded,
                                              color: Color(0xFF7A1C28),
                                              size: 16,
                                            )
                                          : null,
                                    ),
                                  ],
                                ),

                                // Bottom Labels: Native & English
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lang.nativeName,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? Colors.white : const Color(0xFF2B1810),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      lang.englishName,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: isSelected
                                            ? const Color(0xFFFFE082)
                                            : const Color(0xFF8C6D3B),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Confirm / Continue Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        _saveAndProceed(_selectedCode);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7A1C28),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                          side: const BorderSide(color: Color(0xFFD4AF37), width: 1.2),
                        ),
                        elevation: 4,
                      ),
                      child: Text(
                        continueBtnText,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
