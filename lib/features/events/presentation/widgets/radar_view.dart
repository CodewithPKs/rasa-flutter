import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_shapes.dart';

/// People around you on a glowing disc: a beam goes round and wakes one heart
/// for each person, then comes to rest. Where a heart sits means nothing;
/// nobody's direction is known or shown.
class RadarView extends StatefulWidget {
  const RadarView({
    super.key,
    required this.blips,
    this.size = 280,
    this.active = true,
  });

  /// How many people to show as hearts (positions are deterministic by index).
  final int blips;

  /// At most; it shrinks with its parent.
  final double size;

  /// Turned on: a brighter disc and a longer search. Off, the beam goes round
  /// once when the page opens and rests.
  final bool active;

  @override
  State<RadarView> createState() => _RadarViewState();
}

class _RadarViewState extends State<RadarView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this);
  bool _started = false;

  void _sweep() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.value = 1;
      return;
    }
    _turn.duration = Duration(milliseconds: widget.active ? 6400 : 2600);
    _turn.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _sweep();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _turn.value = 1;
    }
  }

  @override
  void didUpdateWidget(RadarView old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _sweep();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return ExcludeSemantics(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.size),
          child: AspectRatio(
            aspectRatio: 1,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _RadarPainter(
                  turn: _turn,
                  active: widget.active,
                  blips: widget.blips,
                  art: tones.art,
                  light: tones.onPhoto,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.turn,
    required this.active,
    required this.blips,
    required this.art,
    required this.light,
  }) : super(repaint: turn);

  final Animation<double> turn;
  final bool active;
  final int blips;
  final HeatColors art;
  final Color light;

  static const double _round = 2 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 2;
    final strength = active ? 1.0 : 0.6;
    // Clockwise from the top.
    Offset at(double angle, double radius) =>
        c + Offset(math.sin(angle), -math.cos(angle)) * radius;

    final disc = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(art.night, art.red, 0.62 * strength)!,
            Color.lerp(art.night, art.wine, strength)!,
            art.night,
          ],
          stops: const [0, 0.5, 1],
        ).createShader(disc),
    );

    // How far the beam has gone, ending a little past the top.
    final swept =
        ((active ? 3 : 1) + 0.14) *
        _round *
        Curves.easeInOutSine.transform(turn.value);
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(swept - math.pi / 2)
      ..drawCircle(
        Offset.zero,
        r,
        Paint()
          ..shader = SweepGradient(
            colors: [
              art.pink.withValues(alpha: 0),
              art.pink.withValues(alpha: 0),
              art.pink.withValues(alpha: 0.75 * strength),
            ],
            stops: const [0, 0.64, 1],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
      )
      ..restore();

    final ring = Paint()..style = PaintingStyle.stroke;
    for (final (i, f) in const [0.26, 0.5, 0.75, 1.0].indexed) {
      canvas.drawCircle(
        c,
        r * f,
        ring
          ..strokeWidth = i == 3 ? 3 : 1.2
          ..color = Color.lerp(
            art.pink,
            art.red,
            i / 3,
          )!.withValues(alpha: (i == 3 ? 1 : 0.55) * strength),
      );
    }
    // Short marks inside the rim, as on a compass.
    for (var i = 0; i < 48; i++) {
      final a = i * _round / 48;
      final long = i % 12 == 0;
      canvas.drawLine(
        at(a, r - (long ? 18 : 11)),
        at(a, r - 6),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = long ? 2.4 : 1.2
          ..color = art.champagne.withValues(
            alpha: (long ? 1 : 0.5) * strength,
          ),
      );
    }
    canvas.drawLine(
      c,
      at(swept, r - 4),
      Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = art.champagne.withValues(alpha: strength),
    );

    // You, in the middle.
    canvas
      ..drawCircle(c, 26, Paint()..color = art.pink.withValues(alpha: 0.28))
      ..drawCircle(
        c,
        18,
        Paint()
          ..shader = art.fire.createShader(
            Rect.fromCircle(center: c, radius: 18),
          ),
      )
      ..drawCircle(c, 6, Paint()..color = light);

    // Fixed angles and radii per index, so nobody jumps between frames; each
    // wakes when the beam first passes.
    for (var i = 0; i < blips; i++) {
      final angle = (0.7 + i * 2.3) % _round;
      final awake = ((swept - angle) / 0.7).clamp(0.0, 1.0);
      if (awake == 0) continue;
      final p = at(angle, r * (0.46 + (i % 3) * 0.19));
      final grow = Curves.easeOutBack.transform(awake);
      canvas
        ..drawCircle(
          p,
          20 * grow,
          Paint()..color = art.pink.withValues(alpha: 0.35),
        )
        ..drawCircle(
          p,
          14 + 22 * awake,
          ring
            ..strokeWidth = 2
            ..color = art.champagne.withValues(alpha: 0.7 * (1 - awake)),
        )
        ..drawPath(heartShape(p, 20 * grow), Paint()..color = art.champagne);
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.active != active || old.blips != blips || old.light != light;
}
