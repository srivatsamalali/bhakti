import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../../../../core/theme/temple_theme.dart';
import '../../../../services/audio/bhagavatam_speech_engine.dart';
import '../../../../services/panchanga/panchanga_service.dart';
import '../../../../services/preferences/preferences_service.dart';
import '../../../widgets/moon_phase_dial.dart';
import '../../../widgets/sacred_filigree_border.dart';
import '../../wallpaper/sacred_wallpaper_generator_dialog.dart';
import 'sacred_luck_oracle_dialog.dart';
import 'special_day_modal_dialog.dart';
import '../../../../services/wisdom/special_day_intelligence_service.dart';
import '../../../../services/notifications/devotional_reminder_service.dart';

class DailyPanchangaCard extends StatefulWidget {
  const DailyPanchangaCard({super.key});

  @override
  State<DailyPanchangaCard> createState() => _DailyPanchangaCardState();
}

class _DailyPanchangaCardState extends State<DailyPanchangaCard> {
  bool _isExpanded = false;
  bool _isSpeakingPanchanga = false;
  String? _lastLang;
  int _activeSegment = 0; // 0: Today, 1: Calendar, 2: Rashi Chart
  int _selectedRashiIndex = 0;
  DateTime _calendarMonth = DateTime.now();
  Timer? _clockTimer;
  DateTime _clockTickNow = DateTime.now();

