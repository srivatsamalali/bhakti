import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../repositories/song_repository.dart';
import '../../../services/audio/audio_player_service.dart';
import '../../../services/audio/bhagavatam_speech_engine.dart';
import '../../../services/panchanga/panchanga_service.dart';
import '../../../services/preferences/preferences_service.dart';
import '../../../services/wisdom/daily_gita_service.dart';
import '../../japa/japa_mala_screen.dart';

/// Elders / Grandma "Sarala Darshana" High-Contrast Simplified Home Sanctuary.
/// Presents 4 extra-large, zero-clutter daily devotional tiles with 1-tap spoken audio.
class SaralaDarshanaView extends StatefulWidget {
  const SaralaDarshanaView({super.key});

  @override
  State<SaralaDarshanaView> createState() => _SaralaDarshanaViewState();
}

class _SaralaDarshanaViewState extends State<SaralaDarshanaView> {
  bool _isSpeakingGita = false;
  bool _isSpeakingPanchanga = false;

  @override
  void initState() {
    super.initState();
    BhagavatamSpeechEngine.instance.init();
  }

  @override
  void dispose() {
    if (_isSpeakingGita || _isSpeakingPanchanga) {
      BhagavatamSpeechEngine.instance.stop();
    }
    super.dispose();
  }

  Future<void> _toggleListenGitaAndMeaning(String lang) async {
    HapticFeedback.mediumImpact();
    if (_isSpeakingGita) {
      await BhagavatamSpeechEngine.instance.stop();
      if (mounted) setState(() => _isSpeakingGita = false);
      return;
    }

    setState(() {
      _isSpeakingPanchanga = false;
      _isSpeakingGita = true;
    });

    final shlokaNum = await DailyBhagavadGitaService.getDeviceDayShlokaNumber();
    final gita = await DailyBhagavadGitaService.fetchShlokaForNumber(shlokaNum, targetLang: lang);
    if (!mounted || !_isSpeakingGita) return;

    await BhagavatamSpeechEngine.instance.chantVerse(
      id: 'sarala_gita_verse',
      verseText: gita.getVerse(lang),
      targetLang: lang,
      bhava: BhavaEmotion.sharanagati,
    );
    if (!mounted || !_isSpeakingGita) return;

    final meaning = gita.getMeaning(lang);
    if (meaning.trim().isNotEmpty) {
      await BhagavatamSpeechEngine.instance.narrateMeaning(
        id: 'sarala_gita_meaning',
        meaningText: meaning,
        targetLang: lang,
        bhava: BhavaEmotion.sharanagati,
        onComplete: () {
          if (mounted) setState(() => _isSpeakingGita = false);
        },
      );
    } else if (mounted) {
      setState(() => _isSpeakingGita = false);
    }
  }

