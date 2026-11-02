import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Exquisite Sacred Geometry / Sri Yantra & Mandala Background Watermark
class SacredGeometryWatermark extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;
  final bool animateSlowRotation;

  const SacredGeometryWatermark({
    super.key,
    this.size = 320,
    this.color = const Color(0xFFD4AF37),
    this.opacity = 0.06,
    this.animateSlowRotation = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!animateSlowRotation) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          size: Size(size, size),
          painter: _SacredMandalaPainter(
            color: color.withOpacity(opacity),
          ),
        ),
      );
    }

    return _RotatingMandala(
      size: size,
      color: color.withOpacity(opacity),
    );
  }
}

class _RotatingMandala extends StatefulWidget {
  final double size;
  final Color color;

  const _RotatingMandala({
    required this.size,
    required this.color,
  });

  @override
  State<_RotatingMandala> createState() => _RotatingMandalaState();
}

class _RotatingMandalaState extends State<_RotatingMandala>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 90),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * math.pi,
          child: child,
        );
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _SacredMandalaPainter(color: widget.color),
        ),
      ),
    );
  }
}

class _SacredMandalaPainter extends CustomPainter {
  final Color color;

  _SacredMandalaPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // 1. Concentric Sacred Rings
    canvas.drawCircle(center, maxRadius * 0.96, linePaint);
    canvas.drawCircle(center, maxRadius * 0.88, linePaint);
    canvas.drawCircle(center, maxRadius * 0.64, linePaint);
    canvas.drawCircle(center, maxRadius * 0.44, linePaint);
    canvas.drawCircle(center, maxRadius * 0.22, linePaint);
    canvas.drawCircle(center, maxRadius * 0.08, linePaint);

    // 2. 16-Petal Outer Sacred Lotus
    const petals16 = 16;
    for (int i = 0; i < petals16; i++) {
      final angle = (i * 2 * math.pi) / petals16;
      final p1 = Offset(
        center.dx + (maxRadius * 0.64) * math.cos(angle),
        center.dy + (maxRadius * 0.64) * math.sin(angle),
      );
      final pTip = Offset(
        center.dx + (maxRadius * 0.88) * math.cos(angle + (math.pi / petals16)),
        center.dy + (maxRadius * 0.88) * math.sin(angle + (math.pi / petals16)),
      );
      final p2 = Offset(
        center.dx + (maxRadius * 0.64) * math.cos(angle + (2 * math.pi / petals16)),
        center.dy + (maxRadius * 0.64) * math.sin(angle + (2 * math.pi / petals16)),
      );

      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..quadraticBezierTo(pTip.dx, pTip.dy, p2.dx, p2.dy);
      canvas.drawPath(path, linePaint);
    }

    // 3. 8-Petal Inner Sacred Lotus
    const petals8 = 8;
    for (int i = 0; i < petals8; i++) {
      final angle = (i * 2 * math.pi) / petals8;
      final p1 = Offset(
        center.dx + (maxRadius * 0.44) * math.cos(angle),
        center.dy + (maxRadius * 0.44) * math.sin(angle),
      );
      final pTip = Offset(
        center.dx + (maxRadius * 0.64) * math.cos(angle + (math.pi / petals8)),
        center.dy + (maxRadius * 0.64) * math.sin(angle + (math.pi / petals8)),
      );
      final p2 = Offset(
        center.dx + (maxRadius * 0.44) * math.cos(angle + (2 * math.pi / petals8)),
        center.dy + (maxRadius * 0.44) * math.sin(angle + (2 * math.pi / petals8)),
      );

      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..quadraticBezierTo(pTip.dx, pTip.dy, p2.dx, p2.dy);
      canvas.drawPath(path, linePaint);
    }

    // 4. Sri Yantra Central Intersecting Triangles
    _drawEquilateralTriangle(canvas, center, maxRadius * 0.40, true, linePaint);
    _drawEquilateralTriangle(canvas, center, maxRadius * 0.40, false, linePaint);
    _drawEquilateralTriangle(canvas, center, maxRadius * 0.28, true, linePaint);
    _drawEquilateralTriangle(canvas, center, maxRadius * 0.28, false, linePaint);

    // 5. Central Bindu
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 3.0, fillPaint);
  }

  void _drawEquilateralTriangle(
    Canvas canvas,
    Offset center,
    double radius,
    bool pointingUp,
    Paint paint,
  ) {
    final startAngle = pointingUp ? -math.pi / 2 : math.pi / 2;
    final path = Path();
    for (int i = 0; i < 3; i++) {
      final a = startAngle + (i * 2 * math.pi / 3);
      final x = center.dx + radius * math.cos(a);
      final y = center.dy + radius * math.sin(a);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SacredMandalaPainter oldDelegate) =>
      oldDelegate.color != color;
}
