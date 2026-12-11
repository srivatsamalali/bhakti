import 'dart:ui' show Locale;
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Definition of a selectable country/region clock zone.
class RegionalClockPreset {
  final String id;
  final String countryCode;
  final String name;
  final String ianaTimeZone;
  final String fallbackTzAbbr;
  final int fallbackOffsetMinutes;

  const RegionalClockPreset({
    required this.id,
    required this.countryCode,
    required this.name,
    required this.ianaTimeZone,
    required this.fallbackTzAbbr,
    required this.fallbackOffsetMinutes,
  });
}

/// Snapshot of a resolved regional date and wall-clock time using strictly ASCII digits (0-9).
class RegionalClockSnapshot {
  final String regionId;
  final bool isAuto;
  final DateTime wallTime;
  final String dateText; // Strictly DD/MM/YYYY in ASCII numbers
  final String timeText; // Strictly HH:MM:SS in ASCII numbers
  final String countryCode;
  final String flagEmoji;
  final String regionName;
  final String tzAbbr;
  final String utcOffsetText;

  const RegionalClockSnapshot({
    required this.regionId,
    required this.isAuto,
    required this.wallTime,
    required this.dateText,
    required this.timeText,
    required this.countryCode,
    required this.flagEmoji,
    required this.regionName,
    required this.tzAbbr,
    required this.utcOffsetText,
  });

  String get compactBadge => '$countryCode $tzAbbr ($utcOffsetText)';
}

/// Resolves wall-clock `DD/MM/YYYY` and `HH:MM:SS` dynamically per device region or selected country.
/// Guarantees Western/ASCII digits (0-9) and Latin timezone abbreviations regardless of UI language.
class RegionalClockResolver {
  static bool _tzInitialized = false;

  static const RegionalClockPreset autoPreset = RegionalClockPreset(
    id: 'auto',
    countryCode: 'AUTO',
    name: 'Auto (Device Region)',
    ianaTimeZone: '',
    fallbackTzAbbr: 'LOC',
    fallbackOffsetMinutes: 0,
  );

  static const List<RegionalClockPreset> presets = [
    autoPreset,
    RegionalClockPreset(
      id: 'IN',
      countryCode: 'IN',
      name: 'India (IST)',
      ianaTimeZone: 'Asia/Kolkata',
      fallbackTzAbbr: 'IST',
      fallbackOffsetMinutes: 330,
    ),
    RegionalClockPreset(
      id: 'US_EAST',
      countryCode: 'US',
      name: 'USA East (New York)',
      ianaTimeZone: 'America/New_York',
      fallbackTzAbbr: 'ET',
      fallbackOffsetMinutes: -300,
    ),
    RegionalClockPreset(
      id: 'US_CENTRAL',
      countryCode: 'US',
      name: 'USA Central (Chicago)',
      ianaTimeZone: 'America/Chicago',
      fallbackTzAbbr: 'CT',
      fallbackOffsetMinutes: -360,
    ),
    RegionalClockPreset(
      id: 'US_WEST',
      countryCode: 'US',
      name: 'USA West (Los Angeles)',
      ianaTimeZone: 'America/Los_Angeles',
      fallbackTzAbbr: 'PT',
      fallbackOffsetMinutes: -480,
    ),
    RegionalClockPreset(
      id: 'CA',
      countryCode: 'CA',
      name: 'Canada (Toronto)',
      ianaTimeZone: 'America/Toronto',
      fallbackTzAbbr: 'ET',
      fallbackOffsetMinutes: -300,
    ),
    RegionalClockPreset(
      id: 'GB',
      countryCode: 'GB',
      name: 'United Kingdom (London)',
      ianaTimeZone: 'Europe/London',
      fallbackTzAbbr: 'GMT',
      fallbackOffsetMinutes: 0,
    ),
    RegionalClockPreset(
      id: 'DE',
      countryCode: 'DE',
      name: 'Germany (Berlin)',
      ianaTimeZone: 'Europe/Berlin',
      fallbackTzAbbr: 'CET',
      fallbackOffsetMinutes: 60,
    ),
    RegionalClockPreset(
      id: 'AE',
      countryCode: 'AE',
      name: 'UAE (Dubai)',
      ianaTimeZone: 'Asia/Dubai',
      fallbackTzAbbr: 'GST',
      fallbackOffsetMinutes: 240,
    ),
    RegionalClockPreset(
      id: 'SG',
      countryCode: 'SG',
      name: 'Singapore',
      ianaTimeZone: 'Asia/Singapore',
      fallbackTzAbbr: 'SGT',
      fallbackOffsetMinutes: 480,
    ),
    RegionalClockPreset(
      id: 'MY',
      countryCode: 'MY',
      name: 'Malaysia (Kuala Lumpur)',
      ianaTimeZone: 'Asia/Kuala_Lumpur',
      fallbackTzAbbr: 'MYT',
      fallbackOffsetMinutes: 480,
    ),
    RegionalClockPreset(
      id: 'AU',
      countryCode: 'AU',
      name: 'Australia (Sydney)',
      ianaTimeZone: 'Australia/Sydney',
      fallbackTzAbbr: 'AEST',
      fallbackOffsetMinutes: 600,
    ),
    RegionalClockPreset(
      id: 'JP',
      countryCode: 'JP',
      name: 'Japan (Tokyo)',
      ianaTimeZone: 'Asia/Tokyo',
      fallbackTzAbbr: 'JST',
      fallbackOffsetMinutes: 540,
    ),
    RegionalClockPreset(
      id: 'NP',
      countryCode: 'NP',
      name: 'Nepal (Kathmandu)',
      ianaTimeZone: 'Asia/Kathmandu',
      fallbackTzAbbr: 'NPT',
      fallbackOffsetMinutes: 345,
    ),
    RegionalClockPreset(
      id: 'LK',
      countryCode: 'LK',
      name: 'Sri Lanka (Colombo)',
      ianaTimeZone: 'Asia/Colombo',
      fallbackTzAbbr: 'SLST',
      fallbackOffsetMinutes: 330,
    ),
  ];

