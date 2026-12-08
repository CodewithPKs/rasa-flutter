import 'dart:math' as math;
import 'dart:ui';

// Rasa's own drawings, as plain outlines. `heat_art.dart` and `rasa_mark.dart`
// paint them; the launcher icon and the native splash hold the same lips.

/// Lips and their one drop, in a 120 x 120 box.
final Path upperLip = Path()
  ..moveTo(2, 38)
  ..cubicTo(16, 30, 30, 8, 46, 8)
  ..cubicTo(53, 8, 56, 13, 60, 15)
  ..cubicTo(64, 13, 67, 8, 74, 8)
  ..cubicTo(90, 8, 104, 30, 118, 38)
  ..cubicTo(102, 38, 84, 34, 74, 34)
  ..cubicTo(68, 34, 65, 38, 60, 38)
  ..cubicTo(55, 38, 52, 34, 46, 34)
  ..cubicTo(36, 34, 18, 38, 2, 38)
  ..close();

final Path lowerLip = Path()
  ..moveTo(10, 43)
  ..cubicTo(26, 44, 40, 48, 60, 48)
  ..cubicTo(80, 48, 94, 44, 110, 43)
  ..cubicTo(100, 62, 82, 78, 60, 78)
  ..cubicTo(38, 78, 20, 62, 10, 43)
  ..close();

final Path lipsDrop = Path()
  ..moveTo(78, 80)
  ..cubicTo(80, 88, 87, 94, 87, 102)
  ..cubicTo(87, 107, 83, 111, 78, 111)
  ..cubicTo(73, 111, 69, 107, 69, 102)
  ..cubicTo(69, 94, 76, 88, 78, 80)
  ..close();

/// A head looking right, its shoulders running off every edge. Its lips end
/// at [kissPoint].
final Path headShape = Path()
  ..moveTo(-2400, 2400)
  ..lineTo(-2400, 470)
  ..cubicTo(-500, 440, -190, 420, -120, 356)
  ..cubicTo(-92, 322, -128, 262, -134, 190)
  ..cubicTo(-142, 60, -70, -44, 20, -42)
  ..cubicTo(64, -41, 92, 12, 102, 48)
  ..cubicTo(108, 66, 112, 84, 111, 100)
  ..cubicTo(110, 108, 112, 113, 116, 120)
  ..cubicTo(124, 134, 138, 150, 144, 158)
  ..cubicTo(147, 164, 142, 169, 132, 170)
  ..cubicTo(126, 171, 125, 175, 127, 179)
  ..cubicTo(134, 182, 142, 187, 142, 192)
  ..cubicTo(142, 196, 133, 198, 130, 199)
  ..cubicTo(135, 200, 141, 204, 139, 210)
  ..cubicTo(136, 217, 125, 217, 123, 222)
  ..cubicTo(122, 227, 129, 232, 128, 242)
  ..cubicTo(126, 256, 108, 262, 92, 264)
  ..cubicTo(70, 267, 50, 270, 42, 284)
  ..cubicTo(34, 306, 40, 336, 62, 356)
  ..cubicTo(96, 382, 170, 392, 260, 400)
  ..lineTo(2400, 470)
  ..lineTo(2400, 2400)
  ..close();

const Offset kissPoint = Offset(141, 196);

final Path headLips = Path()
  ..moveTo(127, 179)
  ..cubicTo(134, 182, 142, 187, 142, 192)
  ..cubicTo(142, 196, 133, 198, 130, 199)
  ..cubicTo(135, 200, 141, 204, 139, 210)
  ..cubicTo(136, 217, 125, 217, 123, 222)
  ..cubicTo(119, 214, 112, 205, 104, 199)
  ..cubicTo(112, 197, 119, 186, 127, 179)
  ..close();

final Path closedEye = Path()
  ..moveTo(74, 116)
  ..cubicTo(82, 126, 94, 126, 103, 117);

