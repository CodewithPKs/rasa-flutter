import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/app_tones.dart';
import 'heat_shapes.dart';

/// What a [HeatArt] draws.
enum HeatScene {
  /// Two heads about to kiss. Everything below their shoulders is
  /// `art.night`, so words in `art.champagne` or `onPhoto` can sit there.
  kiss,

  /// The lips of the brand mark.
  lips,
}

/// Rasa's own drawing: a shape whose outline echoes outwards in bands of red,
/// pink and wine, like heat. It plays once when it appears (the heads come
/// together, the bands move out) and then stays still; with less motion on it
/// is still from the start. Decoration only: screen readers skip it.
class HeatArt extends StatefulWidget {
  const HeatArt({
    super.key,
    this.scene = HeatScene.kiss,
    this.focus = const Alignment(0, -0.2),
    this.zoom = 1,
  });

  final HeatScene scene;

  /// Where the lips are.
  final Alignment focus;

  /// How large the shape is against the width of the drawing.
  final double zoom;

  @override
  State<HeatArt> createState() => _HeatArtState();
}

class _HeatArtState extends State<HeatArt> with SingleTickerProviderStateMixin {
  late final AnimationController _play;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _play = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    MediaQuery.disableAnimationsOf(context) ? _play.value = 1 : _play.forward();
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    final t = CurvedAnimation(parent: _play, curve: Curves.easeOutCubic);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: switch (widget.scene) {
            HeatScene.kiss => KissPainter(
              art,
              progress: t,
              pixelRatio: MediaQuery.devicePixelRatioOf(context),
              focus: widget.focus,
              zoom: widget.zoom,
            ),
            HeatScene.lips => LipsPainter(
              art,
              progress: t,
              focus: widget.focus,
              zoom: widget.zoom,
            ),
          },
        ),
      ),
    );
  }
}

/// Bands that follow [shape]'s outline, out to [front] pixels from it.
void _paintEchoes(
  Canvas canvas,
  Path shape,
  HeatColors art, {
  required double band,
  required double front,
}) {
  final colors = [art.red, art.wine, art.red, art.pink];
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;
  // The widest first; each next one covers all but a rim of it.
  for (var i = 0; front - i * band > 0; i++) {
    canvas.drawPath(
      shape,
      stroke
        ..strokeWidth = 2 * (front - i * band)
        ..color = colors[i % colors.length],
    );
  }
}

/// Two heads that come together as [progress] goes from 0 to 1.
///
/// The heads and their bands are drawn once, into a picture as large as the
/// screen needs, and only moved after that: drawing the bands anew for every
/// frame is too much for a phone.
class KissPainter extends CustomPainter {
  KissPainter(
    this.art, {
    required this.progress,
    this.focus = const Alignment(0, -0.2),
    this.zoom = 1,
    this.pixelRatio = 2,
  }) : super(repaint: progress);

  final HeatColors art;
  final Animation<double> progress;
  final Alignment focus;
  final double zoom;

  /// Of the screen.
  final double pixelRatio;

  static final Map<Object, ui.Image> _pictures = {};
  static const int _kept = 4;

  /// Draws the picture for [size] ahead of the first frame that shows it.
  void prepare(Size size) {
    if (!size.isEmpty) _picture(size);
  }