  static void ensureInitialized() {
    if (_tzInitialized) return;
    try {
      tzdata.initializeTimeZones();
      _tzInitialized = true;
    } catch (_) {
      // Safe fallback to fixed offsets if timezone db init fails in restricted env
    }
  }

  static RegionalClockPreset findPreset(String regionId) {
    for (final p in presets) {
      if (p.id == regionId) return p;
    }
    return autoPreset;
  }

  static String formatDateDDMMYYYY(DateTime dt) {
    return '${_pad2(dt.day)}/${_pad2(dt.month)}/${dt.year.toString().padLeft(4, '0')}';
  }

  static String formatTimeHHMMSS(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${_pad2(hour12)}:${_pad2(dt.minute)}:${_pad2(dt.second)} $period';
  }

  static String formatUtcOffset(int offsetMinutes) {
    final sign = offsetMinutes >= 0 ? '+' : '-';
    final absMins = offsetMinutes.abs();
    final hours = absMins ~/ 60;
    final mins = absMins % 60;
    return 'UTC$sign${_pad2(hours)}:${_pad2(mins)}';
  }

  static RegionalClockSnapshot resolve({
    String regionId = 'auto',
    DateTime? referenceNow,
    Locale? deviceLocale,
  }) {
    final now = referenceNow ?? DateTime.now();
    final preset = findPreset(regionId);

    if (preset.id == 'auto') {
      final local = now.isUtc ? now.toLocal() : now;
      final offsetMinutes = local.timeZoneOffset.inMinutes;
      final offsetText = formatUtcOffset(offsetMinutes);
      final tzAbbr = _sanitizeTzAbbr(local.timeZoneName, offsetMinutes);
      final detectedCountry = _resolveDeviceCountryCode(
        deviceLocale: deviceLocale,
        offsetMinutes: offsetMinutes,
        tzAbbr: tzAbbr,
      );
      return RegionalClockSnapshot(
        regionId: 'auto',
        isAuto: true,
        wallTime: DateTime(
          local.year,
          local.month,
          local.day,
          local.hour,
          local.minute,
          local.second,
        ),
        dateText: formatDateDDMMYYYY(local),
        timeText: formatTimeHHMMSS(local),
        countryCode: detectedCountry,
        flagEmoji: flagEmojiForCountry(detectedCountry),
        regionName: 'Auto ($detectedCountry)',
        tzAbbr: tzAbbr,
        utcOffsetText: offsetText,
      );
    }

    ensureInitialized();
    final utcInstant = now.toUtc();
    DateTime wall;
    int offsetMinutes = preset.fallbackOffsetMinutes;
    String tzAbbr = preset.fallbackTzAbbr;

    if (_tzInitialized && preset.ianaTimeZone.isNotEmpty) {
      try {
        final location = tz.getLocation(preset.ianaTimeZone);
        final tzDt = tz.TZDateTime.from(utcInstant, location);
        wall = DateTime(
          tzDt.year,
          tzDt.month,
          tzDt.day,
          tzDt.hour,
          tzDt.minute,
          tzDt.second,
        );
        offsetMinutes = tzDt.timeZoneOffset.inMinutes;
        tzAbbr = _sanitizeTzAbbr(tzDt.timeZoneName, offsetMinutes, fallback: preset.fallbackTzAbbr);
      } catch (_) {
        final shifted = utcInstant.add(Duration(minutes: preset.fallbackOffsetMinutes));
        wall = DateTime(
          shifted.year,
          shifted.month,
          shifted.day,
          shifted.hour,
          shifted.minute,
          shifted.second,
        );
      }
    } else {
      final shifted = utcInstant.add(Duration(minutes: preset.fallbackOffsetMinutes));
      wall = DateTime(
        shifted.year,
        shifted.month,
        shifted.day,
        shifted.hour,
        shifted.minute,
        shifted.second,
      );
    }

    return RegionalClockSnapshot(
      regionId: preset.id,
      isAuto: false,
      wallTime: wall,
      dateText: formatDateDDMMYYYY(wall),
      timeText: formatTimeHHMMSS(wall),
      countryCode: preset.countryCode,
      flagEmoji: flagEmojiForCountry(preset.countryCode),
      regionName: preset.name,
      tzAbbr: tzAbbr,
      utcOffsetText: formatUtcOffset(offsetMinutes),
    );
  }

