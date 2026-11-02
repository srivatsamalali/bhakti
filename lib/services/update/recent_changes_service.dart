import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import '../preferences/preferences_service.dart';
import '../../widgets/recent_changes_dialog.dart';

/// Data model representing recent changes / release notes bundled with the app build.
class RecentChangesModel {
  final String version;
  final String versionName;
  final int buildNumber;
  final String releaseDate;
  final String title;
  final List<String> defaultChanges;
  final Map<String, String> localizedTitles;
  final Map<String, List<String>> localizedChanges;

  const RecentChangesModel({
    required this.version,
    required this.versionName,
    required this.buildNumber,
    required this.releaseDate,
    required this.title,
    required this.defaultChanges,
    this.localizedTitles = const {},
    this.localizedChanges = const {},
  });

  factory RecentChangesModel.fromJson(Map<String, dynamic> json) {
    final rawChanges = json['changes'] as List<dynamic>? ?? [];
    final List<String> changesList = rawChanges.map((e) => e.toString()).toList();

    final rawLocChanges = json['localized_changes'] as Map<String, dynamic>? ?? {};
    final Map<String, List<String>> locChangesMap = {};
    rawLocChanges.forEach((k, v) {
      if (v is List) {
        locChangesMap[k] = v.map((e) => e.toString()).toList();
      }
    });

    final rawLocTitles = json['localized_titles'] as Map<String, dynamic>? ?? {};
    final Map<String, String> locTitlesMap = {};
    rawLocTitles.forEach((k, v) => locTitlesMap[k] = v.toString());

    return RecentChangesModel(
      version: json['version']?.toString() ?? '',
      versionName: json['version_name']?.toString() ?? '',
      buildNumber: json['build_number'] is int ? json['build_number'] : int.tryParse(json['build_number']?.toString() ?? '0') ?? 0,
      releaseDate: json['release_date']?.toString() ?? '',
      title: json['title']?.toString() ?? "What's New in Bhakti",
      defaultChanges: changesList,
      localizedTitles: locTitlesMap,
      localizedChanges: locChangesMap,
    );
  }

  String getTitle(String langCode) {
    if (localizedTitles.containsKey(langCode) && localizedTitles[langCode]!.isNotEmpty) {
      return localizedTitles[langCode]!;
    }
    return title;
  }

  List<String> getChanges(String langCode) {
    if (localizedChanges.containsKey(langCode) && localizedChanges[langCode]!.isNotEmpty) {
      return localizedChanges[langCode]!;
    }
    if (localizedChanges.containsKey('en') && localizedChanges['en']!.isNotEmpty) {
      return localizedChanges['en']!;
    }
    return defaultChanges;
  }
}

/// Service that handles loading recent changes from bundled assets and
/// prompting users automatically when they open the app after an update.
class RecentChangesService {
  RecentChangesService._();
  static final RecentChangesService instance = RecentChangesService._();

  static const String assetPath = 'assets/data/recent_changes.json';
  RecentChangesModel? _cachedChanges;

  /// Loads recent changes from the bundled asset.
  Future<RecentChangesModel?> loadRecentChanges() async {
    if (_cachedChanges != null) return _cachedChanges;

    try {
      final jsonString = await rootBundle.loadString(assetPath);
      final Map<String, dynamic> data = json.decode(jsonString);
      _cachedChanges = RecentChangesModel.fromJson(data);
      return _cachedChanges;
    } catch (e) {
      debugPrint('RecentChangesService: notice loading $assetPath: $e');
      return null;
    }
  }

  /// Determines if the post-update prompt should be shown.
  Future<bool> shouldPromptAfterUpdate(PreferencesService prefs) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = '${packageInfo.version}+${packageInfo.buildNumber}';

      // If fresh install, do not disturb user with update notes; record current version
      if (prefs.isFirstLaunch()) {
        await prefs.setLastSeenAppVersion(currentVersion);
        return false;
      }

      final lastSeenVersion = prefs.getLastSeenAppVersion();
      if (lastSeenVersion == null) {
        // App was installed previously before version tracking was added
        return true;
      }

      // If version has changed, user just updated!
      return lastSeenVersion != currentVersion;
    } catch (e) {
      debugPrint('RecentChangesService check error: $e');
      return false;
    }
  }

  /// Records that the user has seen recent changes for the current version.
  Future<void> markRecentChangesSeen(PreferencesService prefs) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
      await prefs.setLastSeenAppVersion(currentVersion);
    } catch (e) {
      debugPrint('RecentChangesService mark seen notice: $e');
    }
  }

  /// Checks if the app was updated, and if so, shows the RecentChangesDialog.
  Future<void> checkAndPromptIfUpdated(BuildContext context) async {
    final prefs = context.read<PreferencesService>();
    final shouldPrompt = await shouldPromptAfterUpdate(prefs);
    if (!shouldPrompt) return;

    final changes = await loadRecentChanges();
    if (changes == null || !context.mounted) return;

    await RecentChangesDialog.show(context, changes: changes);
    await markRecentChangesSeen(prefs);
  }
}
