import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/widgets/home_widget_service.dart';
import 'sankalpa_model.dart';

class SankalpaService extends ChangeNotifier {
  static const String _storageKey = 'bhakti_sacred_sankalpas_v1';

  List<SankalpaModel> _sankalpas = [];
  bool _isInitialized = false;

  List<SankalpaModel> get sankalpas => _sankalpas;
  bool get isInitialized => _isInitialized;

  SankalpaModel? get activeSankalpa {
    try {
      return _sankalpas.firstWhere((s) => s.isActive && !s.isVowFulfilled);
    } catch (_) {
      return null;
    }
  }

  /// Finds the best unfulfilled Sankalpa that has not yet checked in today,
  /// prioritizing [category] (e.g. 'japa', 'pooja', 'stotra') and falling back to active vow.
  SankalpaModel? findCheckInEligibleForCategory(String category) {
    final matching = _sankalpas.where(
      (s) => s.category == category && !s.isVowFulfilled && !s.isCompletedToday,
    );
    if (matching.isNotEmpty) return matching.first;
    final active = activeSankalpa;
    if (active != null && !active.isCompletedToday) return active;
    return null;
  }

  SankalpaService() {
    init();
  }

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataStr = prefs.getString(_storageKey);
      if (_sankalpas.isEmpty) {
        if (dataStr != null && dataStr.isNotEmpty) {
          final List<dynamic> list = jsonDecode(dataStr);
          _sankalpas = list.map((item) => SankalpaModel.fromMap(item)).toList();
        } else {
          // Create an initial default Sankalpa to inspire the devotee
          final defaultSankalpa = SankalpaModel(
            id: 'default_21_days_pooja',
            title: '21-Day Pratahkaala Pooja',
            intention: 'Lighting morning lamp & offering daily sacred prayer',
            targetDays: 21,
            completedDays: 0,
            lastCompletedDate: '',
            currentStreak: 0,
            startDate: DateTime.now().toIso8601String().substring(0, 10),
            category: 'pooja',
            isActive: true,
          );
          _sankalpas = [defaultSankalpa];
          await _saveToDisk(prefs);
        }
      }
    } catch (e) {
      debugPrint('SankalpaService load error: $e');
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _saveToDisk([SharedPreferences? prefsInstance]) async {
    try {
      final prefs = prefsInstance ?? await SharedPreferences.getInstance();
      final dataStr = jsonEncode(_sankalpas.map((s) => s.toMap()).toList());
      await prefs.setString(_storageKey, dataStr);
    } catch (e) {
      debugPrint('SankalpaService save error: $e');
    }
  }

  Future<void> createSankalpa({
    required String title,
    required String intention,
    required int targetDays,
    required String category,
  }) async {
    final newSankalpa = SankalpaModel(
      id: 'sankalpa_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      intention: intention,
      targetDays: targetDays,
      completedDays: 0,
      currentStreak: 0,
      startDate: DateTime.now().toIso8601String().substring(0, 10),
      category: category,
      isActive: true,
    );

    // Deactivate previous active ones if user creates a primary vow
    _sankalpas = _sankalpas.map((s) => s.copyWith(isActive: false)).toList();
    _sankalpas.insert(0, newSankalpa);
    await _saveToDisk();
    HomeWidgetService.syncSankalpaProgress('0/$targetDays');
    notifyListeners();
  }

  Future<bool> checkInToday(String id) async {
    final index = _sankalpas.indexWhere((s) => s.id == id);
    if (index == -1) return false;

    final current = _sankalpas[index];
    final today = DateTime.now().toIso8601String().substring(0, 10);

    if (current.lastCompletedDate == today) {
      // Already checked in today
      return false;
    }

    // Check if yesterday was completed to maintain streak
    final yesterday = DateTime.now().subtract(const Duration(days: 1)).toIso8601String().substring(0, 10);
    int newStreak = current.currentStreak;
    if (current.lastCompletedDate == yesterday) {
      newStreak += 1;
    } else {
      newStreak = 1; // Restart streak
    }

    final updated = current.copyWith(
      completedDays: current.completedDays + 1,
      lastCompletedDate: today,
      currentStreak: newStreak,
    );

    _sankalpas[index] = updated;
    await _saveToDisk();
    HomeWidgetService.syncSankalpaProgress('${updated.completedDays}/${updated.targetDays}');
    notifyListeners();
    return true;
  }

  Future<void> deleteSankalpa(String id) async {
    _sankalpas.removeWhere((s) => s.id == id);
    await _saveToDisk();
    notifyListeners();
  }
}
