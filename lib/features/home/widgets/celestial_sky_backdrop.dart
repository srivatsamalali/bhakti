import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../services/panchanga/panchanga_service.dart';

/// Real-time astronomical sky phase driving full-screen colors & celestial bodies.
enum CelestialPhase {
  dawnSunrise,
  morningNoon,
  goldenSunset,
  sandhyaTwilight,
  ekantaNight,
  solarEclipse,
  lunarEclipse,
}

@immutable
class CelestialSkyState {
  final CelestialPhase phase;
  final List<Color> gradientColors;
  final List<double> gradientStops;
  final bool isDarkTopSky;
  final String label;
  final String? eclipseName;
  final double sunProgress; // 0..1 across horizon
  final bool showSun;
  final bool showMoon;
  final double moonIllumination; // 0.15..1.0
  final bool moonWaxing;
  final bool showStars;
  final bool isSunsetGlow;
  final bool isSunriseGlow;

  const CelestialSkyState({
    required this.phase,
    required this.gradientColors,
    required this.gradientStops,
    required this.isDarkTopSky,
    required this.label,
    this.eclipseName,
    required this.sunProgress,
    required this.showSun,
    required this.showMoon,
    required this.moonIllumination,
    required this.moonWaxing,
    required this.showStars,
    required this.isSunsetGlow,
    required this.isSunriseGlow,
  });

  static int? _parseMins(String raw) {
    final m = RegExp(r'(\d{1,2}):(\d{2})\s*(AM|PM)', caseSensitive: false).firstMatch(raw);
    if (m == null) return null;
    int h = int.tryParse(m.group(1) ?? '') ?? 0;
    final min = int.tryParse(m.group(2) ?? '') ?? 0;
    final ap = (m.group(3) ?? '').toUpperCase();
    if (ap == 'PM' && h != 12) h += 12;
    if (ap == 'AM' && h == 12) h = 0;
    return h * 60 + min;
  }

