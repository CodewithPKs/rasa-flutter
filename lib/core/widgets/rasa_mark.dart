import 'package:flutter/material.dart';

import '../theme/app_tones.dart';
import 'art/heat_shapes.dart';

/// Rasa's mark: lips and the one drop that falls from them (rasa means juice,
/// essence). The launcher icon and the phone's own splash screen draw the same
/// shape. For a dark background.
class RasaMark extends StatelessWidget {
  const RasaMark({super.key, this.size = 120, this.color});

  final double size;

  /// Draws the whole mark in one colour; null keeps the brand colours.
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MarkPainter(AppTones.of(context).art, color),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.art, this.color);

  final HeatColors art;
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 120)
      ..drawPath(upperLip, Paint()..color = color ?? art.red)
      ..drawPath(lowerLip, Paint()..color = color ?? art.pink)
      ..drawPath(lipsDrop, Paint()..color = color ?? art.champagne);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}
