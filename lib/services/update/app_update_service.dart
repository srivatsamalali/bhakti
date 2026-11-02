import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../preferences/preferences_service.dart';

/// Service responsible for managing in-app updates.
/// On Android: Uses Google Play In-App Updates API (Immediate flow).
/// The download and installation occur entirely within the app without sending
/// elderly users into confusing Play Store menus.
/// On iOS: Gracefully checks the App Store lookup and provides a direct 1-tap update.
class AppUpdateService {
  AppUpdateService._();
  static final AppUpdateService instance = AppUpdateService._();

  bool _isChecking = false;

  /// Check for app updates and prompt the user.
  /// Set [showFeedbackIfNoUpdate] to true when called manually from Settings.
  Future<void> checkForUpdate(
    BuildContext context, {
    bool showFeedbackIfNoUpdate = false,
  }) async {
    if (kIsWeb) return;
    if (_isChecking) return;
    _isChecking = true;

    try {
      if (Platform.isAndroid) {
        await _handleAndroidUpdate(context, showFeedbackIfNoUpdate: showFeedbackIfNoUpdate);
      } else if (Platform.isIOS) {
        await _handleIosUpdate(context, showFeedbackIfNoUpdate: showFeedbackIfNoUpdate);
      }
    } catch (e) {
      debugPrint('AppUpdateService check notice: $e');
      if (showFeedbackIfNoUpdate && context.mounted) {
        _showToast(context, 'Update check completed ($e)');
      }
    } finally {
      _isChecking = false;
    }
  }

  /// Handles Android update using Google Play Core In-App Update API.
  Future<void> _handleAndroidUpdate(
    BuildContext context, {
    bool showFeedbackIfNoUpdate = false,
  }) async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      debugPrint(
        'InAppUpdate: availability=${info.updateAvailability}, '
        'immediateAllowed=${info.immediateUpdateAllowed}, '
        'flexibleAllowed=${info.flexibleUpdateAllowed}',
      );

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        // Immediate Update: Google Play displays an overlay right inside the app,
        // downloads the update, installs it, and restarts the app.
        // No navigating Play Store controls!
        if (info.immediateUpdateAllowed) {
          final result = await InAppUpdate.performImmediateUpdate();
          debugPrint('InAppUpdate immediate result: $result');
        } else if (info.flexibleUpdateAllowed) {
          final startResult = await InAppUpdate.startFlexibleUpdate();
          debugPrint('InAppUpdate flexible started: $startResult');
          await InAppUpdate.completeFlexibleUpdate();
        }
      } else {
        if (showFeedbackIfNoUpdate && context.mounted) {
          _showToast(context, 'ನಿಮ್ಮ ಆ್ಯಪ್ ಈಗಾಗಲೇ ನವೀಕೃತವಾಗಿದೆ (App is up to date)');
        }
      }
    } catch (e) {
      // Expected in debug/sideload builds where app is not installed from Google Play
      debugPrint('InAppUpdate notice (non-Play Store build or offline): $e');
      if (showFeedbackIfNoUpdate && context.mounted) {
        _showToast(context, 'Play Store ನವೀಕರಣ ಸೇವೆ ಲಭ್ಯವಿಲ್ಲ ($e)');
      }
    }
  }

  /// Handles iOS update checking via iTunes Search API.
  Future<void> _handleIosUpdate(
    BuildContext context, {
    bool showFeedbackIfNoUpdate = false,
  }) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final bundleId = packageInfo.packageName;

      final url = Uri.parse('https://itunes.apple.com/lookup?bundleId=$bundleId');
      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List<dynamic>? ?? [];
        if (results.isNotEmpty) {
          final storeVersion = results[0]['version']?.toString() ?? '';
          final trackViewUrl = results[0]['trackViewUrl']?.toString() ?? '';

          if (_isStoreVersionNewer(storeVersion, currentVersion) && trackViewUrl.isNotEmpty) {
            if (context.mounted) {
              await _showIosUpdateDialog(context, storeVersion, trackViewUrl);
            }
            return;
          }
        }
      }

      if (showFeedbackIfNoUpdate && context.mounted) {
        _showToast(context, 'ನಿಮ್ಮ ಆ್ಯಪ್ ಈಗಾಗಲೇ ನವೀಕೃತವಾಗಿದೆ (App is up to date)');
      }
    } catch (e) {
      debugPrint('iOS update check notice: $e');
      if (showFeedbackIfNoUpdate && context.mounted) {
        _showToast(context, 'ನವೀಕರಣ ಪರಿಶೀಲಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ ($e)');
      }
    }
  }

  bool _isStoreVersionNewer(String storeVersion, String currentVersion) {
    try {
      final storeParts = storeVersion.split('.').map(int.parse).toList();
      final currentParts = currentVersion.split('.').map(int.parse).toList();
      for (int i = 0; i < storeParts.length && i < currentParts.length; i++) {
        if (storeParts[i] > currentParts[i]) return true;
        if (storeParts[i] < currentParts[i]) return false;
      }
      return storeParts.length > currentParts.length;
    } catch (_) {
      return false;
    }
  }

  Future<void> _showIosUpdateDialog(
    BuildContext context,
    String newVersion,
    String storeUrl,
  ) async {
    final prefs = context.read<PreferencesService>();
    final lang = prefs.getSelectedLanguage();

    final isKn = lang == 'kn';
    final title = isKn ? 'ಹೊಸ ಆವೃತ್ತಿ ಲಭ್ಯವಿದೆ!' : 'New Version Available!';
    final message = isKn
        ? 'ಭಕ್ತಿ ಆ್ಯಪ್‌ನ ಹೊಸ ಆವೃತ್ತಿ ($newVersion) ಬಿಡುಗಡೆಯಾಗಿದೆ. ಉತ್ತಮ ಅನುಭವಕ್ಕಾಗಿ ದಯವಿಟ್ಟು ಅಪ್‌ಡೇಟ್ ಮಾಡಿ.'
        : 'A new version ($newVersion) of Bhakti is available with enhanced devotional features.';
    final buttonText = isKn ? 'ಈಗಲೇ ನವೀಕರಿಸಿ' : 'Update Now';

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E0B0A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.goldDark.withOpacity(0.6), width: 1.5),
        ),
        title: Row(
          children: [
            const Icon(Icons.system_update_rounded, color: AppColors.goldLight, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: AppColors.goldLight, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              isKn ? 'ನಂತರ' : 'Later',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final uri = Uri.parse(storeUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldDark,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              buttonText,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showToast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFF2A100E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: AppColors.goldDark.withOpacity(0.4)),
        ),
      ),
    );
  }
}