/// A closed mouth filling [box]; [bow] is how deep its upper edge dips.
Path mouthOutline(Rect box, {required double bow}) {
  final c = box.center;
  final w = box.width / 2;
  return Path()
    ..moveTo(box.left, c.dy)
    ..cubicTo(
      box.left + w * 0.2,
      c.dy - box.height * 0.3,
      c.dx - w * 0.55,
      box.top,
      c.dx - w * 0.28,
      box.top,
    )
    ..quadraticBezierTo(c.dx - w * 0.1, box.top, c.dx, box.top + bow)
    ..quadraticBezierTo(c.dx + w * 0.1, box.top, c.dx + w * 0.28, box.top)
    ..cubicTo(
      c.dx + w * 0.55,
      box.top,
      box.right - w * 0.2,
      c.dy - box.height * 0.3,
      box.right,
      c.dy,
    )
    ..cubicTo(
      box.right - w * 0.2,
      c.dy + box.height * 0.36,
      c.dx + w * 0.5,
      box.bottom,
      c.dx,
      box.bottom,
    )
    ..cubicTo(
      c.dx - w * 0.5,
      box.bottom,
      box.left + w * 0.2,
      c.dy + box.height * 0.36,
      box.left,
      c.dy,
    )
    ..close();
}

/// A heart [size] wide around [center].
Path heartShape(Offset center, double size) {
  final s = size / 2;
  Offset p(double x, double y) => center + Offset(x * s, y * s);
  final a = p(0, -0.42);
  final b = p(0, 0.92);
  return Path()
    ..moveTo(a.dx, a.dy)
    ..cubicTo(
      p(-0.2, -1).dx,
      p(0, -1).dy,
      p(-1, 0).dx,
      p(0, -1).dy,
      p(-1, 0).dx,
      p(0, -0.22).dy,
    )
    ..cubicTo(
      p(-1, 0).dx,
      p(0, 0.3).dy,
      p(-0.3, 0).dx,
      p(0, 0.6).dy,
      b.dx,
      b.dy,
    )
    ..cubicTo(
      p(0.3, 0).dx,
      p(0, 0.6).dy,
      p(1, 0).dx,
      p(0, 0.3).dy,
      p(1, 0).dx,
      p(0, -0.22).dy,
    )
    ..cubicTo(p(1, 0).dx, p(0, -1).dy, p(0.2, 0).dx, p(0, -1).dy, a.dx, a.dy)
    ..close();
}

/// For each of [_waveSteps] directions, the point of the mouth that lies
/// furthest that way, from the middle of its 120 x 120 box.
final List<Offset> _mouthReach = () {
  final edge = <Offset>[];
  for (final lip in [upperLip, lowerLip]) {
    for (final line in lip.computeMetrics()) {
      for (var d = 0.0; d < line.length; d += 2) {
        edge.add(line.getTangentForOffset(d)!.position - const Offset(60, 60));
      }
    }
  }
  return [
    for (var i = 0; i < _waveSteps; i++)
      () {
        final way = Offset.fromDirection(2 * math.pi * i / _waveSteps);
        double far(Offset p) => p.dx * way.dx + p.dy * way.dy;
        return edge.reduce((a, b) => far(a) >= far(b) ? a : b);
      }(),
  ];
}();

const int _waveSteps = 120;

/// The outline [distance] pixels outside the mouth (drawn at [scale] around
/// [center]), as points. The dip of the upper lip widens and fades as the wave
/// travels.
List<Offset> mouthWave(Offset center, double scale, double distance) {
  final far = distance / scale;
  final depth = 8 * math.exp(-far / 70);
  final width = 12 + far * 0.3;
  Offset point(int i, Offset from) {
    final way = Offset.fromDirection(2 * math.pi * i / _waveSteps);
    final p = from + way * far;
    final x = p.dx / width;
    final dip = way.dy < 0 ? depth * math.exp(-x * x) : 0.0;
    return center + Offset(p.dx, p.dy + dip) * scale;
  }

  return [
    for (var i = 0; i < _waveSteps; i++) ...[
      point(i, _mouthReach[i]),
      // The flat stretch between the two peaks needs points for its dip.
      if ((_mouthReach[(i + 1) % _waveSteps] - _mouthReach[i]).distance > 12)
        for (var k = 1; k < 8; k++)
          point(
            i,
            Offset.lerp(
              _mouthReach[i],
              _mouthReach[(i + 1) % _waveSteps],
              k / 8,
            )!,
          ),
    ],
  ];
}
