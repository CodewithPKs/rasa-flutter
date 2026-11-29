import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_colors.dart';

/// An animated radar: concentric rings with a rotating sweep wedge and a blip
/// per nearby person — the prototype's `.radar`.
class RadarView extends StatefulWidget {
  const RadarView({super.key, required this.blips, this.size = 250});

  /// How many people to show as blips (positions are deterministic by index).
  final int blips;
  final double size;

  @override
  State<RadarView> createState() => _RadarViewState();
}

class _RadarViewState extends State<RadarView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(
            painter: _RadarPainter(
              angle: _c.value * 2 * math.pi,
              blips: widget.blips,
            ),
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({required this.angle, required this.blips});
  final double angle;
  final int blips;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.line;
    for (final f in [1.0, 0.66, 0.33]) {
      canvas.drawCircle(c, r * f, ring);
    }

    // Sweep wedge.
    final sweep = Paint()
      ..shader = SweepGradient(
        startAngle: angle,
        endAngle: angle + math.pi / 3,
        colors: const [Color(0x33FFB627), Color(0x00FFB627)],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, sweep);

    // Centre dot.
    canvas.drawCircle(c, 6, Paint()..color = AppColors.accent);

    // Blips — fixed angles/radii per index so they don't jump each frame.
    final blip = Paint()..color = AppColors.pink;
    for (var i = 0; i < blips; i++) {
      final a = (i * 2.3) % (2 * math.pi);
      final rad = r * (0.35 + (i % 3) * 0.2);
      final p = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
      canvas.drawCircle(p, 7, blip);
      canvas.drawCircle(
        p,
        7,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.bg,
      );
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.angle != angle || old.blips != blips;
}
