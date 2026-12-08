import 'package:flutter/material.dart';

/// The bars printed along a pass, drawn from its booking code so each pass
/// has its own. Decoration: the host reads the code, nothing scans this.
class PassBars extends StatelessWidget {
  const PassBars({super.key, required this.code, required this.color});

  final String code;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(double.infinity, 36),
      painter: _BarsPainter(code, color),
    ),
  );
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(this.code, this.color);

  final String code;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    var seed = code.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0xFFFF);
    var x = 0.0;
    while (x < size.width) {
      seed = (seed * 75 + 74) % 65537;
      final bar = 1.5 + seed % 4;
      final gap = 2.0 + (seed >> 4) % 3;
      if (x + bar > size.width) break;
      canvas.drawRect(Rect.fromLTWH(x, 0, bar, size.height), paint);
      x += bar + gap;
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.code != code || old.color != color;
}
