import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// A disc of fire that opens, a champagne ring that closes around it and a
/// tick, drawn once.
class DrawnCheck extends StatelessWidget {
  const DrawnCheck({super.key, this.size = 88});

  final double size;

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.of(context, AppMotion.page * 3),
        curve: Curves.easeInOutCubic,
        builder: (_, t, _) => CustomPaint(
          size: Size.square(size),
          painter: _CheckPainter(t, art),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter(this.t, this.art);

  final double t;
  final HeatColors art;

  /// The ring takes the first part of the drawing, the tick the rest.
  static const double _ringShare = 0.65;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final open = Curves.easeOutCubic.transform((t * 2).clamp(0, 1));
    canvas.drawCircle(
      box.center,
      (size.width / 2 - 7) * open,
      Paint()..shader = art.fire.createShader(box),
    );
    final pen = Paint()
      ..color = art.champagne
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawArc(
      box.deflate(1),
      -math.pi / 2,
      2 * math.pi * (t / _ringShare).clamp(0.0, 1.0),
      false,
      pen,
    );
    final tick = ((t - _ringShare) / (1 - _ringShare)).clamp(0.0, 1.0);
    if (tick == 0) return;
    final path = Path()
      ..moveTo(size.width * 0.31, size.height * 0.52)
      ..lineTo(size.width * 0.45, size.height * 0.65)
      ..lineTo(size.width * 0.70, size.height * 0.38);
    final line = path.computeMetrics().single;
    canvas.drawPath(
      line.extractPath(0, line.length * tick),
      pen..strokeWidth = size.width * 0.055,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}
