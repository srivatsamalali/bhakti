import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/temple_theme.dart';
import '../../../models/song_model.dart';
import '../../../repositories/song_repository.dart';
import '../../../services/audio/audio_player_service.dart';
import '../../../services/audio/bhagavatam_speech_engine.dart';
import '../../../services/panchanga/panchanga_service.dart';
import '../../../services/preferences/preferences_service.dart';
import '../../../services/wisdom/daily_gita_service.dart';
import '../../sankalpa/sankalpa_model.dart';
import '../../sankalpa/sankalpa_service.dart';

/// Resolves the sacred Vedic time-of-day routine name & greeting.
class NityaVidhiPeriod {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;

  const NityaVidhiPeriod({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
  });

  static NityaVidhiPeriod resolve(String lang, {DateTime? now}) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) {
      return NityaVidhiPeriod(
        title: lang == 'kn'
            ? 'ಪ್ರಾತಃಕಾಲ ನಿತ್ಯ ವಿಧಿ'
            : (lang == 'hi' || lang == 'mr')
                ? 'प्रातःकाल नित्य विधि'
                : (lang == 'te')
                    ? 'ప్రాతఃకాల నిత్య విధి'
                    : 'Morning Nitya Vidhi',
        subtitle: lang == 'kn'
            ? 'ಒಂದು ಸ್ಪರ್ಶದಲ್ಲಿ: ಘಂಟಾನಾದ • ಪಂಚಾಂಗ • ಗೀತಾ • ಸ್ತೋತ್ರ'
            : (lang == 'hi' || lang == 'mr')
                ? 'एक स्पर्श: शंख-घंटी • पंचांग • गीता • स्तोत्र'
                : '1-Tap Routine: Bell • Panchanga • Gita • Stotram',
        icon: Icons.wb_sunny_rounded,
        gradientColors: const [Color(0xFF8B1E1E), Color(0xFFB45309)],
      );
    }
    if (hour < 16) {
      return NityaVidhiPeriod(
        title: lang == 'kn'
            ? 'ಮಧ್ಯಾಹ್ನ ದೈವಿಕ ಪಾರಾಯಣ'
            : (lang == 'hi' || lang == 'mr')
                ? 'मध्याह्न देव पारायण'
                : 'Midday Sacred Vidhi',
        subtitle: lang == 'kn'
            ? 'ಒಂದು ಸ್ಪರ್ಶದಲ್ಲಿ: ಘಂಟಾನಾದ • ಪಂಚಾಂಗ • ಗೀತಾ • ಸ್ತೋತ್ರ'
            : '1-Tap Routine: Bell • Panchanga • Gita • Stotram',
        icon: Icons.light_mode_rounded,
        gradientColors: const [Color(0xFF7A1426), Color(0xFF9A3412)],
      );
    }
    if (hour < 20) {
      return NityaVidhiPeriod(
        title: lang == 'kn'
            ? 'ಸಂಧ್ಯಾ ದೀಪ ನಿತ್ಯ ವಿಧಿ'
            : (lang == 'hi' || lang == 'mr')
                ? 'संध्या दीप नित्य विधि'
                : 'Sandhya Deepa Vidhi',
        subtitle: lang == 'kn'
            ? 'ಒಂದು ಸ್ಪರ್ಶದಲ್ಲಿ: ಘಂಟಾನಾದ • ಪಂಚಾಂಗ • ಗೀತಾ • ಭಜನೆ'
            : '1-Tap Evening: Bell • Panchanga • Gita • Bhajan',
        icon: Icons.wb_twilight_rounded,
        gradientColors: const [Color(0xFF6B1020), Color(0xFF4A0E17)],
      );
    }
    return NityaVidhiPeriod(
      title: lang == 'kn'
          ? 'ರಾತ್ರಿ ಏಕಾಂತ ಸೇವೆ'
          : (lang == 'hi' || lang == 'mr')
              ? 'रात्रि एकांत सेवा विधि'
              : 'Night Ekanta Vidhi',
      subtitle: lang == 'kn'
          ? 'ಒಂದು ಸ್ಪರ್ಶದಲ್ಲಿ: ಘಂಟಾನಾದ • ಪಂಚಾಂಗ • ಗೀತಾ • ಶಾಂತಿ'
          : '1-Tap Peace: Bell • Panchanga • Gita • Peace Mantra',
      icon: Icons.nights_stay_rounded,
      gradientColors: const [Color(0xFF3E0A16), Color(0xFF1E1B4B)],
    );
  }
}

