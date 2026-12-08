import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/art/deco_pattern.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import 'drawn_check.dart';

/// The moment a booking is paid: rays open behind a tick that draws itself
/// and paper in the app's colours flies out and comes to rest, once, over the
/// words. With less motion everything is already in place.
class Celebration extends StatelessWidget {
  const Celebration({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    final art = tones.art;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppRadius.lg),
      ),
      child: ColoredBox(
        color: art.wine,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoPattern(color: art.champagne.withValues(alpha: 0.08)),
            ),
            Positioned.fill(
              child: ExcludeSemantics(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: AppMotion.of(
                    context,
                    const Duration(milliseconds: 1600),
                  ),
                  curve: Curves.easeOutQuart,
                  builder: (context, t, _) => CustomPaint(
                    painter: _PartyPainter(
                      t,
                      art,
                      MediaQuery.paddingOf(context).top + 24 + 46,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpace.xl,
                MediaQuery.paddingOf(context).top + 24,
                AppSpace.xl,
                108,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: DrawnCheck(size: 92)),
                  const SizedBox(height: AppSpace.lg),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: text.displayMedium?.copyWith(color: art.champagne),
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: tones.onPhoto),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PartyPainter extends CustomPainter {
  const _PartyPainter(this.t, this.art, this.centre);

  final double t;
  final HeatColors art;

  /// How far down the tick is.
  final double centre;

  static const int _pieces = 46;

  @override
  void paint(Canvas canvas, Size size) {
    final from = Offset(size.width / 2, centre);

    // Rays, fading as they reach out.
    const rays = 18;
    final reach = size.longestSide * 0.9 * t;
    if (reach > 0) {
      final light = Paint()
        ..shader = RadialGradient(
          colors: [
            art.pink.withValues(alpha: 0.4),
            art.pink.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: from, radius: reach));
      for (var i = 0; i < rays; i++) {
        final a = 2 * math.pi * i / rays + 0.25 * t;
        const half = math.pi / rays / 2;
        Offset at(double angle) =>
            from + Offset(math.cos(angle), math.sin(angle)) * reach;
        canvas.drawPath(
          Path()
            ..moveTo(from.dx, from.dy)
            ..lineTo(at(a - half).dx, at(a - half).dy)
            ..lineTo(at(a + half).dx, at(a + half).dy)
            ..close(),
          light,
        );
      }
    }

    // Paper: the same throw every time.
    final luck = math.Random(7);
    final colors = [art.champagne, art.pink, art.red, art.champagne];
    for (var i = 0; i < _pieces; i++) {
      final angle = luck.nextDouble() * 2 * math.pi;
      final far = 0.35 + 0.65 * luck.nextDouble();
      final end =
          from +
          Offset(
            math.cos(angle) * size.width * 0.56 * far,
            math.sin(angle) * size.height * 0.46 * far +
                size.height * 0.12 * t * t,
          );
      final spot = Offset.lerp(from, end, t)!;
      final spin = luck.nextDouble() * 6 + 5 * t;
      final long = 5 + 6 * luck.nextDouble();
      final round = luck.nextInt(4) == 0;
      // Those that would lie on the words stay faint.
      final near = (end - from).distance < 70 || end.dy > from.dy + 40;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(
          alpha: near ? 1 - 0.75 * t : 1,
        );
      canvas
        ..save()
        ..translate(spot.dx, spot.dy)
        ..rotate(spin);
      if (round) {
        canvas.drawCircle(Offset.zero, long / 2.4, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: long * 1.5, height: 5),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PartyPainter old) => old.t != t || old.centre != centre;
}
