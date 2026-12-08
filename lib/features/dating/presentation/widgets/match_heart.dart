import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/art/heat_shapes.dart';
import 'package:rasa/core/widgets/name_plate.dart';

/// A portrait in the shape of a heart that beats twice, with bands of red,
/// wine and pink spreading from its outline as [play] goes from 0 to 1.
class MatchHeart extends StatelessWidget {
  const MatchHeart({
    super.key,
    required this.name,
    required this.photo,
    required this.play,
  });

  final String name;
  final String? photo;
  final Animation<double> play;

  /// How much larger the heart is at [t]: it arrives, beats twice, rests.
  static double beat(double t) {
    if (t < 0.22) return Curves.easeOutCubic.transform(t / 0.22);
    final p = ((t - 0.22) / 0.4).clamp(0.0, 1.0);
    return 1 + 0.09 * math.sin(p * 2 * math.pi).abs() * (1 - p * 0.5);
  }

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        // Above the words, as large as it can be.
        final size = math.min(box.maxWidth * 0.84, box.maxHeight * 0.48);
        final center = Offset(box.maxWidth / 2, box.maxHeight * 0.34);
        final frame = Rect.fromCenter(
          center: center,
          width: size,
          height: size,
        );
        return AnimatedBuilder(
          animation: play,
          builder: (_, face) => CustomPaint(
            painter: _EchoPainter(
              tones.art,
              center: center,
              size: size * beat(play.value),
              reach: AppMotion.curve.transform(play.value),
            ),
            child: Stack(
              children: [
                Positioned.fromRect(
                  rect: frame,
                  child: Transform.scale(scale: beat(play.value), child: face),
                ),
              ],
            ),
          ),
          child: ClipPath(
            clipper: const _HeartClipper(),
            child: AppNetworkImage(
              url: photo,
              alignment: const Alignment(0, -0.3),
              placeholder: NamePlate(
                name: name,
                scale: 0.56,
                alignment: const Alignment(0, -0.25),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeartClipper extends CustomClipper<Path> {
  const _HeartClipper();

  @override
  Path getClip(Size size) =>
      heartShape(size.center(Offset.zero), size.shortestSide);

  @override
  bool shouldReclip(_HeartClipper oldClipper) => false;
}

/// The heart's outline, again and again, out to the corners.
class _EchoPainter extends CustomPainter {
  const _EchoPainter(
    this.art, {
    required this.center,
    required this.size,
    required this.reach,
  });

  final HeatColors art;
  final Offset center;
  final double size;
  final double reach;

  @override
  void paint(Canvas canvas, Size box) {
    const band = 30.0;
    final heart = heartShape(center, size);
    final front = reach * (box.longestSide * 0.75);
    final colors = [art.wine, art.red, art.pink, art.red];
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..clipRect(Offset.zero & box);
    // The widest first; each next one covers all but a rim of it. Counted from
    // the heart, so a band keeps its colour while the front moves on.
    for (var i = (front / band).ceil(); i > 0; i--) {
      canvas.drawPath(
        heart,
        stroke
          ..strokeWidth = 2 * math.min(i * band, front)
          ..color = colors[i % colors.length],
      );
    }
    canvas
      ..drawPath(
        heart,
        stroke
          ..strokeWidth = 14
          ..color = art.champagne,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_EchoPainter old) =>
      old.center != center || old.size != size || old.reach != reach;
}
