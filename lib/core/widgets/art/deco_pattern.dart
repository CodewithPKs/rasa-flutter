import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Rows of small fans in thin lines, like the wallpaper of an old hotel: the
/// texture of spa, therapist and booking surfaces, where the waves of
/// `HeatPattern` would say too much. Decoration only; needs a bounded box.
class DecoPattern extends StatelessWidget {
  const DecoPattern({super.key, required this.color, this.radius = 22});

  /// Of the lines; give it a low alpha.
  final Color color;

  /// Of one fan.
  final double radius;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _DecoPainter(color, radius),
      ),
    ),
  );
}

class _DecoPainter extends CustomPainter {
  const _DecoPainter(this.color, this.r);

  final Color color;
  final double r;

  /// How far an arc of [rho] runs from its top before the fans in front of it
  /// hide it, in radians.
  double _open(double rho) {
    var a = 0.0;
    while (a < math.pi) {
      final c = math.cos(a), s = math.sin(a);
      final beside = rho * rho + r * r / 4 + rho * r * (c - 2 * s);
      if (beside < 0 || c < -rho / (2 * r)) break;
      a += 0.02;
    }
    return a;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    final rings = [
      for (final share in const [1.0, 0.7, 0.4])
        (rho: r * share, open: _open(r * share)),
    ];
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    var odd = false;
    for (var y = 0.0; y < size.height + r; y += r / 2) {
      for (var x = odd ? r : 0.0; x < size.width + r; x += 2 * r) {
        for (final ring in rings) {
          canvas.drawArc(
            Rect.fromCircle(center: Offset(x, y), radius: ring.rho),
            -math.pi / 2 - ring.open,
            2 * ring.open,
            false,
            line,
          );
        }
      }
      odd = !odd;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DecoPainter old) => old.color != color || old.r != r;
}
