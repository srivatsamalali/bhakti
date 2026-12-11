import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/localization/devotional_localizations.dart';
import '../../services/preferences/preferences_service.dart';
import '../../widgets/sacred_geometry_watermark.dart';
import 'sankalpa_model.dart';
import 'sankalpa_service.dart';

class SankalpaScreen extends StatefulWidget {
  const SankalpaScreen({super.key});

  @override
  State<SankalpaScreen> createState() => _SankalpaScreenState();
}

class _SankalpaScreenState extends State<SankalpaScreen> {
  @override
  Widget build(BuildContext context) {
    final sankalpaService = context.watch<SankalpaService>();
    final active = sankalpaService.activeSankalpa;
    final currentLang = context.watch<PreferencesService>().getSelectedLanguage();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF7A1C28)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          DevotionalLocalizations.sankalpaTitle(currentLang),
          style: const TextStyle(
            color: Color(0xFF7A1C28),
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            tooltip: DevotionalLocalizations.newVow(currentLang),
            icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF7A1C28)),
            onPressed: () => _showCreateSankalpaDialog(context, currentLang),
          ),
        ],
      ),
      body: Stack(
        children: [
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
            child: active == null
                ? _buildEmptyState(context, currentLang)
                : _buildActiveSankalpaView(context, active, sankalpaService, currentLang),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String currentLang) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFAF4EB),
                border: Border.all(color: const Color(0xFFE8DCC8), width: 1.5),
              ),
              child: const Icon(Icons.fireplace_rounded, color: Color(0xFF7A1C28), size: 64),
            ),
            const SizedBox(height: 20),
            Text(
              DevotionalLocalizations.emptySankalpaTitle(currentLang),
              style: const TextStyle(color: Color(0xFF7A1C28), fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              DevotionalLocalizations.emptySankalpaDesc(currentLang),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF6B584C), fontSize: 13.5, height: 1.4),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showCreateSankalpaDialog(context, currentLang),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7A1C28),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: const BorderSide(color: Color(0xFFD4AF37), width: 1.2),
                ),
                elevation: 4,
              ),
              icon: const Icon(Icons.add_rounded, color: Color(0xFFFFD54F)),
              label: Text(
                DevotionalLocalizations.takeVowBtn(currentLang),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSankalpaView(
    BuildContext context,
    SankalpaModel sankalpa,
    SankalpaService service,
    String currentLang,
  ) {
    final isDoneToday = sankalpa.isCompletedToday;
    final progress = sankalpa.progressPercentage;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Divine Flame & Streak Banner Card (Royal Ivory & Gold)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE8DCC8), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFC8A050).withOpacity(0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF4EB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE8DCC8), width: 0.8),
                      ),
                      child: Text(
                        DevotionalLocalizations.categoryName(sankalpa.category, currentLang),
                        style: const TextStyle(
                          color: Color(0xFF7A1C28),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFF9100), size: 20),
                        const SizedBox(width: 4),
                        Text(
                          DevotionalLocalizations.streakText(currentLang, sankalpa.currentStreak),
                          style: const TextStyle(
                            color: Color(0xFFB85D00),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  sankalpa.title,
                  style: const TextStyle(
                    color: Color(0xFF7A1C28),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  sankalpa.intention,
                  style: const TextStyle(color: Color(0xFF6B584C), fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Radial / Linear Progress
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: const Color(0xFFF3EDE4),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF7A1C28)),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DevotionalLocalizations.dayProgress(currentLang, sankalpa.completedDays, sankalpa.targetDays),
                      style: const TextStyle(color: Color(0xFF2B1810), fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    Text(
                      DevotionalLocalizations.fulfilledText(currentLang, (progress * 100).toInt()),
                      style: const TextStyle(color: Color(0xFF7A1C28), fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Check-In Today Button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: isDoneToday
                  ? null
                  : () async {
                      HapticFeedback.heavyImpact();
                      final success = await service.checkInToday(sankalpa.id);
                      if (success && context.mounted) {
                        _showCheckInCelebration(context, sankalpa.completedDays + 1, currentLang);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: isDoneToday ? const Color(0xFF2E7D32) : const Color(0xFF7A1C28),
                disabledBackgroundColor: const Color(0xFFE8F5E9),
                foregroundColor: Colors.white,
                disabledForegroundColor: const Color(0xFF2E7D32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(27),
                  side: BorderSide(
                    color: isDoneToday ? const Color(0xFF81C784) : const Color(0xFFD4AF37),
                    width: 1.2,
                  ),
                ),
                elevation: 4,
              ),
              icon: Icon(
                isDoneToday ? Icons.check_circle_rounded : Icons.flare_rounded,
                color: isDoneToday ? const Color(0xFF2E7D32) : const Color(0xFFFFD54F),
              ),
              label: Text(
                isDoneToday
                    ? DevotionalLocalizations.devotionCompletedBtn(currentLang)
                    : DevotionalLocalizations.completeTodayBtn(currentLang),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 3. Spiritual Milestone / Badge Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE8DCC8), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFC8A050).withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFAF4EB),
                    border: Border.all(color: const Color(0xFFE8DCC8)),
                  ),
                  child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFF7A1C28), size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DevotionalLocalizations.rankTitle(currentLang),
                        style: const TextStyle(color: Color(0xFF8C6D3B), fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        sankalpa.getSpiritualBadge(currentLang),
                        style: const TextStyle(
                          color: Color(0xFF7A1C28),
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 4. Mandala Days Grid (Interactive Tracker)
          Text(
            DevotionalLocalizations.sadhanaCalendar(currentLang),
            style: const TextStyle(color: Color(0xFF7A1C28), fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE8DCC8), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFC8A050).withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: sankalpa.targetDays,
              itemBuilder: (context, index) {
                final dayNum = index + 1;
                final isCompleted = dayNum <= sankalpa.completedDays;
                final isCurrent = dayNum == sankalpa.completedDays + 1;

                return Container(
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? const Color(0xFF7A1C28)
                        : (isCurrent ? const Color(0xFFFAF4EB) : const Color(0xFFFBF8F4)),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isCompleted
                          ? const Color(0xFFD4AF37)
                          : (isCurrent ? const Color(0xFF7A1C28) : const Color(0xFFE8DCC8)),
                      width: isCompleted || isCurrent ? 1.4 : 0.8,
                    ),
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check_rounded, color: Color(0xFFFFD54F), size: 16)
                        : Text(
                            '$dayNum',
                            style: TextStyle(
                              color: isCurrent ? const Color(0xFF7A1C28) : const Color(0xFF8C6D3B),
                              fontSize: 12,
                              fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  void _showCheckInCelebration(BuildContext context, int day, String currentLang) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFE8DCC8), width: 1.5),
        ),
        title: Column(
          children: [
            const Icon(Icons.stars_rounded, color: Color(0xFF7A1C28), size: 48),
            const SizedBox(height: 8),
            Text(
              DevotionalLocalizations.checkInCelebrationTitle(currentLang),
              style: const TextStyle(color: Color(0xFF7A1C28), fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Text(
          DevotionalLocalizations.checkInCelebrationMsg(currentLang, day),
          style: const TextStyle(color: Color(0xFF6B584C), height: 1.4),
          textAlign: TextAlign.center,
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7A1C28),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Hari Om Tat Sat'),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateSankalpaDialog(BuildContext context, String currentLang) {
    int targetDays = 21;
    bool isCustomDays = false;
    String category = 'pooja';
    final initialPreset = DevotionalLocalizations.getPresetVow(category, targetDays, currentLang);
    final titleController = TextEditingController(text: initialPreset['title']);
    final intentionController = TextEditingController(text: initialPreset['intention']);
    final customDaysController = TextEditingController(text: '$targetDays');
    const quickDayPresets = [3, 5, 7, 11, 21, 48, 108];

    void updateTitleForDays(int newDays) {
      final preset = DevotionalLocalizations.getPresetVow(category, newDays, currentLang);
      titleController.text = preset['title'] ?? '$newDays-Day Vow';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: Color(0xFFE8DCC8), width: 1.2),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DevotionalLocalizations.beginSankalpa(currentLang),
                      style: const TextStyle(color: Color(0xFF7A1C28), fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      DevotionalLocalizations.sadhanaTypeLabel(currentLang),
                      style: const TextStyle(color: Color(0xFF6B584C), fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          {'key': 'pooja', 'icon': Icons.fireplace_rounded},
                          {'key': 'japa', 'icon': Icons.fingerprint_rounded},
                          {'key': 'stotra', 'icon': Icons.menu_book_rounded},
                          {'key': 'dhyana', 'icon': Icons.self_improvement_rounded},
                        ].map((cat) {
                          final catKey = cat['key'] as String;
                          final isSelected = category == catKey;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              avatar: Icon(
                                cat['icon'] as IconData,
                                size: 16,
                                color: isSelected ? Colors.white : const Color(0xFF7A1C28),
                              ),
                              label: Text(DevotionalLocalizations.categoryName(catKey, currentLang)),
                              selected: isSelected,
                              selectedColor: const Color(0xFF7A1C28),
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isSelected ? const Color(0xFF7A1C28) : const Color(0xFFE8DCC8),
                                ),
                              ),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : const Color(0xFF6B584C),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              onSelected: (_) {
                                HapticFeedback.selectionClick();
                                setModalState(() {
                                  category = catKey;
                                  final p = DevotionalLocalizations.getPresetVow(catKey, targetDays, currentLang);
                                  titleController.text = p['title'] ?? '';
                                  intentionController.text = p['intention'] ?? '';
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Color(0xFF2B1810)),
                      decoration: InputDecoration(
                        labelText: DevotionalLocalizations.vowNameLabel(currentLang),
                        labelStyle: const TextStyle(color: Color(0xFF7A1C28)),
                        fillColor: const Color(0xFFFAF6F0),
                        filled: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE8DCC8)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF7A1C28)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: intentionController,
                      style: const TextStyle(color: Color(0xFF2B1810)),
                      decoration: InputDecoration(
                        labelText: DevotionalLocalizations.intentionLabel(currentLang),
                        labelStyle: const TextStyle(color: Color(0xFF7A1C28)),
                        fillColor: const Color(0xFFFAF6F0),
                        filled: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE8DCC8)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF7A1C28)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      DevotionalLocalizations.durationLabel(currentLang),
                      style: const TextStyle(color: Color(0xFF6B584C), fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...quickDayPresets.map((days) {
                          final isSelected = !isCustomDays && targetDays == days;
                          return ChoiceChip(
                            label: Text(DevotionalLocalizations.daysChip(currentLang, days)),
                            selected: isSelected,
                            selectedColor: const Color(0xFF7A1C28),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: isSelected ? const Color(0xFF7A1C28) : const Color(0xFFE8DCC8)),
                            ),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : const Color(0xFF6B584C),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setModalState(() {
                                isCustomDays = false;
                                targetDays = days;
                                customDaysController.text = '$days';
                                updateTitleForDays(days);
                              });
                            },
                          );
                        }),
                        ChoiceChip(
                          label: Text(DevotionalLocalizations.customChip(currentLang)),
                          selected: isCustomDays || !quickDayPresets.contains(targetDays),
                          selectedColor: const Color(0xFFD4AF37),
                          backgroundColor: const Color(0xFFFFF8E8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: (isCustomDays || !quickDayPresets.contains(targetDays))
                                  ? const Color(0xFFB8860B)
                                  : const Color(0xFFE8DCC8),
                            ),
                          ),
                          labelStyle: TextStyle(
                            color: (isCustomDays || !quickDayPresets.contains(targetDays))
                                ? const Color(0xFF3B060F)
                                : const Color(0xFF6B584C),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setModalState(() {
                              isCustomDays = true;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF6F0),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isCustomDays ? const Color(0xFF7A1C28) : const Color(0xFFE8DCC8),
                          width: isCustomDays ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              DevotionalLocalizations.customDaysLabel(currentLang),
                              style: const TextStyle(
                                color: Color(0xFF5D4037),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: targetDays > 1
                                ? () {
                                    HapticFeedback.selectionClick();
                                    setModalState(() {
                                      isCustomDays = true;
                                      targetDays = (targetDays - 1).clamp(1, 365);
                                      customDaysController.text = '$targetDays';
                                      updateTitleForDays(targetDays);
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.remove_circle_outline_rounded, size: 22),
                            color: const Color(0xFF7A1C28),
                            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                            padding: EdgeInsets.zero,
                          ),
                          SizedBox(
                            width: 58,
                            child: TextField(
                              controller: customDaysController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              style: const TextStyle(
                                color: Color(0xFF7A1C28),
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(color: Color(0xFFE8DCC8)),
                                ),
                              ),
                              onChanged: (val) {
                                final parsed = int.tryParse(val);
                                if (parsed != null && parsed >= 1) {
                                  final clamped = parsed.clamp(1, 365);
                                  setModalState(() {
                                    isCustomDays = true;
                                    targetDays = clamped;
                                    updateTitleForDays(clamped);
                                  });
                                }
                              },
                            ),
                          ),
                          IconButton(
                            onPressed: targetDays < 365
                                ? () {
                                    HapticFeedback.selectionClick();
                                    setModalState(() {
                                      isCustomDays = true;
                                      targetDays = (targetDays + 1).clamp(1, 365);
                                      customDaysController.text = '$targetDays';
                                      updateTitleForDays(targetDays);
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.add_circle_outline_rounded, size: 22),
                            color: const Color(0xFF7A1C28),
                            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                            padding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7A1C28),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          elevation: 3,
                        ),
                        onPressed: () {
                          final parsedCustom = int.tryParse(customDaysController.text.trim());
                          final finalDays = (parsedCustom != null && parsedCustom >= 1)
                              ? parsedCustom.clamp(1, 365)
                              : targetDays;
                          if (titleController.text.trim().isNotEmpty) {
                            context.read<SankalpaService>().createSankalpa(
                                  title: titleController.text.trim(),
                                  intention: intentionController.text.trim(),
                                  targetDays: finalDays,
                                  category: category,
                                );
                            Navigator.of(ctx).pop();
                          }
                        },
                        child: Text(
                          DevotionalLocalizations.sealVowBtn(currentLang),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