  @override
  void initState() {
    super.initState();
    BhagavatamSpeechEngine.instance.init();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _clockTickNow = DateTime.now();
        });
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final prefs = context.read<PreferencesService>();
      final lang = prefs.getSelectedLanguage();
      final panchangaService = context.read<PanchangaService>();
      panchangaService.setRegionId(prefs.getClockRegionId());
      panchangaService.getPanchangaForLanguage(lang);
      panchangaService.fetchLiveRashiBhavishya();
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    if (_isSpeakingPanchanga) {
      BhagavatamSpeechEngine.instance.stop();
    }
    super.dispose();
  }

  Future<void> _toggleSpeakPanchanga(PanchangaData data, String lang) async {
    HapticFeedback.lightImpact();
    if (_isSpeakingPanchanga) {
      await BhagavatamSpeechEngine.instance.stop();
      if (mounted) setState(() => _isSpeakingPanchanga = false);
      return;
    }

    final summary = PanchangaService.buildSpokenPanchangaSummary(data, lang);
    setState(() => _isSpeakingPanchanga = true);
    await BhagavatamSpeechEngine.instance.narrateMeaning(
      id: 'daily_panchanga_readout',
      meaningText: summary,
      targetLang: lang,
      bhava: BhavaEmotion.tattvaJnana,
      onComplete: () {
        if (mounted) setState(() => _isSpeakingPanchanga = false);
      },
    );
  }

  String _getText(String key, String lang) {
    if (lang == 'kn') {
      switch (key) {
        case 'tab_today': return 'ಇಂದು';
        case 'tab_calendar': return 'ಕ್ಯಾಲೆಂಡರ್';
        case 'tab_rashi': return 'ರಾಶಿ ಫಲ';
        case 'auspicious': return 'ಶುಭ ಕಾಲ';
        case 'inauspicious': return 'ರಾಹು / ಯಮಗಂಡ';
        case 'brahma': return 'ಬ್ರಹ್ಮ ಮುಹೂರ್ತ';
        case 'abhijit': return 'ಅಭಿಜಿತ್ ಮುಹೂರ್ತ';
        case 'rahu': return 'ರಾಹು ಕಾಲ';
        case 'yama': return 'ಯಮಗಂಡ';
        case 'gulika': return 'ಗುಳಿಕ ಕಾಲ';
        case 'festivals': return 'ಮುಂಬರುವ ಪವಿತ್ರ ವ್ರತಗಳು & ಹಬ್ಬಗಳು';
        case 'badge': return 'ಪಂಚಾಂಗ';
        case 'today': return 'ಇಂದು';
        case 'rashi_title': return 'ದೈನಂದಿನ ರಾಶಿ ಭವಿಷ್ಯ & ಕುಂಡಲಿ ಫಲ';
        case 'lucky_color': return 'ಶುಭ ಬಣ್ಣ';
        case 'lucky_num': return 'ಶುಭ ಸಂಖ್ಯೆ';
        case 'ruler': return 'ಅಧಿಪತಿ';
        case 'mantra': return 'ಮಂತ್ರ ಜಪ';
        case 'deity': return 'ಆರಾಧ್ಯ ದೇವತೆ';
        case 'tithi': return 'ತಿಥಿ';
        case 'paksha': return 'ಪಕ್ಷ';
        case 'nakshatra': return 'ನಕ್ಷತ್ರ';
        case 'live_sync': return 'ಲೈವ್ ಪಂಚಾಂಗ ಸಿಂಕ್';
        case 'notify_me': return 'ಅಧಿಸೂಚನೆ';
        case 'notif_sent': return '🔔 ಇಂದಿನ ವಿಶೇಷತೆ ಮತ್ತು ಪೂಜಾ ಅಧಿಸೂಚನೆ ಕಳುಹಿಸಲಾಗಿದೆ!';
        case 'muhurta_remind_sent': return '🔔 ಶುಭ ಮುಹೂರ್ತದ ಜ್ಞಾಪನೆ ಹೊಂದಿಸಲಾಗಿದೆ!';
      }
    } else if (lang == 'hi') {
      switch (key) {
        case 'tab_today': return 'आज';
        case 'tab_calendar': return 'कैलेंडर';
        case 'tab_rashi': return 'राशिफल';
        case 'auspicious': return 'शुभ मुहूर्त';
        case 'inauspicious': return 'राहुकाल / यमगंड';
        case 'brahma': return 'ब्रह्म मुहूर्त';
        case 'abhijit': return 'अभिजित मुहूर्त';
        case 'rahu': return 'राहुकाल';
        case 'yama': return 'यमगंड';
        case 'gulika': return 'गुलिक काल';
        case 'festivals': return 'आगामी पावन व्रत एवं त्यौहार';
        case 'badge': return 'पंचांग';
        case 'today': return 'आज';
        case 'rashi_title': return 'दैनिक राशिफल एवं कुण्डली मार्गदर्शन';
        case 'lucky_color': return 'शुभ रंग';
        case 'lucky_num': return 'शुभ अंक';
        case 'ruler': return 'स्वामी ग्रह';
        case 'mantra': return 'दैनिक मंत्र';
        case 'deity': return 'आराध्य देवता';
        case 'tithi': return 'तिथि';
        case 'paksha': return 'पक्ष';
        case 'nakshatra': return 'नक्षत्र';
        case 'live_sync': return 'लाइव पंचांग सिंक';
        case 'notify_me': return 'स्मरण';
        case 'notif_sent': return '🔔 आज की विशेषता एवं पूजन की सूचना भेज दी गई है!';
        case 'muhurta_remind_sent': return '🔔 शुभ मुहूर्त का स्मरण सेट कर दिया गया है!';
      }
    } else if (lang == 'ta') {
      switch (key) {
        case 'tab_today': return 'இன்று';
        case 'tab_calendar': return 'நாட்காட்டி';
        case 'tab_rashi': return 'ராசி பலன்';
        case 'auspicious': return 'சுப காலம்';
        case 'inauspicious': return 'ராகு / எமகண்டம்';
        case 'brahma': return 'பிரம்ம முகூர்த்தம்';
        case 'abhijit': return 'அபிஜித் முகூர்த்தம்';
        case 'rahu': return 'ராகு காலம்';
        case 'yama': return 'எமகண்டம்';
        case 'gulika': return 'குளிகை காலம்';
        case 'festivals': return 'வரவிருக்கும் புனித விரதங்கள் & பண்டிகைகள்';
        case 'badge': return 'பஞ்சாங்கம்';
        case 'today': return 'இன்று';
        case 'rashi_title': return 'தினசரி ராசி பலன்கள்';
        case 'lucky_color': return 'அதிர்ஷ்ட நிறம்';
        case 'lucky_num': return 'அதிர்ஷ்ட எண்';
        case 'ruler': return 'அதிபதி கிரகம்';
        case 'mantra': return 'மந்திரம்';
        case 'deity': return 'வழிபாட்டு தெய்வம்';
        case 'tithi': return 'திதி';
        case 'paksha': return 'பக்ஷம்';
        case 'nakshatra': return 'நட்சத்திரம்';
        case 'live_sync': return 'நேரலை பஞ்சாங்கம்';
        case 'notify_me': return 'நினைவூட்டல்';
        case 'notif_sent': return '🔔 இன்றைய சிறப்பு மற்றும் பூஜை அறிவிப்பு அனுப்பப்பட்டது!';
        case 'muhurta_remind_sent': return '🔔 சுப முகூர்த்த நினைவூட்டல் அமைக்கப்பட்டது!';
      }
    } else if (lang == 'ml') {
      switch (key) {
        case 'tab_today': return 'ഇന്ന്';
        case 'tab_calendar': return 'കലണ്ടർ';
        case 'tab_rashi': return 'രാശിഫലം';
        case 'auspicious': return 'ശുഭ സമയം';
        case 'inauspicious': return 'രാഹുകാലം / യമഗണ്ഡം';
        case 'brahma': return 'ബ്രഹ്മമുഹൂർത്തം';
        case 'abhijit': return 'അഭിജിത് മുഹൂർത്തം';
        case 'rahu': return 'രാഹുകാലം';
        case 'yama': return 'യമഗണ്ഡം';
        case 'gulika': return 'ഗുളിക കാലം';
        case 'festivals': return 'വരാനിരിക്കുന്ന പവിത്ര വ്രതങ്ങളും ഉത്സവങ്ങളും';
        case 'badge': return 'പഞ്ചാംഗം';
        case 'today': return 'ഇന്ന്';
        case 'rashi_title': return 'ദിവസേനയുള്ള രാശിഫലം';
        case 'lucky_color': return 'ഭാഗ്യ നിറം';
        case 'lucky_num': return 'ഭാഗ്യ സംഖ്യ';
        case 'ruler': return 'അധിപൻ';
        case 'mantra': return 'മന്ത്രം';
        case 'deity': return 'ആരാധ്യ ദേവൻ';
        case 'tithi': return 'തിഥി';
        case 'paksha': return 'പക്ഷം';
        case 'nakshatra': return 'നക്ഷത്രം';
        case 'live_sync': return 'തത്സമയ പഞ്ചാംഗം';
        case 'notify_me': return 'അറിയിപ്പ്';
        case 'notif_sent': return '🔔 ഇന്നത്തെ വിശേഷതയുടെയും പൂജയുടെയും അറിയിപ്പ് അയച്ചു!';
        case 'muhurta_remind_sent': return '🔔 ശുഭ മുഹൂർത്ത ഓർമ്മപ്പെടുത്തൽ സജ്ജമാക്കി!';
      }
    } else if (lang == 'te') {
      switch (key) {
        case 'tab_today': return 'ఈ రోజు';
        case 'tab_calendar': return 'క్యాలెండర్';
        case 'tab_rashi': return 'రాశి ఫలాలు';
        case 'auspicious': return 'శుభ సమయం';
        case 'inauspicious': return 'రాహుకాలం / యమగండం';
        case 'brahma': return 'బ్రహ్మ ముహూర్తం';
        case 'abhijit': return 'అభిజిత్ ముహూర్తం';
        case 'rahu': return 'రాహు కాలం';
        case 'yama': return 'యమగండం';
        case 'gulika': return 'గుళిక కాలం';
        case 'festivals': return 'రాబోయే పవిత్ర వ్రతాలు & పండుగలు';
        case 'badge': return 'పంచాంగం';
        case 'today': return 'ఈ రోజు';
        case 'rashi_title': return 'దైనందిన రాశి ఫలాలు & కుండలి మార్గదర్శనం';
        case 'lucky_color': return 'శుభ రంగు';
        case 'lucky_num': return 'శుభ సంఖ్య';
        case 'ruler': return 'అధిపతి';
        case 'mantra': return 'మంత్ర జపం';
        case 'deity': return 'ఆరాధ్య దైవం';
        case 'tithi': return 'తిథి';
        case 'paksha': return 'పక్షం';
        case 'nakshatra': return 'నక్షత్రం';
        case 'live_sync': return 'లైవ్ పంచాంగ సింక్';
        case 'notify_me': return 'గుర్తుచేయి';
        case 'notif_sent': return '🔔 నేటి విశిష్టత & పూజ నోటిఫికేషన్ పంపబడింది!';
        case 'muhurta_remind_sent': return '🔔 శుభ ముహూర్త రిమైండర్ సెట్ చేయబడింది!';
      }
    }

    switch (key) {
      case 'tab_today': return 'Today';
      case 'tab_calendar': return 'Calendar';
      case 'tab_rashi': return 'Rashi Chart';
      case 'auspicious': return 'Auspicious (Shubha)';
      case 'inauspicious': return 'Rahu / Yama';
      case 'brahma': return 'Brahma';
      case 'abhijit': return 'Abhijit';
      case 'rahu': return 'Rahu';
      case 'yama': return 'Yama';
      case 'gulika': return 'Gulika';
      case 'festivals': return 'UPCOMING SACRED VRATAS & FESTIVALS';
      case 'badge': return 'Panchanga';
      case 'today': return 'Today';
      case 'rashi_title': return 'Daily Vedic Rashi Forecast & Guidance';
      case 'lucky_color': return 'Lucky Color';
      case 'lucky_num': return 'Lucky No.';
      case 'ruler': return 'Ruling Planet';
      case 'mantra': return 'Sacred Mantra';
      case 'deity': return 'Presiding Deity';
      case 'tithi': return 'Tithi';
      case 'paksha': return 'Paksha';
      case 'nakshatra': return 'Nakshatra';
      case 'live_sync': return 'Live Vedic Sync';
      case 'notify_me': return 'Remind';
      case 'notif_sent': return '🔔 Today\'s speciality & ritual notification sent!';
      case 'muhurta_remind_sent': return '🔔 Auspicious Muhurtha reminder scheduled!';
      default: return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesService>();
    final panchangaService = context.watch<PanchangaService>();
    final currentLang = prefs.getSelectedLanguage();
    if (_lastLang != null && _lastLang != currentLang && _isSpeakingPanchanga) {
      BhagavatamSpeechEngine.instance.stop();
      _isSpeakingPanchanga = false;
    }
    _lastLang = currentLang;
    final templeTheme = TempleTheme.fromId(prefs.getTempleThemeId());
    final savedRegionId = prefs.getClockRegionId();
    if (panchangaService.regionId != savedRegionId) {
      panchangaService.setRegionId(savedRegionId, notify: false);
    }
    final clock = RegionalClockResolver.resolve(
      regionId: savedRegionId,
      referenceNow: _clockTickNow,
    );
    final data = panchangaService.getTodayPanchanga(currentLang);
    final liveMuhurta = PanchangaService.evaluateLiveMuhurta(
      data,
      currentLang,
      now: clock.wallTime,
    );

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
        border: Border.all(
          color: templeTheme.borderColor,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: templeTheme.accentGold.withOpacity(0.1),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: templeTheme.primaryColor.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SacredCornerFiligree(
        borderRadius: BorderRadius.circular(20),
        color: templeTheme.accentGold,
        cornerSize: 20,
        strokeWidth: 1.2,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dynamic Regional In-App Digital Clock Banner (DD/MM/YYYY & HH:MM:SS in ASCII digits)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: _buildRegionalClockBanner(
                  context,
                  clock,
                  templeTheme,
                  prefs,
                  panchangaService,
                  currentLang,
                ),
              ),
              // Main Header Row (Tappable to expand)
              InkWell(
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  // Vedic Sun / Spiritual Icon
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: templeTheme.heroGradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: templeTheme.primaryColor.withOpacity(0.28),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.wb_twilight_rounded, color: Colors.white, size: 24),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Today's Panchanga Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.dayOfWeek,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: templeTheme.primaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${data.tithi} • ${data.paksha.replaceAll(RegExp(r'\(.*?\)'), '').trim()}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B584C),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: liveMuhurta.isCautionNow
                                ? const Color(0xFFFDECEA)
                                : liveMuhurta.isAuspiciousNow
                                    ? const Color(0xFFE8F5E9)
                                    : const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: liveMuhurta.isCautionNow
                                  ? const Color(0xFFEF9A9A)
                                  : liveMuhurta.isAuspiciousNow
                                      ? const Color(0xFFA5D6A7)
                                      : const Color(0xFFFFE082),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: liveMuhurta.isCautionNow
                                      ? const Color(0xFFC62828)
                                      : liveMuhurta.isAuspiciousNow
                                          ? const Color(0xFF2E7D32)
                                          : const Color(0xFFEF6C00),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  '${liveMuhurta.badgeLabel} • ${liveMuhurta.countdownLabel}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: liveMuhurta.isCautionNow
                                        ? const Color(0xFFB71C1C)
                                        : liveMuhurta.isAuspiciousNow
                                            ? const Color(0xFF1B5E20)
                                            : const Color(0xFF8D4E00),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 1-Tap Listen Panchanga Aloud Button
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => _toggleSpeakPanchanga(data, currentLang),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(6.5),
                      decoration: BoxDecoration(
                        color: _isSpeakingPanchanga ? templeTheme.primaryColor : const Color(0xFFFFF8EE),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _isSpeakingPanchanga ? templeTheme.primaryColor : templeTheme.borderColor,
                        ),
                      ),
                      child: Icon(
                        _isSpeakingPanchanga ? Icons.stop_rounded : Icons.volume_up_rounded,
                        color: _isSpeakingPanchanga ? Colors.white : templeTheme.primaryColor,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Expand / Collapse Chevron
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF4EB),
                      shape: BoxShape.circle,
                      border: Border.all(color: templeTheme.borderColor),
                    ),
                    child: Icon(
                      _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: templeTheme.primaryColor,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Collapsible Detailed Content (Today / Calendar / Rashi Chart)
          if (_isExpanded) ...[
            Divider(color: templeTheme.borderColor, height: 1, indent: 16, endIndent: 16),
            
            // Segmented Navigation Bar with Single Sliding Capsule
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EDE4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final segmentWidth = constraints.maxWidth / 3;
                    return Stack(
                      children: [
                        // Single Smooth Sliding Active Indicator
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeInOutCubic,
                          left: _activeSegment * segmentWidth,
                          top: 0,
                          bottom: 0,
                          width: segmentWidth,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: templeTheme.accentGold.withOpacity(0.3),
                                width: 1.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                                BoxShadow(
                                  color: templeTheme.primaryColor.withOpacity(0.08),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Interactive Tab Items
                        Row(
                          children: [
                            _buildSegmentItem(0, '☀️ ${_getText('tab_today', currentLang)}', templeTheme),
                            _buildSegmentItem(1, '📅 ${_getText('tab_calendar', currentLang)}', templeTheme),
                            _buildSegmentItem(2, '♈ ${_getText('tab_rashi', currentLang)}', templeTheme),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.0, 0.04),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                      child: child,
                    ),
                  );
                },
                child: _activeSegment == 0
                    ? KeyedSubtree(
                        key: const ValueKey('tab_today_content'),
                        child: _buildTodayTab(context, data, currentLang, templeTheme, clock.wallTime),
                      )
                    : (_activeSegment == 1
                        ? KeyedSubtree(
                            key: ValueKey('tab_calendar_${_calendarMonth.year}_${_calendarMonth.month}'),
                            child: _buildCalendarTab(context, panchangaService, currentLang, templeTheme),
                          )
                        : KeyedSubtree(
                            key: const ValueKey('tab_rashi_content'),
                            child: _buildRashiChartTab(context, panchangaService, currentLang, templeTheme),
                          )),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

  Widget _buildSegmentItem(int index, String label, TempleTheme templeTheme) {
    final isSelected = _activeSegment == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_activeSegment != index) {
            HapticFeedback.selectionClick();
            setState(() {
              _activeSegment = index;
            });
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          color: Colors.transparent,
          child: Center(
            child: AnimatedScale(
              scale: isSelected ? 1.03 : 0.98,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeInOutCubic,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? templeTheme.primaryColor : const Color(0xFF7D6B5E),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMuhurtaRow(String label, String time, Color textColor, {VoidCallback? onRemind}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: textColor.withOpacity(0.9),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          time,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        if (onRemind != null) ...[
          const SizedBox(width: 8),
          InkWell(
            onTap: onRemind,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                Icons.notifications_active_outlined,
                size: 15,
                color: textColor.withOpacity(0.85),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLunarDetailTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, color: iconColor, size: 13),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF8D4F37),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegionalClockBanner(
    BuildContext context,
    RegionalClockSnapshot clock,
    TempleTheme templeTheme,
    PreferencesService prefs,
    PanchangaService panchangaService,
    String currentLang,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: templeTheme.accentGold.withOpacity(0.35),
          width: 0.9,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left: DD/MM/YYYY strictly in ASCII numbers (0-9)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 12,
                        color: templeTheme.primaryColor.withOpacity(0.85),
                      ),
                      const SizedBox(width: 4),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          clock.dateText,
                          key: const ValueKey('panchanga_clock_date'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF4A2E20),
                            fontFeatures: [FontFeature.tabularFigures()],
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  // Middle: Tappable Country / Region selector badge
                  InkWell(
                    key: const ValueKey('panchanga_clock_region_btn'),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _showRegionPickerSheet(
                        context,
                        prefs,
                        panchangaService,
                        currentLang,
                        templeTheme,
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: templeTheme.borderColor.withOpacity(0.85),
                          width: 0.8,
                        ),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              clock.flagEmoji,
                              style: const TextStyle(fontSize: 11),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${clock.countryCode} • ${clock.tzAbbr}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: templeTheme.primaryColor,
                              ),
                            ),
                            const SizedBox(width: 1),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 12.5,
                              color: templeTheme.primaryColor.withOpacity(0.85),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Right: Live 12-hour HH:MM:SS AM/PM ticking clock strictly in ASCII numbers
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: templeTheme.primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: templeTheme.primaryColor.withOpacity(0.2),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            clock.timeText,
                            key: const ValueKey('panchanga_clock_time'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: templeTheme.primaryColor,
                              fontFeatures: const [FontFeature.tabularFigures()],
                              letterSpacing: 0.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showRegionPickerSheet(
    BuildContext context,
    PreferencesService prefs,
    PanchangaService panchangaService,
    String currentLang,
    TempleTheme templeTheme,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return _RegionalClockPickerSheet(
          selectedRegionId: prefs.getClockRegionId(),
          templeTheme: templeTheme,
          onSelectRegion: (regionId) async {
            await prefs.setClockRegionId(regionId);
            panchangaService.setRegionId(regionId);
            await panchangaService.getPanchangaForLanguage(currentLang, forceRefresh: true);
            if (mounted) {
              setState(() {
                _clockTickNow = DateTime.now();
              });
            }
          },
        );
      },
    );
  }

  // --- TAB 1: TODAY'S PANCHANGA DETAILS ---
  Widget _buildTodayTab(
    BuildContext context,
    PanchangaData data,
    String lang,
    TempleTheme templeTheme,
    DateTime regionalNow,
  ) {
    return Column(
      key: const ValueKey(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Deity of the Day & Special Occasion banner
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9E6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: data.specialOccasion.isNotEmpty ? const Color(0xFFD4AF37) : const Color(0xFFFFE082),
              width: data.specialOccasion.isNotEmpty ? 1.4 : 1.0,
            ),
            boxShadow: data.specialOccasion.isNotEmpty
                ? [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withOpacity(0.18),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: data.specialOccasion.isNotEmpty
                  ? () async {
                      HapticFeedback.lightImpact();
                      final special = SpecialDayIntelligenceService.evaluateForDate(regionalNow, lang);
                      if (special != null && context.mounted) {
                        await SpecialDayModalDialog.show(context, special, lang);
                      }
                    }
                  : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Color(0xFFFF8F00), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            data.deityOfTheDay,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5D4037),
                            ),
                          ),
                        ),
                        if (data.specialOccasion.isNotEmpty)
                          const Icon(Icons.chevron_right_rounded, color: Color(0xFF8B1E1E), size: 18),
                      ],
                    ),
                    if (data.specialOccasion.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0D6),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2C482)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome, color: Color(0xFF8B1E1E), size: 14),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                data.specialOccasion,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6B1D1D),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () async {
                                HapticFeedback.mediumImpact();
                                final reminders = context.read<DevotionalReminderService>();
                                await reminders.sendCurrentDaySpecialityNotification(lang);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          const Icon(Icons.notifications_active_rounded, color: Colors.amber, size: 20),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _getText('notif_sent', lang),
                                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: const Color(0xFF4A1010),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      duration: const Duration(seconds: 3),
                                    ),
                                  );
                                }
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8B1E1E),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 12),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          _getText('notify_me', lang),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Celestial Lunar & Solar Tithi Orb Card (Subtle Saffron-Amber Theme)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF6EB), Color(0xFFFDECDA)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFFD5A5), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF8F00).withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Moon Phase Dial + Tithi & Paksha Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  MoonPhaseDial(
                    tithiName: data.tithi,
                    paksha: data.paksha,
                    size: 46,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.tithi,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: templeTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE0B2),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFFFCC80), width: 0.8),
                          ),
                          child: Text(
                            data.paksha,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD84315),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              const Divider(height: 1, color: Color(0xFFFFE0B2)),
              const SizedBox(height: 10),

              // 2x2 Vedic Attributes Grid (Full text visible, no truncation!)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildLunarDetailTile(
                      icon: Icons.star_border_purple500_rounded,
                      iconColor: const Color(0xFFE65100),
                      label: _getText('nakshatra', lang),
                      value: data.nakshatra,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildLunarDetailTile(
                      icon: Icons.auto_awesome_rounded,
                      iconColor: const Color(0xFF8E24AA),
                      label: 'Yoga',
                      value: data.yoga,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildLunarDetailTile(
                      icon: Icons.wb_twilight_rounded,
                      iconColor: const Color(0xFFF57C00),
                      label: 'Karana',
                      value: data.karana,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildLunarDetailTile(
                      icon: Icons.wb_sunny_outlined,
                      iconColor: const Color(0xFFE65100),
                      label: _getText('brahma', lang),
                      value: data.brahmaMuhurta,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Live Solar Horizon & Muhurta Window Timeline
        _buildSolarHorizonCard(data, lang, templeTheme, regionalNow),

        const SizedBox(height: 10),

        // Auspicious Times Card (Shubh Kaal) - Full width, no truncation!
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFC8E6C9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF2E7D32), size: 15),
                  const SizedBox(width: 6),
                  Text(
                    _getText('auspicious', lang),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildMuhurtaRow(
                _getText('brahma', lang),
                data.brahmaMuhurta,
                const Color(0xFF1B5E20),
                onRemind: () async {
                  HapticFeedback.mediumImpact();
                  final reminders = context.read<DevotionalReminderService>();
                  await reminders.scheduleAuspiciousMuhurtaReminder(
                    muhurtaName: _getText('brahma', lang),
                    timeRange: data.brahmaMuhurta,
                    langCode: lang,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.notifications_active_rounded, color: Colors.amber, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _getText('muhurta_remind_sent', lang),
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: const Color(0xFF1B5E20),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 6),
              _buildMuhurtaRow(
                _getText('abhijit', lang),
                data.abhijitMuhurta,
                const Color(0xFF1B5E20),
                onRemind: () async {
                  HapticFeedback.mediumImpact();
                  final reminders = context.read<DevotionalReminderService>();
                  await reminders.scheduleAuspiciousMuhurtaReminder(
                    muhurtaName: _getText('abhijit', lang),
                    timeRange: data.abhijitMuhurta,
                    langCode: lang,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.notifications_active_rounded, color: Colors.amber, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _getText('muhurta_remind_sent', lang),
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: const Color(0xFF1B5E20),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Inauspicious Times Card (Ashubh Kaal - Rahu / Yama) - Full width, no truncation!
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFBE9E7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFCCBC)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time_filled_rounded, color: Color(0xFFC62828), size: 15),
                  const SizedBox(width: 6),
                  Text(
                    _getText('inauspicious', lang),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC62828),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildMuhurtaRow(_getText('rahu', lang), data.rahuKalam, const Color(0xFFB71C1C)),
              const SizedBox(height: 4),
              _buildMuhurtaRow(_getText('yama', lang), data.yamaGandam, const Color(0xFFB71C1C)),
              if (data.gulikaKalam.isNotEmpty) ...[
                const SizedBox(height: 4),
                _buildMuhurtaRow(_getText('gulika', lang), data.gulikaKalam, const Color(0xFFB71C1C)),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Upcoming Festivals List
        Text(
          _getText('festivals', lang),
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFF8B776A),
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),

        ...data.upcomingFestivals.take(3).map((fest) {
          final isToday = fest.daysRemaining == 0;
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isToday ? const Color(0xFFFFF8E1) : const Color(0xFFFAF7F2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isToday ? const Color(0xFFFFC107) : const Color(0xFFECDCC9),
                width: isToday ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: isToday ? const Color(0xFFE65100) : templeTheme.primaryColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isToday ? _getText('today', lang) : '${fest.daysRemaining}d',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fest.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isToday ? const Color(0xFFBF360C) : const Color(0xFF3E2723),
                        ),
                      ),
                      Text(
                        '${fest.deity} • ${fest.date}',
                        style: const TextStyle(fontSize: 10.5, color: Color(0xFF795548)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () async {
                    HapticFeedback.mediumImpact();
                    await context.read<DevotionalReminderService>().scheduleUpcomingFestivalAlert(
                          festivalName: fest.name,
                          daysRemaining: fest.daysRemaining,
                          deity: fest.deity,
                          langCode: lang,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            lang == 'kn'
                                ? '🔔 ${fest.name} ವ್ರತದ ಜ್ಞಾಪನೆ ಹೊಂದಿಸಲಾಗಿದೆ!'
                                : '🔔 Vrata reminder set for ${fest.name}!',
                          ),
                          backgroundColor: const Color(0xFF4A1010),
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFFFCC80)),
                    ),
                    child: Icon(
                      Icons.notifications_active_outlined,
                      size: 14,
                      color: templeTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: 12),

        // 1-Tap Panchanga Story & Wallpaper Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: Icon(Icons.wallpaper_rounded, size: 16, color: templeTheme.primaryColor),
            label: const Text('Create Panchanga Story & Wallpaper 🖼️', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              foregroundColor: templeTheme.primaryColor,
              side: BorderSide(color: templeTheme.borderColor, width: 1.2),
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              SacredWallpaperGeneratorDialog.show(
                context,
                shlokaTitle: 'Daily Panchanga • ${data.dayOfWeek}',
                deity: 'Vedic Panchanga Blessings',
                panchangaSummary: 'Tithi: ${data.tithi}\nPaksha: ${data.paksha}\nNakshatra: ${data.nakshatra}\nYoga: ${data.yoga} • Karana: ${data.karana}\n\nBrahma Muhurta: ${data.brahmaMuhurta}',
                shlokaMeaning: 'Auspicious Abhijit: ${data.abhijitMuhurta} • Rahu Kalam: ${data.rahuKalam}',
              );
            },
          ),
        ),
      ],
    );
  }

  List<String> _getWeekdayHeaders(String lang) {
    if (lang == 'kn') {
      return ['ಭಾನು', 'ಸೋಮ', 'ಮಂಗಳ', 'ಬುಧ', 'ಗುರು', 'ಶುಕ್ರ', 'ಶನಿ'];
    } else if (lang == 'hi') {
      return ['रवि', 'सोम', 'मंगल', 'बुध', 'गुरु', 'शुक्र', 'शनि'];
    } else if (lang == 'ta') {
      return ['ஞாயிறு', 'திங்கள்', 'செவ்வாய்', 'புதன்', 'வியாழன்', 'வெள்ளி', 'சனி'];
    } else if (lang == 'ml') {
      return ['ഞായർ', 'തിങ്കൾ', 'ചൊവ്വ', 'ബുധൻ', 'വ്യാഴം', 'വെള്ളി', 'ശനി'];
    } else if (lang == 'te') {
      return ['ఆది', 'సోమ', 'మంగళ', 'బుధ', 'గురు', 'శుక్ర', 'శని'];
    }
    return ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  }

  // --- TAB 2: VEDIC MONTH CALENDAR ---
  Widget _buildCalendarTab(BuildContext context, PanchangaService service, String lang, TempleTheme templeTheme) {
    final days = service.getMonthCalendarDays(_calendarMonth, lang);
    final monthTitle = DateFormat('MMMM yyyy').format(_calendarMonth);
    final firstWeekdayOffset = DateTime(_calendarMonth.year, _calendarMonth.month, 1).weekday % 7;
    final totalGridItems = firstWeekdayOffset + days.length;

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! < -180) {
            // Swipe Left -> Next Month
            HapticFeedback.selectionClick();
            setState(() {
              _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1, 1);
            });
          } else if (details.primaryVelocity! > 180) {
            // Swipe Right -> Previous Month
            HapticFeedback.selectionClick();
            setState(() {
              _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month - 1, 1);
            });
          }
        }
      },
      child: Column(
        key: ValueKey('calendar_${_calendarMonth.year}_${_calendarMonth.month}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Month Navigation Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left_rounded, color: templeTheme.primaryColor),
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month - 1, 1);
                  });
                },
              ),
              Text(
                monthTitle,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: templeTheme.primaryColor,
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right_rounded, color: templeTheme.primaryColor),
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1, 1);
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 6),

          // 7 Weekdays Header (Sunday, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: _getWeekdayHeaders(lang).asMap().entries.map((entry) {
                final idx = entry.key;
                final name = entry.value;
                final isSunday = idx == 0;
                return Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: isSunday ? templeTheme.primaryColor.withOpacity(0.09) : const Color(0xFFF3ECE2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        name,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: isSunday ? templeTheme.primaryColor : const Color(0xFF6B584C),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 6),

          // Grid of Month Days perfectly aligned with Weekday columns
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.82,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: totalGridItems,
            itemBuilder: (context, index) {
              if (index < firstWeekdayOffset) {
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAF7F2).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }

              final day = days[index - firstWeekdayOffset];
              final isSpecial = day.isGrahana || day.isHunnime || day.isAmavasya || day.isAuspicious;
              
              Color cellBg;
              Color cellBorder;
              if (day.isToday) {
                cellBg = templeTheme.primaryColor;
                cellBorder = templeTheme.accentGold;
              } else if (day.isGrahana) {
                cellBg = const Color(0xFFFFEBEE);
                cellBorder = const Color(0xFFE53935);
              } else if (day.isHunnime) {
                cellBg = const Color(0xFFFFF9C4);
                cellBorder = const Color(0xFFFFB300);
              } else if (day.isAmavasya) {
                cellBg = const Color(0xFFECEFF1);
                cellBorder = const Color(0xFF78909C);
              } else if (day.isAuspicious) {
                cellBg = const Color(0xFFFFF8E1);
                cellBorder = const Color(0xFFFFCA28);
              } else {
                cellBg = const Color(0xFFFAF7F2);
                cellBorder = const Color(0xFFE8DECF);
              }

              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  HapticFeedback.selectionClick();
                  _showDayPanchangaPopup(context, day, service, lang, templeTheme);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: cellBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: cellBorder,
                      width: (day.isToday || day.isGrahana || day.isHunnime || day.isAmavasya) ? 1.5 : 0.8,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: day.isToday
                                  ? Colors.white
                                  : (day.isGrahana ? const Color(0xFFC62828) : const Color(0xFF3E2723)),
                            ),
                          ),
                          if (day.isGrahana) ...[
                            const SizedBox(width: 2),
                            const Text('🌘', style: TextStyle(fontSize: 8)),
                          ] else if (day.isHunnime) ...[
                            const SizedBox(width: 2),
                            const Text('🌕', style: TextStyle(fontSize: 8)),
                          ] else if (day.isAmavasya) ...[
                            const SizedBox(width: 2),
                            const Text('🌑', style: TextStyle(fontSize: 8)),
                          ],
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        day.tithi,
                        style: TextStyle(
                          fontSize: 7.2,
                          fontWeight: FontWeight.w600,
                          color: day.isToday
                              ? Colors.white70
                              : (day.isGrahana ? const Color(0xFFB71C1C) : const Color(0xFF795548)),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (day.festivalName != null || isSpecial) ...[
                        const SizedBox(height: 1),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: day.isToday
                                ? Colors.amberAccent
                                : (day.isGrahana
                                    ? const Color(0xFFD32F2F)
                                    : (day.isHunnime
                                        ? const Color(0xFFFFA000)
                                        : (day.isAmavasya ? const Color(0xFF455A64) : const Color(0xFFE65100)))),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          // Festival & Sacred Days Legend in this month
          Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9E6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFE082)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.celebration_rounded, color: Color(0xFFE65100), size: 16),
                  const SizedBox(width: 6),
                  Text(
                    (lang == 'kn')
                        ? 'ಈ ತಿಂಗಳ ಪವಿತ್ರ ವ್ರತಗಳು & ವಿಶೇಷ ದಿನಗಳು'
                        : (lang == 'te'
                            ? 'ఈ నెల పవిత్ర వ్రతాలు & విశేష దినాలు'
                            : 'Vratas & Special Days This Month'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5D4037),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ...days.where((d) => d.festivalName != null || d.isGrahana || d.isHunnime || d.isAmavasya).map((d) {
                String eventTitle = d.festivalName ?? '';
                String eventIcon = '🚩';
                Color tagColor = templeTheme.primaryColor;

                if (d.isGrahana) {
                  eventIcon = '🌘';
                  tagColor = const Color(0xFFC62828);
                  eventTitle = d.grahanaName ??
                      ((lang == 'kn')
                          ? 'ಗ್ರಹಣ ಕಾಲ'
                          : (lang == 'te' ? 'గ్రహణ కాలం' : 'Eclipse'));
                  if (d.festivalName != null && d.festivalName != d.grahanaName) {
                    eventTitle += ' • ${d.festivalName}';
                  }
                } else if (d.isHunnime) {
                  eventIcon = '🌕';
                  tagColor = const Color(0xFFE65100);
                  final hunnimeTitle = (lang == 'kn')
                      ? 'ಹುಣ್ಣಿಮೆ (ಸತ್ಯನಾರಾಯಣ ಪೂಜೆ)'
                      : (lang == 'te'
                          ? 'పౌర్ణమి (సత్యనారాయణ వ్రతం)'
                          : 'Purnima / Full Moon');
                  eventTitle = d.festivalName != null ? '${d.festivalName!} • $hunnimeTitle' : hunnimeTitle;
                } else if (d.isAmavasya) {
                  eventIcon = '🌑';
                  tagColor = const Color(0xFF455A64);
                  final amavasyaTitle = (lang == 'kn')
                      ? 'ಅಮಾವಾಸ್ಯೆ (ಪಿತೃ ತರ್ಪಣ/ಶಾಂತಿ)'
                      : (lang == 'te'
                          ? 'అమావాస్య (పితృ తర్పణం/శాంతి)'
                          : 'Amavasya / New Moon');
                  eventTitle = d.festivalName != null ? '${d.festivalName!} • $amavasyaTitle' : amavasyaTitle;
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.5),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: tagColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$eventIcon ${d.day}',
                          style: const TextStyle(fontSize: 9.5, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$eventTitle (${d.tithi})',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF3E2723)),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    ),
  );
}

  void _showDayPanchangaPopup(BuildContext context, VedicDayInfo day, PanchangaService service, String lang, TempleTheme templeTheme) {
    final dayData = service.getPanchangaForDate(day.date, lang);
    final now = DateTime.now();
    final isTomorrow = day.date.year == now.year && day.date.month == now.month && day.date.day == now.day + 1;
    final dateFormatted = DateFormat('EEEE, d MMMM yyyy').format(day.date);

    String dateBadge = '';
    if (day.isToday) {
      dateBadge = (lang == 'kn') ? 'ಇಂದು' : (lang == 'te' ? 'ఈ రోజు' : (lang == 'hi' ? 'आज' : 'Today'));
    } else if (isTomorrow) {
      dateBadge = (lang == 'kn') ? 'ನಾಳೆ' : (lang == 'te' ? 'రేపు' : (lang == 'hi' ? 'कल' : 'Tomorrow'));
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFFDF9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: templeTheme.borderColor, width: 1.8),
        ),
        contentPadding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Sacred Header with Theme Sun
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: templeTheme.heroGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: templeTheme.primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.wb_sunny_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              dayData.dayOfWeek,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: templeTheme.primaryColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (dateBadge.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: templeTheme.primaryColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                dateBadge,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dateFormatted,
                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF7A685D), fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(color: templeTheme.borderColor, height: 1),
            const SizedBox(height: 12),

            // Grahana (Eclipse) Special Banner if applicable
            if (day.isGrahana) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFEF5350), width: 1.2),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('🌘', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            day.grahanaName ??
                                ((lang == 'kn')
                                    ? 'ಗ್ರಹಣ ಕಾಲ'
                                    : (lang == 'te' ? 'గ్రహణ కాలం' : 'Eclipse Period')),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFC62828),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            (lang == 'kn')
                                ? 'ಗ್ರಹಣ ಸಮಯದಲ್ಲಿ ಜಪ-ಧ್ಯಾನ ಮತ್ತು ಈಶ್ವರ ಸ್ಮರಣೆ ಶ್ರೇಷ್ಠ. ಆಹಾರ ಸೇವನೆ ವರ್ಜಿಸಿ.'
                                : (lang == 'te'
                                    ? 'గ్రహణ సమయంలో జప-ధ్యానం మరియు ఈశ్వర స్మరణ శ్రేష్ఠం. ఆహారం తీసుకోరాదు.'
                                    : 'Chanting and meditation during eclipse brings highest spiritual merit.'),
                            style: const TextStyle(fontSize: 10.5, color: Color(0xFF5D4037)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Hunnime (Full Moon) Special Banner
            if (day.isHunnime) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDE7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFD54F), width: 1.2),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('🌕', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (lang == 'kn')
                                ? 'ಹುಣ್ಣಿಮೆ (ಪೌರ್ಣಮಿ)'
                                : (lang == 'te' ? 'పౌర్ణమి' : 'Purnima (Full Moon)'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE65100),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            (lang == 'kn')
                                ? 'ಶ್ರೀ ಸತ್ಯನಾರಾಯಣ ಪೂಜೆ, ಲಕ್ಷ್ಮೀ ಆರಾಧನೆ ಹಾಗೂ ದೇವಸ್ಥಾನ ದರ್ಶನಕ್ಕೆ ಅತ್ಯಂತ ಶುಭದಾಯಕ.'
                                : (lang == 'te'
                                    ? 'శ్రీ సత్యనారాయణ వ్రతం, లక్ష్మీ ఆరాధన మరియు ఆలయ దర్శనానికి అత్యంత శుభప్రదం.'
                                    : 'Auspicious day for Sri Satyanarayana Vrata, Lakshmi Puja, and divine blessings.'),
                            style: const TextStyle(fontSize: 10.5, color: Color(0xFF5D4037)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Amavasya (New Moon) Special Banner
            if (day.isAmavasya) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFECEFF1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF90A4AE), width: 1.2),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('🌑', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (lang == 'kn')
                                ? 'ಅಮಾವಾಸ್ಯೆ'
                                : (lang == 'te' ? 'అమావాస్య' : 'Amavasya (New Moon)'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF37474F),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            (lang == 'kn')
                                ? 'ಪಿತೃ ತರ್ಪಣ, ಶಾಂತಿ ಪೂಜೆ ಮತ್ತು ನವಗ್ರಹ ಪ್ರಾರ್ಥನೆಗೆ ವಿಶೇಷ ಪ್ರಶಸ್ತ ದಿನ.'
                                : (lang == 'te'
                                    ? 'పితృ తర్పణం, శాంతి పూజ మరియు నవగ్రహ ప్రార్థనకు విశేష ప్రశస్తమైన రోజు.'
                                    : 'Dedicated day for Pitru Tarpanam, charity, and ancestral prayers.'),
                            style: const TextStyle(fontSize: 10.5, color: Color(0xFF5D4037)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Tithi & Nakshatra Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF4EB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE4D5C2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${day.tithi} (${day.paksha})',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: templeTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${dayData.nakshatra} • ${dayData.yoga}',
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF5D4037), fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            // Festival Banner if any
            if (day.festivalName != null || dayData.specialOccasion.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFCC80)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFE65100), size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        day.festivalName ?? dayData.specialOccasion,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFBF360C),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),

            // Auspicious & Inauspicious Times
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_getText('auspicious', lang), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
                        const SizedBox(height: 2),
                        Text('${_getText('brahma', lang)}:\n${dayData.brahmaMuhurta}', style: const TextStyle(fontSize: 9.5, color: Color(0xFF1B5E20), height: 1.2)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBE9E7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_getText('inauspicious', lang), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFC62828))),
                        const SizedBox(height: 2),
                        Text('${_getText('rahu', lang)}:\n${dayData.rahuKalam}', style: const TextStyle(fontSize: 9.5, color: Color(0xFFB71C1C), height: 1.2)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(
                backgroundColor: templeTheme.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              ),
              child: const Text('OK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 3: 12 RASHI CHART & KUNDALI GUIDANCE ---
  Widget _buildRashiChartTab(BuildContext context, PanchangaService service, String lang, TempleTheme templeTheme) {
    final now = DateTime.now();
    final rashis = service.getAllRashiDetails(lang, date: now);
    if (_selectedRashiIndex >= rashis.length) {
      _selectedRashiIndex = 0;
    }
    final selectedRashi = rashis[_selectedRashiIndex];

    final weekdayName = DateFormat('EEEE').format(now);
    final dayBhavishyaHeader = (lang == 'kn')
        ? 'ಇಂದಿನ ಗ್ರಹಬಲ ಭವಿಷ್ಯ ($weekdayName)'
        : (lang == 'te'
            ? 'నేటి దైనందిన రాశి ఫలాలు ($weekdayName)'
            : (lang == 'hi' ? 'आज का दैनिक राशिफल ($weekdayName)' : "Today's Daily Rashi Bhavishya ($weekdayName)"));

    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Daily Bhavishya Subtitle Banner with Live Internet Indicator & Refresh
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: templeTheme.primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: templeTheme.accentGold.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome_rounded, color: templeTheme.accentGold, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    dayBhavishyaHeader,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: templeTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                service.fetchLiveRashiBhavishya(forceRefresh: true);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: selectedRashi.isLiveFetched
                      ? const Color(0xFF1B5E20).withOpacity(0.12)
                      : templeTheme.primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selectedRashi.isLiveFetched
                        ? const Color(0xFF2E7D32).withOpacity(0.4)
                        : templeTheme.accentGold.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selectedRashi.isLiveFetched ? Icons.wifi_rounded : Icons.refresh_rounded,
                      size: 12,
                      color: selectedRashi.isLiveFetched
                          ? const Color(0xFF1B5E20)
                          : templeTheme.primaryColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      selectedRashi.isLiveFetched ? 'Live 🌐' : 'Sync 🔄',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: selectedRashi.isLiveFetched
                            ? const Color(0xFF1B5E20)
                            : templeTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Horizontal Rashi Selector Carousel
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: rashis.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final rashi = rashis[index];
              final isSelected = index == _selectedRashiIndex;

              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selectedRashiIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? templeTheme.primaryColor : const Color(0xFFFAF7F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? templeTheme.accentGold : const Color(0xFFE4D7C8),
                      width: isSelected ? 1.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: templeTheme.primaryColor.withOpacity(0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        rashi.symbol,
                        style: TextStyle(
                          fontSize: 18,
                          color: isSelected ? templeTheme.accentGold : const Color(0xFF5D4037),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rashi.name.split(' ').first,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected ? Colors.white : const Color(0xFF3E2723),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Selected Rashi Detailed Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFFDF9), Color(0xFFFFF7ED)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: templeTheme.borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: templeTheme.accentGold.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Symbol, Name & Element
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: templeTheme.primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        selectedRashi.symbol,
                        style: TextStyle(fontSize: 22, color: templeTheme.accentGold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedRashi.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: templeTheme.primaryColor,
                          ),
                        ),
                        Text(
                          '${_getText('ruler', lang)}: ${selectedRashi.rulingPlanet} • ${selectedRashi.element}',
                          style: const TextStyle(fontSize: 10.5, color: Color(0xFF795548), fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Daily Prediction / Bhavishya
              Text(
                selectedRashi.prediction,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF3E2723),
                ),
              ),

              const SizedBox(height: 12),

              // Lucky Color & Number Badges
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3EDE4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getText('lucky_color', lang),
                            style: const TextStyle(fontSize: 9.5, color: Color(0xFF8D6E63), fontWeight: FontWeight.w600),
                          ),
                          Text(
                            selectedRashi.luckyColor,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF3E2723)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3EDE4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getText('lucky_num', lang),
                            style: const TextStyle(fontSize: 9.5, color: Color(0xFF8D6E63), fontWeight: FontWeight.w600),
                          ),
                          Text(
                            selectedRashi.luckyNumber,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF3E2723)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Sacred Mantra Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFCC80)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: Color(0xFFE65100), size: 14),
                        const SizedBox(width: 6),
                        Text(
                          '${_getText('mantra', lang)} (${selectedRashi.deity})',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFBF360C),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      selectedRashi.mantra,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4E342E),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Personalized DOB & Vedic Dice Oracle Button
              InkWell(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  SacredLuckOracleDialog.show(context, selectedRashi, lang);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        templeTheme.primaryColor,
                        const Color(0xFF8B1E3F),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: templeTheme.accentGold.withOpacity(0.8), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: templeTheme.primaryColor.withOpacity(0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '🎲',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang == 'kn'
                                    ? 'ಇಂದಿನ ಜನ್ಮದಿನಾಂಕ & ಕವಡೆ ಅದೃಷ್ಟ ಗಣಕ'
                                    : (lang == 'te'
                                        ? 'DOB & గవ్వల అదృష్ట గణకం'
                                        : (lang == 'hi'
                                            ? 'DOB व पासा द्वारा आज का भाग्य जानें'
                                            : 'Personalized Daily Luck & Dice Oracle')),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                lang == 'kn'
                                    ? 'DOB ಆಯ್ಕೆಮಾಡಿ ಮತ್ತು ಕವಡೆ ಉರುಳಿಸಿ ✨'
                                    : (lang == 'te'
                                        ? 'DOB ఎంచుకోండి & గవ్వలు వేయండి ✨'
                                        : (lang == 'hi'
                                            ? 'जन्मतिथि चुनें व पासा फेंकें ✨'
                                            : 'Enter DOB & Roll Sacred Dice ✨')),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: templeTheme.accentGold,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: templeTheme.accentGold,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSolarHorizonCard(
    PanchangaData data,
    String lang,
    TempleTheme theme,
    DateTime regionalNow,
  ) {
    final live = PanchangaService.evaluateLiveMuhurta(data, lang, now: regionalNow);
    final isCaution = live.isCautionNow;
    final statusColor = isCaution
        ? const Color(0xFFC62828)
        : live.isAuspiciousNow
            ? const Color(0xFF2E7D32)
            : const Color(0xFFE65100);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8D8B8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCaution ? Icons.warning_amber_rounded : Icons.wb_sunny_rounded,
                size: 16,
                color: statusColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  live.badgeLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  live.countdownLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 46,
            width: double.infinity,
            child: CustomPaint(
              painter: _SolarHorizonPainter(live: live, accentColor: theme.primaryColor),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🌅 ${data.sunrise}',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF7A5532)),
              ),
              Text(
                '🟢 ${_getText('abhijit', lang)}   🔴 ${_getText('rahu', lang)}',
                style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFF6B584C)),
              ),
              Text(
                '🌇 ${data.sunset}',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF7A5532)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SolarHorizonPainter extends CustomPainter {
  final LiveMuhurtaEvaluation live;
  final Color accentColor;

  _SolarHorizonPainter({required this.live, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 6);
    final radius = math.min(size.width / 2 - 14, size.height - 12);
    if (radius <= 4) return;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Base horizon track
    final basePaint = Paint()
      ..color = const Color(0xFFEBDCC2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, basePaint);

    // Abhijit auspicious highlight arc
    final abhijitStart = math.pi + live.abhijitStartRatio * math.pi;
    final abhijitSweep = ((live.abhijitEndRatio - live.abhijitStartRatio) * math.pi).clamp(0.08, math.pi);
    final abhijitPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, abhijitStart, abhijitSweep, false, abhijitPaint);

    // Rahu Kalam caution arc
    final rahuStart = math.pi + live.rahuStartRatio * math.pi;
    final rahuSweep = ((live.rahuEndRatio - live.rahuStartRatio) * math.pi).clamp(0.08, math.pi);
    final rahuPaint = Paint()
      ..color = const Color(0xFFC62828)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, rahuStart, rahuSweep, false, rahuPaint);

    // Horizon line
    canvas.drawLine(
      Offset(center.dx - radius - 8, center.dy),
      Offset(center.dx + radius + 8, center.dy),
      Paint()
        ..color = const Color(0xFFD4AF37).withOpacity(0.45)
        ..strokeWidth = 1.2,
    );

    // Current solar position dot
    final theta = math.pi + live.solarProgress * math.pi;
    final sunPos = Offset(
      center.dx + radius * math.cos(theta),
      center.dy + radius * math.sin(theta),
    );
    canvas.drawCircle(
      sunPos,
      8.5,
      Paint()..color = const Color(0xFFFFB300).withOpacity(0.28),
    );
    canvas.drawCircle(
      sunPos,
      5,
      Paint()..color = live.isCautionNow ? const Color(0xFFC62828) : accentColor,
    );
    canvas.drawCircle(sunPos, 2.2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _SolarHorizonPainter oldDelegate) {
    return oldDelegate.live.solarProgress != live.solarProgress ||
        oldDelegate.live.kind != live.kind;
  }
}

