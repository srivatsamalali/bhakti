import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/temple_theme.dart';
import '../../services/audio/bhagavatam_speech_engine.dart';
import '../../services/preferences/preferences_service.dart';
import '../../services/wisdom/srimad_bhagavatam_service.dart';

/// Full Sacred Explorer & Reciter for Srimad Bhagavatam (12 Skandhas, 335 Adhyayas).
/// Features authentic conjunction (Sandhi/Samasa) speech synthesis, emotional Bhava intonation,
/// complete Adhyaya catalog, dual audio playback (Verse Chant & Meaning Narration), and parayana navigation.
class BhagavatamScreen extends StatefulWidget {
  final int initialSkandha;

  const BhagavatamScreen({
    super.key,
    this.initialSkandha = 1,
  });

  @override
  State<BhagavatamScreen> createState() => _BhagavatamScreenState();
}

class _BhagavatamScreenState extends State<BhagavatamScreen> with SingleTickerProviderStateMixin {
  late int _selectedSkandhaNumber;
  late final TabController _tabController;
  final BhagavatamSpeechEngine _speechEngine = BhagavatamSpeechEngine.instance;
  String? _currentlyPlayingId;
  double _fontSizeScale = 1.0;
  bool _showAdhyayasList = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedSkandhaNumber = widget.initialSkandha.clamp(1, 12);
    _tabController = TabController(
      length: 12,
      vsync: this,
      initialIndex: _selectedSkandhaNumber - 1,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _selectedSkandhaNumber = _tabController.index + 1;
        });
      }
    });
    _speechEngine.init();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _speechEngine.stop();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleChantVerse(BhagavatamShloka shloka, String lang) async {
    if (_currentlyPlayingId == shloka.id) {
      await _speechEngine.stop();
      if (mounted) setState(() => _currentlyPlayingId = null);
      return;
    }

    setState(() => _currentlyPlayingId = shloka.id);
    await _speechEngine.chantVerse(
      id: shloka.id,
      verseText: lang == 'kn' ? shloka.getVerse('kn') : shloka.sanskrit,
      targetLang: lang,
      onComplete: () {
        if (mounted) setState(() => _currentlyPlayingId = null);
      },
    );
  }

  Future<void> _toggleNarrateMeaning(BhagavatamShloka shloka, String lang) async {
    final meaningId = '${shloka.id}_meaning';
    if (_currentlyPlayingId == meaningId) {
      await _speechEngine.stop();
      if (mounted) setState(() => _currentlyPlayingId = null);
      return;
    }

    setState(() => _currentlyPlayingId = meaningId);
    await _speechEngine.narrateMeaning(
      id: shloka.id,
      meaningText: shloka.getMeaning(lang),
      targetLang: lang,
      onComplete: () {
        if (mounted) setState(() => _currentlyPlayingId = null);
      },
    );
  }

  void _copyShloka(BhagavatamShloka shloka, String lang) {
    final text = '📜 ${shloka.getReference(lang)}\n${shloka.significance != null ? "✨ ${shloka.significance}\n" : ""}\n${shloka.sanskrit}\n\n'
        '${shloka.getVerse(lang)}\n\n'
        '📖 ಭಾವಾರ್ಥ:\n${shloka.getMeaning(lang)}\n\n'
        '— ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾಪುರಾಣ • ಭಕ್ತಿ ಆಪ್';
    Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ಭಾಗವತ ಶ್ಲೋಕ ನಕಲಿಸಲಾಗಿದೆ (Copied to Clipboard)'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareShloka(BhagavatamShloka shloka, String lang) {
    final text = '📜 ${shloka.getReference(lang)}\n${shloka.significance != null ? "✨ ${shloka.significance}\n" : ""}\n${shloka.sanskrit}\n\n'
        '${shloka.getVerse(lang)}\n\n'
        '📖 ಭಾವಾರ್ಥ:\n${shloka.getMeaning(lang)}\n\n'
        '— ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾಪುರಾಣ • ಭಕ್ತಿ ಆಪ್';
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesService>();
    final currentLang = prefs.getSelectedLanguage();
    final templeTheme = TempleTheme.fromId(prefs.getTempleThemeId());
    final currentSkandha = SrimadBhagavatamService.getSkandha(_selectedSkandhaNumber)!;
    final skandhaShlokas = SrimadBhagavatamService.getShlokasForSkandha(_selectedSkandhaNumber);
    final skandhaAdhyayas = SrimadBhagavatamService.getAdhyayasForSkandha(_selectedSkandhaNumber);

    // Filter adhyayas if searching
    final filteredAdhyayas = _searchQuery.isEmpty
        ? skandhaAdhyayas
        : skandhaAdhyayas.where((a) {
            final t = a.getTitle(currentLang).toLowerCase();
            final th = a.getTheme(currentLang).toLowerCase();
            final q = _searchQuery.toLowerCase();
            return t.contains(q) || th.contains(q);
          }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFBF8F2),
      appBar: AppBar(
        backgroundColor: templeTheme.primaryColor,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentLang == 'kn'
                  ? 'ಶ್ರೀಮದ್ಭಾಗವತ ಮಹಾಪುರಾಣ'
                  : currentLang == 'te'
                      ? 'శ్రీమద్భాగవత మహాపురాణము'
                      : currentLang == 'hi'
                          ? 'श्रीमद्भागवत महापुराण'
                          : 'Śrīmad Bhāgavata Mahāpurāṇa',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
            const Text(
              'ದ್ವಾದಶ ಸ್ಕಂಧಗಳು • ೩೩೫ ಅಧ್ಯಾಯಗಳು • ೧೮,೦೦೦ ಶ್ಲೋಕಗಳು',
              style: TextStyle(
                fontSize: 10.5,
                color: Color(0xFFFFE082),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          // Text size adjuster
          IconButton(
            tooltip: 'ಅಕ್ಷರ ಗಾತ್ರ (Font Size)',
            icon: Icon(
              _fontSizeScale > 1.1 ? Icons.format_size_rounded : Icons.text_fields_rounded,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () {
              setState(() {
                if (_fontSizeScale == 1.0) {
                  _fontSizeScale = 1.18;
                } else if (_fontSizeScale > 1.1) {
                  _fontSizeScale = 1.32;
                } else {
                  _fontSizeScale = 1.0;
                }
              });
            },
          ),

          // Language Selector Dropdown
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.22),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white30, width: 0.8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: currentLang,
                dropdownColor: const Color(0xFF380710),
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white, size: 18),
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                items: const [
                  DropdownMenuItem(value: 'kn', child: Text('ಕನ್ನಡ')),
                  DropdownMenuItem(value: 'te', child: Text('తెలుగు')),
                  DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                  DropdownMenuItem(value: 'ta', child: Text('தமிழ்')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: (newLang) {
                  if (newLang != null) {
                    prefs.setSelectedLanguage(newLang);
                  }
                },
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFFFFD700),
          indicatorWeight: 3.2,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          tabs: List.generate(12, (index) {
            final sNum = index + 1;
            final label = currentLang == 'kn'
                ? 'ಸ್ಕಂಧ $sNum'
                : currentLang == 'te'
                    ? 'స్కంధం $sNum'
                    : currentLang == 'hi'
                        ? 'स्कन्ध $sNum'
                        : 'Canto $sNum';
            return Tab(text: label);
          }),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Skandha Hero Banner
            _buildSkandhaHeroCard(currentSkandha, currentLang, templeTheme),

            const SizedBox(height: 12),

            // 2. Search & Adhyaya Filter Bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5DDD0), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                style: const TextStyle(fontSize: 13, color: Color(0xFF2C1810)),
                decoration: InputDecoration(
                  hintText: currentLang == 'kn'
                      ? 'ಅಧ್ಯಾಯ, ಪ್ರಸಂಗ ಅಥವಾ ಶ್ಲೋಕ ಹುಡುಕಿ...'
                      : 'Search chapter, topic or prayer...',
                  hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Color(0xFF8B1E1E)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // 3. Toggle Button between "Parayana Shlokas" & "All Adhyayas Catalog"
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: !_showAdhyayasList ? const Color(0xFFFFF3E0) : Colors.white,
                      side: BorderSide(
                        color: !_showAdhyayasList ? const Color(0xFFB8860B) : const Color(0xFFD4C8B0),
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                    ),
                    onPressed: () => setState(() => _showAdhyayasList = false),
                    icon: const Icon(Icons.menu_book_rounded, size: 16, color: Color(0xFF8B1E1E)),
                    label: Text(
                      currentLang == 'kn' ? 'ಪವಿತ್ರ ಶ್ಲೋಕಗಳು' : 'Parayana Verses',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF8B1E1E)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _showAdhyayasList ? const Color(0xFFFFF3E0) : Colors.white,
                      side: BorderSide(
                        color: _showAdhyayasList ? const Color(0xFFB8860B) : const Color(0xFFD4C8B0),
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                    ),
                    onPressed: () => setState(() => _showAdhyayasList = true),
                    icon: const Icon(Icons.format_list_bulleted_rounded, size: 16, color: Color(0xFF8B1E1E)),
                    label: Text(
                      currentLang == 'kn'
                          ? 'ಸಮಸ್ತ ಅಧ್ಯಾಯಗಳು (${currentSkandha.totalAdhyayas})'
                          : 'All Chapters (${currentSkandha.totalAdhyayas})',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF8B1E1E)),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 4. Content Switcher
            if (_showAdhyayasList) ...[
              // All Adhyayas Catalog
              ...filteredAdhyayas.map(
                (adhyaya) => _buildAdhyayaCard(adhyaya, currentLang, templeTheme),
              ),
            ] else ...[
              // Parayana Shlokas
              if (skandhaShlokas.isNotEmpty) ...[
                ...skandhaShlokas.map(
                  (shloka) => _buildShlokaCard(shloka, currentLang, templeTheme),
                ),
              ] else ...[
                _buildSkandhaInfoOverview(currentSkandha, currentLang, templeTheme),
              ],
            ],

            const SizedBox(height: 20),

            // 5. Quick Parayana Nav Pills
            _buildCelebratedParayanaNav(currentLang),
          ],
        ),
      ),
    );
  }

  Widget _buildSkandhaHeroCard(BhagavatamSkandha skandha, String lang, TempleTheme theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.primaryColor,
            theme.primaryColor.withOpacity(0.85),
            const Color(0xFF2C0409),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withOpacity(0.24),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFD700), width: 1),
                ),
                child: Text(
                  skandha.sanskritName,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFE082),
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              Text(
                '${skandha.totalVerses} ಶ್ಲೋಕಗಳು',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            skandha.getName(lang),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            skandha.getTheme(lang),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFFD54F),
            ),
          ),
          const SizedBox(height: 10),
          const Divider(color: Colors.white24, thickness: 0.8),
          const SizedBox(height: 6),
          Text(
            skandha.getSummary(lang),
            style: TextStyle(
              fontSize: 12.5 * _fontSizeScale,
              color: Colors.white.withOpacity(0.92),
              height: 1.48,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdhyayaCard(BhagavatamAdhyaya adhyaya, String lang, TempleTheme theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8DCB8), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE0C475), width: 1),
          ),
          child: Center(
            child: Text(
              '${adhyaya.adhyaya}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8B1E1E),
              ),
            ),
          ),
        ),
        title: Text(
          adhyaya.getTitle(lang),
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C1810),
          ),
        ),
        subtitle: Text(
          adhyaya.getTheme(lang),
          style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF7A4A1E),
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: adhyaya.isFeaturedParayana
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'ಪಾರಾಯಣ',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF8B1E1E)),
                ),
              )
            : const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Colors.grey),
        onTap: () {
          if (adhyaya.shlokas.isNotEmpty) {
            setState(() => _showAdhyayasList = false);
          } else {
            HapticFeedback.lightImpact();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${adhyaya.getTitle(lang)} ವಿವರ ಸಿದ್ಧವಾಗುತ್ತಿದೆ...'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildShlokaCard(BhagavatamShloka shloka, String lang, TempleTheme theme) {
    final isChanting = _currentlyPlayingId == shloka.id;
    final isNarrating = _currentlyPlayingId == '${shloka.id}_meaning';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8DCB8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB8860B).withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF9ED),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: Border(bottom: BorderSide(color: Color(0xFFF0E0C0), width: 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    shloka.getReference(lang),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B1E1E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (shloka.significance != null) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5E6CC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        shloka.significance!,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B1818),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sanskrit Devanagari Box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFF8E7), Color(0xFFFFEDD0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE0C475), width: 1.2),
                  ),
                  child: SelectableText(
                    shloka.sanskrit,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.5 * _fontSizeScale,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF3B060F),
                      fontFamily: 'serif',
                      height: 1.6,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),

                // Kannada Script Transliteration
                if (lang == 'kn' && shloka.verseByLang.containsKey('kn')) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCF9F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE8E0D0), width: 0.8),
                    ),
                    child: SelectableText(
                      shloka.verseByLang['kn']!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5 * _fontSizeScale,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF7C2D12),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],

                // Telugu Script Transliteration
                if (lang == 'te' && shloka.verseByLang.containsKey('te')) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCF9F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE8E0D0), width: 0.8),
                    ),
                    child: SelectableText(
                      shloka.verseByLang['te']!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5 * _fontSizeScale,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF7C2D12),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                // Divine Meaning Box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.circular(12),
                    border: const Border(
                      left: BorderSide(color: Color(0xFFC8932C), width: 3.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.menu_book_rounded, size: 14, color: Color(0xFF8B1E1E)),
                              const SizedBox(width: 6),
                              Text(
                                lang == 'kn'
                                    ? 'ದೈವಿಕ ಭಾವಾರ್ಥ'
                                    : lang == 'te'
                                        ? 'దివ్య భావార్ధము'
                                        : 'Sacred Meaning',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF8B1E1E),
                                ),
                              ),
                            ],
                          ),
                          // Dedicated Audio Narration of Meaning Button
                          InkWell(
                            onTap: () => _toggleNarrateMeaning(shloka, lang),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isNarrating ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
                                    size: 14,
                                    color: const Color(0xFF8B1E1E),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    isNarrating
                                        ? (lang == 'kn' ? 'ನಿಲ್ಲಿಸಿ' : 'Stop')
                                        : (lang == 'kn' ? 'ಭಾವಾರ್ಥ ಆಲಿಸಿ' : 'Listen Meaning'),
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF8B1E1E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SelectableText(
                        shloka.getMeaning(lang),
                        style: TextStyle(
                          fontSize: 13 * _fontSizeScale,
                          color: const Color(0xFF2C1810),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Action Bar (Chant Verse with Conjunctions & Sandhi handling, Copy, Share)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isChanting ? const Color(0xFFB8860B) : const Color(0xFF7A1426),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _toggleChantVerse(shloka, lang),
                        icon: Icon(
                          isChanting ? Icons.stop_rounded : Icons.record_voice_over_rounded,
                          size: 16,
                        ),
                        label: Text(
                          isChanting
                              ? (lang == 'kn' ? 'ಪಠಣ ನಿಲ್ಲಿಸಿ' : 'Stop Recitation')
                              : (lang == 'kn' ? 'ಶ್ಲೋಕ ಪಠಣ ಆಲಿಸಿ (ಸಂಧಿ ಶುದ್ಧ)' : 'Chant Verse (Vedic Meter)'),
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'ನಕಲಿಸಿ (Copy)',
                      icon: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF6B1818)),
                      onPressed: () => _copyShloka(shloka, lang),
                    ),
                    IconButton(
                      tooltip: 'ಶುಭ ಹಾರೈಸಿ (Share)',
                      icon: const Icon(Icons.share_rounded, size: 18, color: Color(0xFF6B1818)),
                      onPressed: () => _shareShloka(shloka, lang),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkandhaInfoOverview(BhagavatamSkandha skandha, String lang, TempleTheme theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8DDC0), width: 1.2),
      ),
      child: Column(
        children: [
          const Icon(Icons.temple_hindu_rounded, size: 36, color: Color(0xFFB8860B)),
          const SizedBox(height: 10),
          Text(
            '${skandha.getName(lang)} • ${skandha.totalAdhyayas} ಅಧ್ಯಾಯಗಳು',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF380710),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            skandha.getSummary(lang),
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF4A3B32),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCelebratedParayanaNav(String lang) {
    final celebrations = [
      {'title': 'ಚತುಶ್ಶ್ಲೋಕೀ ಭಾಗವತ', 'skandha': 2},
      {'title': 'ಗಜೇಂದ್ರ ಮೋಕ್ಷ', 'skandha': 8},
      {'title': 'ಗೋಪೀ ಗೀತೆ', 'skandha': 10},
      {'title': 'ಕುಂತೀ ಸ್ತುತಿ', 'skandha': 1},
      {'title': 'ಭೀಷ್ಮ ಸ್ತುತಿ', 'skandha': 1},
      {'title': 'ಧ್ರುವ ಸ್ತುತಿ', 'skandha': 4},
      {'title': 'ಉದ್ಧವ ಗೀತೆ', 'skandha': 11},
      {'title': 'ಕಲಿ ಸಂಕೀರ್ತನ', 'skandha': 12},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '✨ ಪ್ರಸಿದ್ಧ ಪಾರಾಯಣ ಪ್ರಕರಣಗಳು (Quick Parayana Access)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF380710),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: celebrations.map((c) {
            final targetSkandha = c['skandha'] as int;
            return ActionChip(
              backgroundColor: const Color(0xFFFFF9ED),
              side: const BorderSide(color: Color(0xFFD4AF37), width: 1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              avatar: const Icon(Icons.auto_stories_rounded, size: 14, color: Color(0xFF8B1E1E)),
              label: Text(
                c['title'] as String,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B1E1E),
                ),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                _tabController.animateTo(targetSkandha - 1);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