/// Home Screen 1-Tap Morning / Sandhya Nitya Vidhi launch card.
class NityaVidhiCard extends StatelessWidget {
  const NityaVidhiCard({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesService>();
    final lang = prefs.getSelectedLanguage();
    final templeTheme = TempleTheme.fromId(prefs.getTempleThemeId());
    final period = NityaVidhiPeriod.resolve(lang);

    final ctaLabel = lang == 'kn'
        ? 'ಪ್ರಾರಂಭಿಸಿ'
        : (lang == 'hi' || lang == 'mr')
            ? 'आरंभ करें'
            : (lang == 'te')
                ? 'ప్రారంభించండి'
                : 'Begin';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: period.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: templeTheme.primaryColor.withOpacity(0.22),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.mediumImpact();
            NityaVidhiPlayerSheet.show(context);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.6)),
                  ),
                  child: Icon(period.icon, color: const Color(0xFFFFE082), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        period.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        period.subtitle,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFFFE082),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    NityaVidhiPlayerSheet.show(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD700),
                    foregroundColor: const Color(0xFF380710),
                    elevation: 0,
                    minimumSize: const Size(0, 34),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 17),
                  label: Text(
                    ctaLabel,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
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

/// Interactive 4-Step Guided Daily Worship Sheet.
class NityaVidhiPlayerSheet extends StatefulWidget {
  const NityaVidhiPlayerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NityaVidhiPlayerSheet(),
    );
  }

  @override
  State<NityaVidhiPlayerSheet> createState() => _NityaVidhiPlayerSheetState();
}