class _RegionalClockPickerSheet extends StatefulWidget {
  final String selectedRegionId;
  final TempleTheme templeTheme;
  final Future<void> Function(String regionId) onSelectRegion;

  const _RegionalClockPickerSheet({
    required this.selectedRegionId,
    required this.templeTheme,
    required this.onSelectRegion,
  });

  @override
  State<_RegionalClockPickerSheet> createState() => _RegionalClockPickerSheetState();
}

class _RegionalClockPickerSheetState extends State<_RegionalClockPickerSheet> {
  Timer? _sheetTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _sheetTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _sheetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.72;
    return Container(
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFCF6),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: Row(
              children: [
                Icon(Icons.public_rounded, color: widget.templeTheme.primaryColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Region & World Clock',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: widget.templeTheme.primaryColor,
                        ),
                      ),
                      const Text(
                        'DD/MM/YYYY • HH:MM:SS updates Panchanga live',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF6B584C),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(color: widget.templeTheme.borderColor, height: 1),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
              itemCount: RegionalClockResolver.presets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (ctx, index) {
                final preset = RegionalClockResolver.presets[index];
                final snap = RegionalClockResolver.resolve(
                  regionId: preset.id,
                  referenceNow: _now,
                );
                final isSelected = preset.id == widget.selectedRegionId;
                return InkWell(
                  key: ValueKey('region_option_${preset.id}'),
                  onTap: () async {
                    HapticFeedback.selectionClick();
                    Navigator.of(ctx).pop();
                    await widget.onSelectRegion(preset.id);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? widget.templeTheme.primaryColor.withOpacity(0.08)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? widget.templeTheme.primaryColor
                            : widget.templeTheme.borderColor.withOpacity(0.75),
                        width: isSelected ? 1.4 : 0.9,
                      ),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        children: [
                          Text(snap.flagEmoji, style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  preset.name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: const Color(0xFF3E2723),
                                  ),
                                ),
                                Text(
                                  '${snap.tzAbbr} (${snap.utcOffsetText})',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF7D6B5E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                snap.timeText,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: widget.templeTheme.primaryColor,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              Text(
                                snap.dateText,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6B584C),
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: widget.templeTheme.primaryColor,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