  /// Resolves the active celestial backdrop from clock time, Panchanga sunrise/sunset,
  /// lunar paksha/tithi, and eclipse data.
  static CelestialSkyState resolve({
    required PanchangaData panchanga,
    required String lang,
    Map<String, dynamic>? eclipseInfo,
    DateTime? now,
  }) {
    final dt = now ?? DateTime.now();
    final mins = dt.hour * 60 + dt.minute;
    final sunrise = _parseMins(panchanga.sunrise) ?? (6 * 60 + 8);
    final sunset = _parseMins(panchanga.sunset) ?? (18 * 60 + 12);
    final daySpan = (sunset - sunrise).clamp(360, 900);
    final sunProgress = ((mins - sunrise) / daySpan).clamp(0.0, 1.0);

    final isKn = lang == 'kn';
    final isHi = lang == 'hi' || lang == 'mr';
    final pakshaLower = panchanga.paksha.toLowerCase();
    final tithiLower = panchanga.tithi.toLowerCase();

    final isWaxing = pakshaLower.contains('shukla') ||
        pakshaLower.contains('waxing') ||
        panchanga.paksha.contains('ಶುಕ್ಲ') ||
        panchanga.paksha.contains('शुक्ल');

    double moonIllum = 0.52;
    if (tithiLower.contains('pournami') ||
        tithiLower.contains('purnima') ||
        panchanga.tithi.contains('ಹುಣ್ಣಿಮೆ') ||
        panchanga.tithi.contains('पूर्णिमा')) {
      moonIllum = 1.0;
    } else if (tithiLower.contains('amavas') ||
        panchanga.tithi.contains('ಅಮಾವಾಸ್ಯೆ') ||
        panchanga.tithi.contains('अमावस्या')) {
      moonIllum = 0.14;
    } else {
      moonIllum = isWaxing ? 0.62 : 0.38;
    }

    // 1. Check Eclipse State (Solar or Lunar Grahana)
    if (eclipseInfo != null) {
      final isSolar = eclipseInfo['isSolar'] == true;
      final eName = eclipseInfo['name']?.toString();
      if (isSolar) {
        return CelestialSkyState(
          phase: CelestialPhase.solarEclipse,
          gradientColors: const [
            Color(0xFF231636),
            Color(0xFF543448),
            Color(0xFFD9AE8E),
            Color(0xFFFCF6EE),
          ],
          gradientStops: const [0.0, 0.24, 0.56, 1.0],
          isDarkTopSky: true,
          label: eName ?? (isKn ? '☀️ ಸೂರ್ಯ ಗ್ರಹಣ' : '☀️ Solar Eclipse (Grahana)'),
          eclipseName: eName,
          sunProgress: sunProgress,
          showSun: true,
          showMoon: false,
          moonIllumination: moonIllum,
          moonWaxing: isWaxing,
          showStars: true,
          isSunsetGlow: false,
          isSunriseGlow: false,
        );
      }
      return CelestialSkyState(
        phase: CelestialPhase.lunarEclipse,
        gradientColors: const [
          Color(0xFF1A1330),
          Color(0xFF4C2235),
          Color(0xFFD6A89E),
          Color(0xFFFAF3EF),
        ],
        gradientStops: const [0.0, 0.26, 0.58, 1.0],
        isDarkTopSky: true,
        label: eName ?? (isKn ? '🌘 ಚಂದ್ರ ಗ್ರಹಣ' : '🌘 Lunar Eclipse (Chandra Grahana)'),
        eclipseName: eName,
        sunProgress: sunProgress,
        showSun: false,
        showMoon: true,
        moonIllumination: 1.0,
        moonWaxing: true,
        showStars: true,
        isSunsetGlow: false,
        isSunriseGlow: false,
      );
    }

    // 2. Sunrise Window (sunrise - 70m .. sunrise + 105m)
    if (mins >= sunrise - 70 && mins <= sunrise + 105) {
      return CelestialSkyState(
        phase: CelestialPhase.dawnSunrise,
        gradientColors: const [
          Color(0xFFFFAC7A),
          Color(0xFFFFCFA0),
          Color(0xFFFFEAD2),
          Color(0xFFFDF8F2),
        ],
        gradientStops: const [0.0, 0.24, 0.58, 1.0],
        isDarkTopSky: false,
        label: isKn
            ? '🌅 ಸೂರ್ಯೋದಯ • ಪ್ರಾತಃಕಾಲ ಪ್ರಹರ'
            : isHi
                ? '🌅 सूर्योदय • ब्रह्म-प्रातः प्रहर'
                : '🌅 Sunrise • Brahma Dawn Prahara',
        sunProgress: sunProgress,
        showSun: true,
        showMoon: false,
        moonIllumination: moonIllum,
        moonWaxing: isWaxing,
        showStars: mins < sunrise,
        isSunsetGlow: false,
        isSunriseGlow: true,
      );
    }

    // 3. Daytime Solar Sanctuary (sunrise + 105m .. sunset - 100m)
    if (mins > sunrise + 105 && mins < sunset - 100) {
      return CelestialSkyState(
        phase: CelestialPhase.morningNoon,
        gradientColors: const [
          Color(0xFFFFDF94),
          Color(0xFFFFECC0),
          Color(0xFFFFF6DF),
          Color(0xFFFCF9F4),
        ],
        gradientStops: const [0.0, 0.24, 0.58, 1.0],
        isDarkTopSky: false,
        label: isKn
            ? '☀️ ಸೂರ್ಯ ಪ್ರಹರ • ಶುಭ ದಿನ'
            : isHi
                ? '☀️ मध्याह्न सूर्य प्रहर'
                : '☀️ Solar Radiance Prahara',
        sunProgress: sunProgress,
        showSun: true,
        showMoon: false,
        moonIllumination: moonIllum,
        moonWaxing: isWaxing,
        showStars: false,
        isSunsetGlow: false,
        isSunriseGlow: false,
      );
    }

    // 4. Golden Hour / Sunset (sunset - 100m .. sunset + 40m)
    if (mins >= sunset - 100 && mins <= sunset + 40) {
      return CelestialSkyState(
        phase: CelestialPhase.goldenSunset,
        gradientColors: const [
          Color(0xFFE87368),
          Color(0xFFFFAD85),
          Color(0xFFFFDEC2),
          Color(0xFFFCF6F0),
        ],
        gradientStops: const [0.0, 0.24, 0.56, 1.0],
        isDarkTopSky: false,
        label: isKn
            ? '🌇 ಸೂರ್ಯಾಸ್ತ • ಗೋಧೂಳಿ ವೇಳೆ'
            : isHi
                ? '🌇 सूर्यास्त • गोधूलि वेला'
                : '🌇 Sunset • Godhuli Golden Hour',
        sunProgress: sunProgress,
        showSun: true,
        showMoon: true,
        moonIllumination: moonIllum,
        moonWaxing: isWaxing,
        showStars: false,
        isSunsetGlow: true,
        isSunriseGlow: false,
      );
    }

    // 5. Sandhya Deepa Twilight (sunset + 40m .. 20:15)
    if (mins > sunset + 40 && mins < 20 * 60 + 15) {
      return CelestialSkyState(
        phase: CelestialPhase.sandhyaTwilight,
        gradientColors: const [
          Color(0xFF3F234A),
          Color(0xFF8C455B),
          Color(0xFFF3C6A5),
          Color(0xFFFCF4EC),
        ],
        gradientStops: const [0.0, 0.22, 0.56, 1.0],
        isDarkTopSky: true,
        label: isKn
            ? '🪔 ಸಂಧ್ಯಾ ದೀಪ • ಚಂದ್ರೋದಯ ಪ್ರಹರ'
            : isHi
                ? '🪔 संध्या दीप • चंद्रोदय प्रहर'
                : '🪔 Sandhya Deepa • Twilight Sky',
        sunProgress: 1.0,
        showSun: false,
        showMoon: true,
        moonIllumination: moonIllum,
        moonWaxing: isWaxing,
        showStars: true,
        isSunsetGlow: true,
        isSunriseGlow: false,
      );
    }

    // 6. Night / Ekanta Seva Moonlight (20:15 .. sunrise - 70m)
    return CelestialSkyState(
      phase: CelestialPhase.ekantaNight,
      gradientColors: const [
        Color(0xFF191D48),
        Color(0xFF35326B),
        Color(0xFFD5CFE8),
        Color(0xFFF8F5FB),
      ],
      gradientStops: const [0.0, 0.25, 0.60, 1.0],
      isDarkTopSky: true,
      label: isKn
          ? '🌙 ರಾತ್ರಿ ಏಕಾಂತ • ಚಂದ್ರ ಪ್ರಹರ'
          : isHi
              ? '🌙 रात्रि एकांत • चंद्र प्रहर'
              : '🌙 Ekanta Moonlight Prahara',
      sunProgress: 0.0,
      showSun: false,
      showMoon: true,
      moonIllumination: moonIllum,
      moonWaxing: isWaxing,
      showStars: true,
      isSunsetGlow: false,
      isSunriseGlow: false,
    );
  }
}