class _NityaVidhiPlayerSheetState extends State<NityaVidhiPlayerSheet> {
  int _activeStep = 0; // 0: Bell, 1: Panchanga, 2: Gita, 3: Stotram
  bool _isRunning = false;
  bool _isCompleted = false;
  bool _sankalpaSynced = false;
  int _sessionId = 0;
  String _statusDetail = '';
  AudioPlayer? _bellPlayer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _runFromStep(0);
    });
  }

  @override
  void dispose() {
    _sessionId++;
    BhagavatamSpeechEngine.instance.stop();
    _bellPlayer?.dispose();
    super.dispose();
  }

  Future<void> _stopRoutine() async {
    _sessionId++;
    await BhagavatamSpeechEngine.instance.stop();
    try {
      await _bellPlayer?.stop();
    } catch (_) {}
    if (mounted) {
      setState(() => _isRunning = false);
    }
  }

  Future<void> _runFromStep(int startStep) async {
    _sessionId++;
    final sid = _sessionId;
    final prefs = context.read<PreferencesService>();
    final lang = prefs.getSelectedLanguage();
    final panchanga = context.read<PanchangaService>().getTodayPanchanga(lang);
    final songRepo = context.read<SongRepository>();
    final audioPlayer = context.read<AudioPlayerService>();

    if (!mounted) return;
    setState(() {
      _activeStep = startStep;
      _isRunning = true;
      _isCompleted = false;
    });

    // STEP 0: Temple Bell & Invocation
    if (startStep <= 0) {
      if (!mounted || sid != _sessionId) return;
      setState(() {
        _activeStep = 0;
        _statusDetail = lang == 'kn'
            ? 'ಪವಿತ್ರ ಘಂಟಾನಾದ ಹಾಗೂ ಪ್ರಾರ್ಥನೆ...'
            : 'Sounding sacred bell & invocation...';
      });
      try {
        _bellPlayer ??= AudioPlayer();
        await _bellPlayer!.setAsset('assets/audio/pooja/temple_bell.wav');
        await _bellPlayer!.play();
      } catch (_) {}

      final greeting = lang == 'kn'
          ? 'ಓಂ ಶ್ರೀ ಗಣೇಶಾಯ ನಮಃ. ಇಂದಿನ ಪವಿತ್ರ ನಿತ್ಯ ವಿಧಿಗೆ ಸ್ವಾಗತ.'
          : (lang == 'hi' || lang == 'mr')
              ? 'ॐ श्री गणेशाय नमः। आज की पावन नित्य विधि में स्वागत है।'
              : 'Om Sri Ganeshaya Namah. Welcome to today\'s sacred Nitya Vidhi.';

      await _speakAwaited(
        id: 'nitya_vidhi_greeting',
        text: greeting,
        lang: lang,
        isChant: false,
        sid: sid,
      );
      if (!mounted || sid != _sessionId) return;
    }

    // STEP 1: Live Panchanga Briefing
    if (startStep <= 1) {
      if (!mounted || sid != _sessionId) return;
      setState(() {
        _activeStep = 1;
        _statusDetail = lang == 'kn'
            ? '${panchanga.dayOfWeek} • ${panchanga.tithi}'
            : '${panchanga.dayOfWeek} • ${panchanga.tithi}';
      });

      final summary = PanchangaService.buildSpokenPanchangaSummary(panchanga, lang);
      await _speakAwaited(
        id: 'nitya_vidhi_panchanga',
        text: summary,
        lang: lang,
        isChant: false,
        sid: sid,
      );
      if (!mounted || sid != _sessionId) return;
    }

    // STEP 2: Daily Bhagavad Gita Shloka + Meaning
    if (startStep <= 2) {
      if (!mounted || sid != _sessionId) return;
      setState(() {
        _activeStep = 2;
        _statusDetail = lang == 'kn'
            ? 'ದಿನದ ಭಗವದ್ಗೀತೆ ಶ್ಲೋಕ ಹಾಗೂ ಭಾವಾರ್ಥ'
            : 'Daily Bhagavad Gita Verse & Meaning';
      });

      final num = await DailyBhagavadGitaService.getDeviceDayShlokaNumber();
      final gita = await DailyBhagavadGitaService.fetchShlokaForNumber(num, targetLang: lang);
      if (!mounted || sid != _sessionId) return;

      setState(() {
        _statusDetail = '${gita.getChapterName(lang)} • ${gita.getReference(lang)}';
      });

      await _speakAwaited(
        id: 'nitya_vidhi_gita_verse',
        text: gita.getVerse(lang),
        lang: lang,
        isChant: true,
        sid: sid,
      );
      if (!mounted || sid != _sessionId) return;

      final meaning = gita.getMeaning(lang);
      if (meaning.trim().isNotEmpty) {
        await _speakAwaited(
          id: 'nitya_vidhi_gita_meaning',
          text: meaning,
          lang: lang,
          isChant: false,
          sid: sid,
        );
      }
      if (!mounted || sid != _sessionId) return;
    }

    // STEP 3: Stotram / Closing Mantra
    if (startStep <= 3) {
      if (!mounted || sid != _sessionId) return;
      final selectedTrack = _pickDailyTrack(songRepo.allSongs, panchanga.deityOfTheDay);
      setState(() {
        _activeStep = 3;
        _statusDetail = selectedTrack != null
            ? selectedTrack.title
            : (lang == 'kn' ? 'ಲೋಕಾಃ ಸಮಸ್ತಾಃ ಸುಖಿನೋ ಭವಂತು' : 'Lokah Samastah Sukhino Bhavantu');
      });

      if (selectedTrack != null) {
        await audioPlayer.playSong(selectedTrack, newQueue: [selectedTrack]);
        if (mounted && sid == _sessionId) {
          setState(() {
            _isRunning = false;
            _isCompleted = true;
          });
        }
        return;
      }

      const closing = 'ॐ सर्वे भवन्तु सुखिनः। सर्वे सन्तु निरामयाः। ॐ शान्तिः शान्तिः शान्तिः॥';
      await _speakAwaited(
        id: 'nitya_vidhi_peace',
        text: closing,
        lang: lang == 'kn' ? 'kn' : lang,
        isChant: true,
        sid: sid,
      );
    }

    if (mounted && sid == _sessionId) {
      setState(() {
        _isRunning = false;
        _isCompleted = true;
      });
    }
  }

  SongModel? _pickDailyTrack(List<SongModel> songs, String deity) {
    if (songs.isEmpty) return null;
    final lowerDeity = deity.toLowerCase();
    final deityMatch = songs.where((s) =>
        s.deity.toLowerCase().contains(lowerDeity) ||
        s.title.toLowerCase().contains('suprabhata') ||
        (s.categoryName ?? '').toLowerCase() == 'stuti' ||
        s.categoryId.toLowerCase() == 'stuti');
    return deityMatch.isNotEmpty ? deityMatch.first : songs.first;
  }

  Future<void> _speakAwaited({
    required String id,
    required String text,
    required String lang,
    required bool isChant,
    required int sid,
  }) async {
    if (sid != _sessionId) return;
    if (isChant) {
      await BhagavatamSpeechEngine.instance.chantVerse(
        id: id,
        verseText: text,
        targetLang: lang,
        bhava: BhavaEmotion.sharanagati,
      );
    } else {
      await BhagavatamSpeechEngine.instance.narrateMeaning(
        id: id,
        meaningText: text,
        targetLang: lang,
        bhava: BhavaEmotion.sharanagati,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesService>();
    final lang = prefs.getSelectedLanguage();
    final period = NityaVidhiPeriod.resolve(lang);

    final stepTitles = lang == 'kn'
        ? const ['ಘಂಟಾನಾದ & ಪ್ರಾರ್ಥನೆ', 'ದೈನಂದಿನ ಪಂಚಾಂಗ', 'ಭಗವದ್ಗೀತೆ ಶ್ಲೋಕ', 'ಸ್ತೋತ್ರ / ಮಂಗಳಾರತಿ']
        : const ['Bell & Invocation', 'Today\'s Panchanga', 'Bhagavad Gita', 'Sacred Stotram'];

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: const BoxDecoration(
          color: Color(0xFFFFFAF0),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: Color(0xFFD4AF37), width: 1.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withOpacity(0.6),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(period.icon, color: const Color(0xFF8B1E1E), size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    period.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF380710),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF6B584C)),
                ),
              ],
            ),
            if (_statusDetail.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3D6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0C475)),
                ),
                child: Text(
                  _isCompleted
                      ? (lang == 'kn' ? '🙏 ನಿತ್ಯ ವಿಧಿ ಪೂರ್ಣಗೊಂಡಿದೆ. ಶುಭವಾಗಲಿ!' : '🙏 Nitya Vidhi completed. Blessed day ahead!')
                      : _statusDetail,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF5E1010),
                  ),
                ),
              ),
            ],
            if (_isCompleted && !_sankalpaSynced)
              Builder(
                builder: (ctx) {
                  SankalpaModel? eligible;
                  SankalpaService? service;
                  try {
                    service = Provider.of<SankalpaService>(ctx, listen: false);
                    eligible = service.findCheckInEligibleForCategory('pooja');
                  } catch (_) {}
                  if (eligible == null || service == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          HapticFeedback.mediumImpact();
                          await service!.checkInToday(eligible!.id);
                          if (mounted) setState(() => _sankalpaSynced = true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 38),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.verified_rounded, size: 17),
                        label: Text(
                          lang == 'kn'
                              ? '🙏 ಸಂಕಲ್ಪ ದಿನ ${eligible.completedDays + 1}/${eligible.targetDays} ಗುರುತಿಸಿ'
                              : '🙏 Log Sankalpa Day ${eligible.completedDays + 1}/${eligible.targetDays}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 14),
            ...List.generate(4, (i) {
              final isCurrent = _isRunning && _activeStep == i;
              final isDone = _isCompleted || (_isRunning && i < _activeStep);
              return InkWell(
                onTap: () => _runFromStep(i),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isCurrent ? const Color(0xFF8B1E1E) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isCurrent
                          ? const Color(0xFFD4AF37)
                          : isDone
                              ? const Color(0xFF81C784)
                              : const Color(0xFFE8D8B8),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : isCurrent
                                ? Icons.graphic_eq_rounded
                                : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: isCurrent
                            ? const Color(0xFFFFD700)
                            : isDone
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFF8B776A),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${i + 1}. ${stepTitles[i]}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isCurrent ? Colors.white : const Color(0xFF380710),
                          ),
                        ),
                      ),
                      if (isCurrent)
                        const Text(
                          'LIVE',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFFFE082)),
                        ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isRunning ? _stopRoutine : () => _runFromStep(_activeStep),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF8B1E1E),
                      side: const BorderSide(color: Color(0xFF8B1E1E)),
                      minimumSize: const Size(0, 42),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: Icon(_isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 18),
                    label: Text(
                      _isRunning
                          ? (lang == 'kn' ? 'ನಿಲ್ಲಿಸಿ' : 'Stop')
                          : (lang == 'kn' ? 'ಪುನಃ ಪ್ರಾರಂಭಿಸಿ' : 'Replay Step'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (_activeStep < 3)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _runFromStep(_activeStep + 1),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B1E1E),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 42),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.skip_next_rounded, size: 18),
                      label: Text(
                        lang == 'kn' ? 'ಮುಂದಿನ ಹಂತ' : 'Next Step',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