  static String _pad2(int value) => value < 10 ? '0$value' : '$value';

  static String _resolveDeviceCountryCode({
    Locale? deviceLocale,
    required int offsetMinutes,
    required String tzAbbr,
  }) {
    Locale? loc = deviceLocale;
    if (loc == null) {
      try {
        loc = WidgetsBinding.instance.platformDispatcher.locale;
      } catch (_) {
        loc = null;
      }
    }
    final rawCode = loc?.countryCode?.trim().toUpperCase() ?? '';
    if (rawCode.length == 2 && RegExp(r'^[A-Z]{2}$').hasMatch(rawCode)) {
      return rawCode;
    }

    // Fallback inference from standard timezone when locale omits country code
    if (offsetMinutes == 330 || tzAbbr == 'IST') return 'IN';
    if (offsetMinutes == 345) return 'NP';
    if (offsetMinutes == 240) return 'AE';
    if (offsetMinutes == 480) return 'SG';
    if (offsetMinutes == 540) return 'JP';
    if (offsetMinutes == 0) return 'GB';
    if (offsetMinutes == -300 || offsetMinutes == -240 || offsetMinutes == -480 || offsetMinutes == -420) {
      return 'US';
    }
    if (offsetMinutes == 600 || offsetMinutes == 660) return 'AU';
    return 'LOC';
  }

  static String _sanitizeTzAbbr(String raw, int offsetMinutes, {String? fallback}) {
    final trimmed = raw.trim();
    if (trimmed.isNotEmpty && RegExp(r'^[A-Za-z0-9+\-:]{2,8}$').hasMatch(trimmed)) {
      return trimmed.toUpperCase();
    }
    // Extract initials for multi-word English timezone names like "India Standard Time" -> "IST"
    if (trimmed.contains(' ') && RegExp(r'^[A-Za-z\s]+$').hasMatch(trimmed)) {
      final initials = trimmed
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty)
          .map((w) => w[0].toUpperCase())
          .join();
      if (initials.length >= 2 && initials.length <= 5) {
        return initials;
      }
    }
    if (fallback != null && fallback.isNotEmpty) return fallback;
    return formatUtcOffset(offsetMinutes);
  }

  static String flagEmojiForCountry(String countryCode) {
    final upper = countryCode.trim().toUpperCase();
    if (upper.length != 2 || !RegExp(r'^[A-Z]{2}$').hasMatch(upper)) {
      return '🌐';
    }
    final first = 0x1F1E6 + (upper.codeUnitAt(0) - 0x41);
    final second = 0x1F1E6 + (upper.codeUnitAt(1) - 0x41);
    return String.fromCharCodes([first, second]);
  }
}

