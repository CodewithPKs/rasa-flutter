import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// The four corners of a camera's frame around [child]. They close in on it
/// once, as if finding focus.
class Viewfinder extends StatelessWidget {
  const Viewfinder({super.key, required this.child, this.inset = 14});

  final Widget child;

  /// Between the corners and the child.
  final double inset;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: AppMotion.of(context, const Duration(milliseconds: 800)),
    curve: AppMotion.curve,
    builder: (context, t, child) => CustomPaint(
      foregroundPainter: _Corners(t, AppTones.of(context).art.champagne),
      child: child,
    ),
    child: Padding(padding: EdgeInsets.all(inset), child: child),
  );
}

class _Corners extends CustomPainter {
  const _Corners(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(2).inflate(10 * (1 - t));
    final arm = size.shortestSide * 0.16;
    const r = 14.0;
    final path = Path();
    for (final (x, y, dx, dy) in [
      (box.left, box.top, 1.0, 1.0),
      (box.right, box.top, -1.0, 1.0),
      (box.right, box.bottom, -1.0, -1.0),
      (box.left, box.bottom, 1.0, -1.0),
    ]) {
      path
        ..moveTo(x, y + dy * (r + arm))
        ..lineTo(x, y + dy * r)
        ..quadraticBezierTo(x, y, x + dx * r, y)
        ..lineTo(x + dx * (r + arm), y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: t),
    );
  }

  @override
  bool shouldRepaint(_Corners old) => old.t != t || old.color != color;
}
