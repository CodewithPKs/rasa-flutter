import 'package:flutter/material.dart';

import 'heat_shapes.dart';

/// Thin waves spreading from a pair of lips: the quiet cousin of `HeatArt`, a
/// texture behind a header or on a filled card. Decoration only; needs a
/// bounded box and draws nothing outside it.
class HeatPattern extends StatelessWidget {
  const HeatPattern({
    super.key,
    required this.color,
    this.focus = Alignment.topRight,
    this.gap = 18,
    this.lips = 64,
  });

  /// Of the lines; give it a low alpha.
  final Color color;

  /// Where the waves start.
  final Alignment focus;

  /// Between two lines.
  final double gap;

  /// Width of the lips in the middle.
  final double lips;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _PatternPainter(color, focus, gap, lips),
      ),
    ),
  );
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter(this.color, this.focus, this.gap, this.lips);

  final Color color;
  final Alignment focus;
  final double gap;
  final double lips;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final at = focus.alongSize(size);
    final reach = size.longestSide * 1.1;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    // Each wave is the outline of the mouth, growing rounder as it spreads.
    for (var d = 0.0; d < reach; d += gap) {
      final w = lips + 2 * d;
      final h = lips * 0.62 + 2 * d;
      final bow = lips * 0.1 * (1 - d / reach);
      canvas.drawPath(
        mouthOutline(
          Rect.fromCenter(center: at, width: w, height: h),
          bow: bow,
        ),
        line,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PatternPainter old) =>
      old.color != color ||
      old.focus != focus ||
      old.gap != gap ||
      old.lips != lips;
}