  Future<void> _toggleListenPanchanga(PanchangaData data, String lang) async {
    HapticFeedback.mediumImpact();
    if (_isSpeakingPanchanga) {
      await BhagavatamSpeechEngine.instance.stop();
      if (mounted) setState(() => _isSpeakingPanchanga = false);
      return;
    }

    setState(() {
      _isSpeakingGita = false;
      _isSpeakingPanchanga = true;
    });

    final spoken = PanchangaService.buildSpokenPanchangaSummary(data, lang);
    await BhagavatamSpeechEngine.instance.narrateMeaning(
      id: 'sarala_panchanga',
      meaningText: spoken,
      targetLang: lang,
      bhava: BhavaEmotion.tattvaJnana,
      onComplete: () {
        if (mounted) setState(() => _isSpeakingPanchanga = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesService>();
    final panchanga = context.watch<PanchangaService>().getTodayPanchanga(prefs.getSelectedLanguage());
    final songRepo = context.watch<SongRepository>();
    final player = context.watch<AudioPlayerService>();
    final lang = prefs.getSelectedLanguage();
    final isKn = lang == 'kn';
    final isHi = lang == 'hi' || lang == 'mr';

    final favIds = prefs.getFavoriteSongIds();
    final favSongs = songRepo.allSongs.where((s) => favIds.contains(s.id)).toList();
    final playList = favSongs.isNotEmpty ? favSongs : songRepo.allSongs;
    final isPlayingMusic = player.isPlaying;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Sarala Darshana Header Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4DC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFD4AF37), width: 1.4),
            ),
            child: Row(
              children: [
                const Text('🪷', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isKn
                        ? 'ಸರಳ ದರ್ಶನ (ಹಿರಿಯರ ಸುಲಭ ನೋಟ)'
                        : isHi
                            ? 'सरल दर्शन (सहज भक्ति मोड)'
                            : 'Sarala Darshana (Easy Mode)',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3B060F),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => prefs.setSaralaMode(false),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF7A1C28),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(0, 32),
                  ),
                  child: Text(
                    isKn ? 'ಪೂರ್ಣ ನೋಟ' : 'Full View',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Tile 1: Giant Gita Verse + Meaning Audio
          _SaralaBigTile(
            icon: _isSpeakingGita ? Icons.stop_circle_rounded : Icons.menu_book_rounded,
            emoji: '🕉️',
            title: isKn
                ? (_isSpeakingGita ? 'ಗೀತಾ ಶ್ರವಣ ನಿಲ್ಲಿಸಿ' : 'ದಿನದ ಭಗವದ್ಗೀತೆ & ಭಾವಾರ್ಥ ಕೇಳಿ')
                : isHi
                    ? (_isSpeakingGita ? 'गीता श्रवण रोकें' : 'आज की गीता व भावार्थ सुनें')
                    : (_isSpeakingGita ? 'Stop Gita Audio' : 'Listen Today\'s Gita & Meaning'),
            subtitle: isKn
                ? 'ನಿಮ್ಮ ಭಾಷೆಯಲ್ಲಿ ಶ್ಲೋಕ ಮತ್ತು ಸರಳ ವಿವರಣೆ'
                : 'Clear voice chanting & native meaning',
            backgroundColor: _isSpeakingGita ? const Color(0xFFB91C1C) : const Color(0xFF7A1C28),
            foregroundColor: Colors.white,
            accentColor: const Color(0xFFFFD700),
            onTap: () => _toggleListenGitaAndMeaning(lang),
          ),
          const SizedBox(height: 12),

          // Tile 2: Giant Today's Panchanga Read-Aloud
          _SaralaBigTile(
            icon: _isSpeakingPanchanga ? Icons.stop_circle_rounded : Icons.wb_sunny_rounded,
            emoji: '🗓️',
            title: isKn
                ? (_isSpeakingPanchanga ? 'ಪಂಚಾಂಗ ನಿಲ್ಲಿಸಿ' : 'ಇಂದಿನ ಪಂಚಾಂಗ ಕೇಳಿ')
                : isHi
                    ? (_isSpeakingPanchanga ? 'पंचांग रोकें' : 'आज का पंचांग सुनें')
                    : (_isSpeakingPanchanga ? 'Stop Panchanga' : 'Listen Today\'s Panchanga'),
            subtitle: '${panchanga.tithi} • ${panchanga.rahuKalam}',
            backgroundColor: _isSpeakingPanchanga ? const Color(0xFF1B5E20) : const Color(0xFFFFF8E8),
            foregroundColor: _isSpeakingPanchanga ? Colors.white : const Color(0xFF3B060F),
            accentColor: _isSpeakingPanchanga ? const Color(0xFFFFE082) : const Color(0xFF8B1E1E),
            borderColor: const Color(0xFFD4AF37),
            onTap: () => _toggleListenPanchanga(panchanga, lang),
          ),
          const SizedBox(height: 12),

          // Tile 3: Giant Play Favorites / Sacred Bhajans
          _SaralaBigTile(
            icon: isPlayingMusic ? Icons.pause_circle_filled_rounded : Icons.music_note_rounded,
            emoji: '🎶',
            title: isKn
                ? (isPlayingMusic ? 'ಭಜನೆ ನಿಲ್ಲಿಸಿ' : 'ನನ್ನ ಪ್ರಿಯ ಭಜನೆ / ಸ್ತೋತ್ರ ಕೇಳಿ')
                : isHi
                    ? (isPlayingMusic ? 'भजन रोकें' : 'प्रिय भजन व स्तोत्र सुनें')
                    : (isPlayingMusic ? 'Pause Sacred Music' : 'Play My Favorite Bhajans'),
            subtitle: playList.isNotEmpty
                ? playList.first.title
                : (isKn ? 'ಪವಿತ್ರ ಭಜನೆಗಳು' : 'Sacred Devotional Playlist'),
            backgroundColor: const Color(0xFFFFF8E8),
            foregroundColor: const Color(0xFF3B060F),
            accentColor: const Color(0xFF8B1E1E),
            borderColor: const Color(0xFFD4AF37),
            onTap: () {
              HapticFeedback.mediumImpact();
              if (isPlayingMusic) {
                player.pause();
              } else if (player.currentSong != null) {
                player.resume();
              } else if (playList.isNotEmpty) {
                player.playSong(playList.first, newQueue: playList);
              }
            },
          ),
          const SizedBox(height: 12),

          // Tile 4: Giant 108 Japa Counter Launch
          _SaralaBigTile(
            icon: Icons.fingerprint_rounded,
            emoji: '📿',
            title: isKn
                ? '೧೦೮ ಜಪ ಮಾಲೆ ತೆರೆಯಿರಿ'
                : isHi
                    ? '१०८ जप माला खोलें'
                    : 'Open 108 Japa Mala Counter',
            subtitle: isKn ? 'ದೊಡ್ಡ ಸ್ಪರ್ಶ ಗುಂಡಿ ಮತ್ತು ಸ್ವಯಂ ಪಠಣ' : 'Large touch beads & hands-free pacer',
            backgroundColor: const Color(0xFFFFF8E8),
            foregroundColor: const Color(0xFF3B060F),
            accentColor: const Color(0xFF8B1E1E),
            borderColor: const Color(0xFFD4AF37),
            onTap: () {
              HapticFeedback.mediumImpact();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const JapaMalaScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SaralaBigTile extends StatelessWidget {
  final IconData icon;
  final String emoji;
  final String title;
  final String subtitle;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color accentColor;
  final Color? borderColor;
  final VoidCallback onTap;

  const _SaralaBigTile({
    required this.icon,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.accentColor,
    this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: borderColor ?? const Color(0xFFD4AF37),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 30)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        color: foregroundColor,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: foregroundColor.withOpacity(0.82),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(icon, size: 32, color: accentColor),
            ],
          ),
        ),
      ),
    );
  }
}