/// Full-screen flowing celestial sky gradient with animated Sun, Moon, Sunrise,
/// Sunset, Solar/Lunar Eclipse corona, and twinkling Nakshatra stars.
class CelestialSkyBackdrop extends StatefulWidget {
  final CelestialSkyState skyState;

  const CelestialSkyBackdrop({
    super.key,
    required this.skyState,
  });

  @override
  State<CelestialSkyBackdrop> createState() => _CelestialSkyBackdropState();
}

class _CelestialSkyBackdropState extends State<CelestialSkyBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: widget.skyState.gradientColors,
            stops: widget.skyState.gradientStops,
          ),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _CelestialSkyPainter(
                state: widget.skyState,
                animValue: _controller.value,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _CelestialSkyPainter extends CustomPainter {
  final CelestialSkyState state;
  final double animValue;

  _CelestialSkyPainter({required this.state, required this.animValue});

  static const List<Offset> _starPositions = [
    Offset(0.08, 0.06),
    Offset(0.18, 0.11),
    Offset(0.27, 0.045),
    Offset(0.36, 0.14),
    Offset(0.45, 0.07),
    Offset(0.54, 0.12),
    Offset(0.63, 0.05),
    Offset(0.71, 0.15),
    Offset(0.88, 0.07),
    Offset(0.93, 0.16),
    Offset(0.12, 0.21),
    Offset(0.24, 0.26),
    Offset(0.41, 0.23),
    Offset(0.58, 0.25),
    Offset(0.74, 0.22),
    Offset(0.90, 0.27),
    Offset(0.06, 0.34),
    Offset(0.32, 0.33),
    Offset(0.66, 0.35),
    Offset(0.84, 0.38),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = 0.5 + 0.5 * math.sin(animValue * 2 * math.pi);

    // 1. Twinkling Nakshatra Stars (Twilight, Night, Dawn pre-sunrise, Eclipses)
    if (state.showStars) {
      for (var i = 0; i < _starPositions.length; i++) {
        final p = _starPositions[i];
        final twinkle = 0.45 + 0.55 * math.sin(animValue * 2 * math.pi + i * 0.95).abs();
        final starCenter = Offset(size.width * p.dx, size.height * p.dy);
        final r = (i % 4 == 0) ? 2.1 : 1.3;

        canvas.drawCircle(
          starCenter,
          r * 2.2,
          Paint()
            ..color = const Color(0xFFFFF8DC).withOpacity(0.18 * twinkle)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
        );
        canvas.drawCircle(
          starCenter,
          r,
          Paint()..color = Colors.white.withOpacity(0.82 * twinkle),
        );

        // 4-point star sparkle on brightest constellations
        if (i % 5 == 0) {
          final sparkPaint = Paint()
            ..color = const Color(0xFFFFE082).withOpacity(0.55 * twinkle)
            ..strokeWidth = 0.9;
          canvas.drawLine(
            Offset(starCenter.dx - 5, starCenter.dy),
            Offset(starCenter.dx + 5, starCenter.dy),
            sparkPaint,
          );
          canvas.drawLine(
            Offset(starCenter.dx, starCenter.dy - 5),
            Offset(starCenter.dx, starCenter.dy + 5),
            sparkPaint,
          );
        }
      }
    }

    // 2. Sunrise / Sunset Horizon Radiance & Atmospheric Mist Bands
    if (state.isSunriseGlow || state.isSunsetGlow) {
      final glowColor = state.isSunsetGlow
          ? const Color(0xFFFF7043)
          : const Color(0xFFFFB74D);
      final horizonRect = Rect.fromLTWH(0, size.height * 0.14, size.width, size.height * 0.34);
      canvas.drawRect(
        horizonRect,
        Paint()
          ..shader = RadialGradient(
            center: Alignment(state.isSunriseGlow ? -0.55 : 0.55, 0.2),
            radius: 0.95,
            colors: [
              glowColor.withOpacity(0.32 + 0.08 * pulse),
              glowColor.withOpacity(0.10),
              Colors.transparent,
            ],
          ).createShader(horizonRect),
      );
    }

    // 3. Sun & Solar Eclipse Effects
    if (state.showSun) {
      final sunCenter = _resolveSunPosition(size);
      final isSolarEclipse = state.phase == CelestialPhase.solarEclipse;
      final sunRadius = isSolarEclipse ? 24.0 : 22.0;

      // Outer radiant Surya corona halo
      final coronaRadius = sunRadius * (2.6 + 0.3 * pulse);
      canvas.drawCircle(
        sunCenter,
        coronaRadius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              (isSolarEclipse ? const Color(0xFFFFD54F) : const Color(0xFFFFCA28))
                  .withOpacity(isSolarEclipse ? 0.55 : 0.45),
              const Color(0xFFFF8F00).withOpacity(0.16),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: sunCenter, radius: coronaRadius)),
      );

      // 12 Surya Kirana sunbeams slowly rotating
      final rayCount = isSolarEclipse ? 16 : 12;
      for (var r = 0; r < rayCount; r++) {
        final angle = (r * 2 * math.pi / rayCount) + (animValue * 0.4);
        final inner = sunRadius + 4;
        final outer = sunRadius + (r.isEven ? 24 : 16) + 5 * pulse;
        canvas.drawLine(
          Offset(sunCenter.dx + inner * math.cos(angle), sunCenter.dy + inner * math.sin(angle)),
          Offset(sunCenter.dx + outer * math.cos(angle), sunCenter.dy + outer * math.sin(angle)),
          Paint()
            ..color = const Color(0xFFFFE082).withOpacity(isSolarEclipse ? 0.48 : 0.35)
            ..strokeWidth = isSolarEclipse ? 1.8 : 1.4
            ..strokeCap = StrokeCap.round,
        );
      }

      // Solar disc
      canvas.drawCircle(
        sunCenter,
        sunRadius,
        Paint()
          ..shader = RadialGradient(
            colors: const [Color(0xFFFFFDE7), Color(0xFFFFD54F), Color(0xFFFF9800)],
          ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius)),
      );

      // Solar Eclipse occluding shadow disc + Diamond Ring flare
      if (isSolarEclipse) {
        final moonOffset = Offset(sunCenter.dx - 1.5, sunCenter.dy + 1.0);
        canvas.drawCircle(
          moonOffset,
          sunRadius * 0.90,
          Paint()..color = const Color(0xFF1A1026),
        );
        // Diamond Ring sparkle on upper-right edge
        final diamond = Offset(
          sunCenter.dx + sunRadius * 0.72,
          sunCenter.dy - sunRadius * 0.58,
        );
        canvas.drawCircle(
          diamond,
          6.0 + 2.5 * pulse,
          Paint()
            ..color = Colors.white.withOpacity(0.85)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        canvas.drawCircle(diamond, 2.6, Paint()..color = Colors.white);
      }
    }

    // 4. Moon & Lunar Eclipse Effects
    if (state.showMoon) {
      final moonCenter = Offset(size.width * 0.82, size.height * 0.16);
      final moonRadius = state.phase == CelestialPhase.goldenSunset ? 16.0 : 21.0;
      final isLunarEclipse = state.phase == CelestialPhase.lunarEclipse;

      // Lunar aura
      final haloRadius = moonRadius * (2.5 + 0.25 * pulse);
      canvas.drawCircle(
        moonCenter,
        haloRadius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              (isLunarEclipse ? const Color(0xFFE53935) : const Color(0xFFFFF8E1))
                  .withOpacity(isLunarEclipse ? 0.42 : 0.36),
              (isLunarEclipse ? const Color(0xFF8E24AA) : const Color(0xFFB39DDB))
                  .withOpacity(0.12),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: moonCenter, radius: haloRadius)),
      );

      // Clip lunar surface for crisp phase crescent / Tamra blood-moon umbra
      canvas.save();
      canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: moonCenter, radius: moonRadius)),
      );

      canvas.drawCircle(
        moonCenter,
        moonRadius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.3),
            colors: isLunarEclipse
                ? const [Color(0xFFFF8A65), Color(0xFFD84315), Color(0xFF5D120D)]
                : const [Color(0xFFFFFFFF), Color(0xFFFFF8DC), Color(0xFFE6DEC5)],
          ).createShader(Rect.fromCircle(center: moonCenter, radius: moonRadius)),
      );

      // Subtle lunar maria craters
      canvas.drawCircle(
        Offset(moonCenter.dx - moonRadius * 0.28, moonCenter.dy - moonRadius * 0.15),
        moonRadius * 0.22,
        Paint()..color = Colors.black.withOpacity(isLunarEclipse ? 0.18 : 0.06),
      );
      canvas.drawCircle(
        Offset(moonCenter.dx + moonRadius * 0.24, moonCenter.dy + moonRadius * 0.25),
        moonRadius * 0.16,
        Paint()..color = Colors.black.withOpacity(isLunarEclipse ? 0.15 : 0.05),
      );

      if (isLunarEclipse) {
        // Earth umbra sweeping shadow across the Blood Moon
        canvas.drawCircle(
          Offset(moonCenter.dx - moonRadius * 0.55, moonCenter.dy + moonRadius * 0.22),
          moonRadius * 1.15,
          Paint()
            ..color = const Color(0xFF1A0E18).withOpacity(0.72)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
      } else if (state.moonIllumination < 0.95) {
        // Crescent/Gibbous phase shadow aligned cleanly by Paksha
        final shiftFactor = 1.0 - state.moonIllumination * 0.55;
        final shadowOffset = Offset(
          moonCenter.dx + (state.moonWaxing ? -moonRadius * shiftFactor : moonRadius * shiftFactor),
          moonCenter.dy - moonRadius * 0.1,
        );
        canvas.drawCircle(
          shadowOffset,
          moonRadius * 0.94,
          Paint()..color = state.gradientColors.first.withOpacity(0.92),
        );
      }

      canvas.restore();
    }

    // 5. Lower Flowing Temple Mist & Soft Golden Motes (ties top-to-bottom continuity together)
    for (var m = 0; m < 7; m++) {
      final mx = size.width * ((0.12 + m * 0.14 + animValue * 0.03) % 1.0);
      final my = size.height * (0.44 + (m % 4) * 0.13);
      final glow = 0.2 + 0.2 * math.sin(animValue * 2 * math.pi + m * 1.3).abs();
      canvas.drawCircle(
        Offset(mx, my),
        3.2,
        Paint()
          ..color = const Color(0xFFFFD54F).withOpacity(glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
  }

  Offset _resolveSunPosition(Size size) {
    switch (state.phase) {
      case CelestialPhase.dawnSunrise:
        return Offset(size.width * 0.20, size.height * 0.18);
      case CelestialPhase.goldenSunset:
        return Offset(size.width * 0.78, size.height * 0.22);
      case CelestialPhase.solarEclipse:
        return Offset(size.width * 0.80, size.height * 0.15);
      case CelestialPhase.morningNoon:
      default:
        // Glide gracefully across upper sky between 15% and 85%
        final x = size.width * (0.18 + state.sunProgress * 0.64);
        final arcLift = math.sin(state.sunProgress * math.pi);
        final y = size.height * (0.20 - arcLift * 0.08);
        return Offset(x, y);
    }
  }

  @override
  bool shouldRepaint(covariant _CelestialSkyPainter oldDelegate) {
    return oldDelegate.animValue != animValue || oldDelegate.state.phase != state.phase;
  }
}

