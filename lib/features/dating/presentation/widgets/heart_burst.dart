import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/art/heat_shapes.dart';

/// Hearts that fly up from [from] once each time [round] changes, then are
/// gone. Fills its box, takes no touches, and stays quiet with less motion.
class HeartBurst extends StatefulWidget {
  const HeartBurst({
    super.key,
    required this.round,
    this.from = const Alignment(0.2, 0.95),
    this.count = 18,
  });

  /// 0 is nothing yet.
  final int round;
  final Alignment from;
  final int count;

  @override
  State<HeartBurst> createState() => _HeartBurstState();
}

class _HeartBurstState extends State<HeartBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fly;

  @override
  void initState() {
    super.initState();
    _fly = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didUpdateWidget(HeartBurst old) {
    super.didUpdateWidget(old);
    if (old.round == widget.round || widget.round == 0) return;
    if (!MediaQuery.disableAnimationsOf(context)) _fly.forward(from: 0);
  }

  @override
  void dispose() {
    _fly.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: HeartBurstPainter(
          _fly,
          AppTones.of(context).art,
          from: widget.from,
          count: widget.count,
          seed: widget.round,
        ),
      ),
    ),
  );
}

/// The hearts of [HeartBurst], drawn at [fly] (0 to 1).
class HeartBurstPainter extends CustomPainter {
  HeartBurstPainter(
    this.fly,
    this.art, {
    required this.from,
    required this.count,
    this.seed = 0,
  }) : super(repaint: fly);

  final Animation<double> fly;
  final HeatColors art;
  final Alignment from;
  final int count;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final t = fly.value;
    if (t <= 0 || t >= 1) return;
    final random = Random(seed);
    final start = from.alongSize(size);
    final colors = [art.pink, art.champagne, art.red, art.pink];
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      // Each heart has its own delay, way out, size and tilt.
      final wait = random.nextDouble() * 0.25;
      final side = (random.nextDouble() - 0.5) * 2;
      final reach = 0.35 + random.nextDouble() * 0.55;
      final big = 14 + random.nextDouble() * 34;
      final tilt = side * 0.6;
      final p = ((t - wait) / (1 - wait)).clamp(0.0, 1.0);
      if (p == 0) continue;
      final out = Curves.easeOutCubic.transform(p);
      final at =
          start +
          Offset(
            side * size.width * 0.55 * out,
            -size.height * reach * out + 60 * p * p,
          );
      final fade = p < 0.6 ? 1.0 : (1 - p) / 0.4;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(tilt * out)
        ..drawPath(
          heartShape(Offset.zero, big * (0.3 + 0.7 * out)),
          paint..color = colors[i % colors.length].withValues(alpha: fade),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(HeartBurstPainter old) =>
      old.fly != fly ||
      old.seed != seed ||
      old.from != from ||
      old.count != count;
}
