import 'package:flutter/material.dart';

import '../theme/app_tones.dart';
import 'art/heat_shapes.dart';

/// A slanted band of words across the page that runs sideways as the page is
/// scrolled. Decoration: screen readers skip it. Put it in a scrolling page.
class HeatRibbon extends StatelessWidget {
  const HeatRibbon({super.key, required this.text, this.height = 44});

  final String text;

  /// Of the band itself; the slant needs a little more.
  final double height;

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: height + 22,
        width: double.infinity,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _RibbonPainter(
              text: text,
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                fontSize: 20,
                height: 1,
                color: art.champagne,
              ),
              art: art,
              band: height,
              scroll: still ? null : Scrollable.maybeOf(context)?.position,
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  _RibbonPainter({
    required this.text,
    required this.style,
    required this.art,
    required this.band,
    required this.scroll,
  }) : super(repaint: scroll);

  final String text;
  final TextStyle style;
  final HeatColors art;
  final double band;
  final ScrollPosition? scroll;

  late final TextPainter _words = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 44.0;
    final unit = _words.width + gap;
    final s = scroll;
    final moved = s != null && s.hasPixels ? s.pixels * 0.55 : 0.0;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, -20, size.width, size.height + 20))
      ..translate(size.width / 2, size.height / 2)
      ..rotate(-0.045)
      ..translate(-size.width / 2, 0);
    final strip = Rect.fromLTRB(-20, -band / 2, size.width + 20, band / 2);
    canvas.drawRect(strip, Paint()..shader = art.fire.createShader(strip));
    for (var x = -(moved % unit) - 20; x < size.width + 20; x += unit) {
      _words.paint(canvas, Offset(x, -_words.height / 2));
      canvas.drawPath(
        heartShape(Offset(x + _words.width + gap / 2, 0), 14),
        Paint()..color = art.champagne,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RibbonPainter old) =>
      old.text != text ||
      old.style != style ||
      old.band != band ||
      old.scroll != scroll;
}
