import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_tones.dart';

/// A ring around [child] that fills from red to pink up to [value] (0 to 1),
/// once, when it appears.
class HeatRing extends StatelessWidget {
  const HeatRing({
    super.key,
    required this.value,
    required this.size,
    required this.child,
    this.stroke = 4,
    this.gap = 4,
  });

  final double value;

  /// Of the whole ring; the child gets what is left inside.
  final double size;
  final Widget child;
  final double stroke;

  /// Between the ring and the child.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    final track = Theme.of(context).colorScheme.surfaceContainerHighest;
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 1100),
        curve: Curves.easeInOutCubic,
        builder: (_, v, child) => CustomPaint(
          painter: _RingPainter(v, art, track, stroke),
          child: child,
        ),
        child: Padding(
          padding: EdgeInsets.all(stroke + gap),
          child: ClipOval(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.value, this.art, this.track, this.stroke);

  final double value;
  final HeatColors art;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(stroke / 2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(box, 0, 2 * math.pi, false, line..color = track);
    if (value <= 0) return;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(-math.pi / 2)
      ..translate(-size.width / 2, -size.height / 2)
      ..drawArc(
        box,
        0.06,
        (2 * math.pi - 0.12) * value,
        false,
        line
          ..shader = SweepGradient(
            colors: [art.red, art.pink, art.champagne, art.red],
            stops: const [0, 0.55, 0.9, 1],
          ).createShader(box),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.track != track || old.stroke != stroke;
}
