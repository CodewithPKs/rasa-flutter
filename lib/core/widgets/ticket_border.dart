import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// The outline of a paper ticket: rounded corners and a half-round bite at the
/// top and bottom edge, [stub] from the left, where the stub tears off.
class TicketBorder extends ShapeBorder {
  const TicketBorder({
    required this.stub,
    this.radius = 18,
    this.notch = 9,
    this.side = BorderSide.none,
  });

  final double stub;
  final double radius;
  final double notch;
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final x = rect.left + stub;
    final bite = Radius.circular(notch);
    final r = Radius.circular(radius);
    return Path()
      ..moveTo(rect.left + radius, rect.top)
      ..lineTo(x - notch, rect.top)
      ..arcToPoint(Offset(x + notch, rect.top), radius: bite, clockwise: false)
      ..lineTo(rect.right - radius, rect.top)
      ..arcToPoint(Offset(rect.right, rect.top + radius), radius: r)
      ..lineTo(rect.right, rect.bottom - radius)
      ..arcToPoint(Offset(rect.right - radius, rect.bottom), radius: r)
      ..lineTo(x + notch, rect.bottom)
      ..arcToPoint(
        Offset(x - notch, rect.bottom),
        radius: bite,
        clockwise: false,
      )
      ..lineTo(rect.left + radius, rect.bottom)
      ..arcToPoint(Offset(rect.left, rect.bottom - radius), radius: r)
      ..lineTo(rect.left, rect.top + radius)
      ..arcToPoint(Offset(rect.left + radius, rect.top), radius: r)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => TicketBorder(
    stub: stub * t,
    radius: radius * t,
    notch: notch * t,
    side: side.scale(t),
  );

  @override
  bool operator ==(Object other) =>
      other is TicketBorder &&
      other.stub == stub &&
      other.radius == radius &&
      other.notch == notch &&
      other.side == side;

  @override
  int get hashCode => Object.hash(stub, radius, notch, side);
}

/// Half of a tall ticket: rounded at its outer end, with a quarter-round bite
/// in both corners where it meets the other half.
class TicketHalfBorder extends ShapeBorder {
  const TicketHalfBorder({
    required this.upper,
    this.radius = AppRadius.lg,
    this.notch = 11,
    this.side = BorderSide.none,
  });

  final bool upper;
  final double radius;
  final double notch;
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final r = Radius.circular(radius);
    final n = Radius.circular(notch);
    if (upper) {
      return Path()
        ..moveTo(rect.left, rect.top + radius)
        ..arcToPoint(Offset(rect.left + radius, rect.top), radius: r)
        ..lineTo(rect.right - radius, rect.top)
        ..arcToPoint(Offset(rect.right, rect.top + radius), radius: r)
        ..lineTo(rect.right, rect.bottom - notch)
        ..arcToPoint(
          Offset(rect.right - notch, rect.bottom),
          radius: n,
          clockwise: false,
        )
        ..lineTo(rect.left + notch, rect.bottom)
        ..arcToPoint(
          Offset(rect.left, rect.bottom - notch),
          radius: n,
          clockwise: false,
        )
        ..close();
    }
    return Path()
      ..moveTo(rect.left + notch, rect.top)
      ..lineTo(rect.right - notch, rect.top)
      ..arcToPoint(
        Offset(rect.right, rect.top + notch),
        radius: n,
        clockwise: false,
      )
      ..lineTo(rect.right, rect.bottom - radius)
      ..arcToPoint(Offset(rect.right - radius, rect.bottom), radius: r)
      ..lineTo(rect.left + radius, rect.bottom)
      ..arcToPoint(Offset(rect.left, rect.bottom - radius), radius: r)
      ..lineTo(rect.left, rect.top + notch)
      ..arcToPoint(
        Offset(rect.left + notch, rect.top),
        radius: n,
        clockwise: false,
      )
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => TicketHalfBorder(
    upper: upper,
    radius: radius * t,
    notch: notch * t,
    side: side.scale(t),
  );

  @override
  bool operator ==(Object other) =>
      other is TicketHalfBorder &&
      other.upper == upper &&
      other.radius == radius &&
      other.notch == notch &&
      other.side == side;

  @override
  int get hashCode => Object.hash(upper, radius, notch, side);
}

/// The dotted line a ticket tears along. Put it first in the lower half.
class TearLine extends StatelessWidget {
  const TearLine({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: CustomPaint(
      size: const Size(double.infinity, 2),
      painter: _TearPainter(color),
    ),
  );
}

class _TearPainter extends CustomPainter {
  const _TearPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final dash = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var x = 1.0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), dash);
    }
  }

  @override
  bool shouldRepaint(_TearPainter old) => old.color != color;
}