  ui.Image _picture(Size size) {
    final key = (size, focus, zoom, pixelRatio);
    final old = _pictures.remove(key);
    if (old != null) return _pictures[key] = old;
    while (_pictures.length >= _kept) {
      _pictures.remove(_pictures.keys.first)?.dispose();
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixelRatio);
    _paintHeads(canvas, size);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (size.width * pixelRatio).ceil(),
      (size.height * pixelRatio).ceil(),
    );
    picture.dispose();
    return _pictures[key] = image;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = progress.value;
    final lips = focus.alongSize(size);
    final scale = size.width * zoom / 400;
    final apart = (1 - t) * 96 * scale;
    final image = _picture(size);
    final w = image.width.toDouble();
    final h = image.height.toDouble();
    final paint = Paint()..filterQuality = FilterQuality.low;
    final seam = lips.dx * pixelRatio;

    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    if (apart < 0.5) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, w, h),
        Offset.zero & size,
        paint,
      );
    } else {
      // Each half moves with its head; what is on the line between them
      // stretches across the gap.
      canvas
        ..drawImageRect(
          image,
          Rect.fromLTWH(seam - 1, 0, 2, h),
          Rect.fromLTRB(
            lips.dx - apart - 1,
            0,
            lips.dx + apart + 1,
            size.height,
          ),
          paint,
        )
        ..drawImageRect(
          image,
          Rect.fromLTRB(0, 0, seam, h),
          Rect.fromLTWH(-apart, 0, lips.dx, size.height),
          paint,
        )
        ..drawImageRect(
          image,
          Rect.fromLTRB(seam, 0, w, h),
          Rect.fromLTWH(lips.dx + apart, 0, size.width - lips.dx, size.height),
          paint,
        );
    }

    // As they touch, a heart beats once under their chins.
    if (t > 0.6) {
      final beat = Curves.easeOutBack.transform((t - 0.6) / 0.4);
      final at = lips + Offset(4, 112) * scale;
      canvas
        ..drawPath(heartShape(at, 96 * scale * beat), Paint()..color = art.pink)
        ..drawPath(heartShape(at, 52 * scale * beat), Paint()..color = art.red);
    }
    canvas.restore();
  }

  void _paintHeads(Canvas canvas, Size size) {
    final lips = focus.alongSize(size);
    final scale = size.width * zoom / 400;

    Matrix4 place(double turn, double dy, {bool flip = false}) =>
        Matrix4.translationValues(
            lips.dx + (flip ? scale : -scale),
            lips.dy + dy * scale,
            0,
          )
          ..scaleByDouble(flip ? -scale : scale, scale, 1, 1)
          ..rotateZ(turn)
          ..translateByDouble(-kissPoint.dx, -kissPoint.dy, 0, 1);

    final left = place(-0.2, 5);
    final right = place(0.16, -5, flip: true);
    Offset at(double x, double y) => lips + Offset(x, y) * scale;
    final heads = Path.combine(
      PathOperation.union,
      Path.combine(
        PathOperation.union,
        headShape.transform(left.storage),
        headShape.transform(right.storage),
      ),
      // Closes the gap between their necks.
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromPoints(at(-150, 24), at(170, 290)),
          Radius.circular(30 * scale),
        ),
      ),
    );

    canvas.clipRect(Offset.zero & size);
    final band = 25 * scale;
    _paintEchoes(
      canvas,
      heads,
      art,
      band: band,
      // Ends on whole rounds of the four colours, so the band around the
      // faces is pink and their red lips show.
      front: band * 4 * ((lips.dy / band + 3) / 4).ceil(),
    );
    canvas.drawPath(heads, Paint()..color = art.night);

    for (final place in [left, right]) {
      canvas
        ..save()
        ..transform(place.storage)
        ..drawPath(headLips, Paint()..color = art.red)
        ..drawPath(
          closedEye,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 2.6
            ..color = art.champagne,
        )
        ..restore();
    }
    canvas
      ..save()
      ..transform(left.storage)
      ..drawCircle(
        const Offset(6, 214),
        15,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = art.champagne,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(KissPainter old) =>
      old.progress != progress ||
      old.focus != focus ||
      old.zoom != zoom ||
      old.pixelRatio != pixelRatio;
}

/// The lips and their echoes. [spread] is how far the echoes have reached: 0
/// shows the lips alone on `art.night`, 1 fills the drawing.
class LipsPainter extends CustomPainter {
  LipsPainter(
    this.art, {
    required this.progress,
    this.spread = 1,
    this.focus = Alignment.center,
    this.zoom = 1,
    this.lipsSize,
  }) : super(repaint: progress);

  final HeatColors art;
  final Animation<double> progress;
  final double spread;
  final Alignment focus;
  final double zoom;

  /// The lips' box in pixels; by default a third of the width times [zoom].
  final double? lipsSize;

  @override
  void paint(Canvas canvas, Size size) {
    final center = focus.alongSize(size);
    final scale = (lipsSize ?? size.width * zoom / 3) / 120;
    final place = Matrix4.translationValues(center.dx, center.dy, 0)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-60, -60, 0, 1);
    final mouth = Path()
      ..addPath(upperLip, Offset.zero, matrix4: place.storage)
      ..addPath(lowerLip, Offset.zero, matrix4: place.storage);
    final reach = size.bottomRight(center).distance;
    final band = 20 * scale;

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = art.night);
    _paintRings(
      canvas,
      center,
      scale,
      band: band,
      front: spread * (reach + progress.value * 3 * band),
      reach: reach,
    );
    // A dark rim, so the lips stand clear of the bands.
    canvas
      ..drawPath(
        mouth,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 14 * scale
          ..color = art.night,
      )
      ..drawPath(mouth, Paint()..color = art.night)
      ..transform(place.storage)
      ..drawPath(upperLip, Paint()..color = art.red)
      ..drawPath(lowerLip, Paint()..color = art.pink)
      ..drawPath(lipsDrop, Paint()..color = art.champagne)
      ..restore();
  }

  /// The bands as rings that do not overlap, so a screen full of them costs
  /// one screen of paint and not forty.
  void _paintRings(
    Canvas canvas,
    Offset center,
    double scale, {
    required double band,
    required double front,
    required double reach,
  }) {
    final colors = [art.red, art.wine, art.red, art.pink];
    for (var i = 0; front - i * band > 0; i++) {
      final outer = front - i * band;
      // A hair under the next ring, so no line shows between them.
      final inner = outer - band - 0.75;
      if (inner > reach) continue;
      final ring = Path()
        ..fillType = PathFillType.evenOdd
        ..addPolygon(mouthWave(center, scale, outer), true);
      if (inner > 0) ring.addPolygon(mouthWave(center, scale, inner), true);
      canvas.drawPath(ring, Paint()..color = colors[i % colors.length]);
    }
  }

  @override
  bool shouldRepaint(LipsPainter old) =>
      old.progress != progress ||
      old.spread != spread ||
      old.focus != focus ||
      old.zoom != zoom ||
      old.lipsSize != lipsSize;
}
