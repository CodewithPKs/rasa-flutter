import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

import 'stay_format.dart';

/// Check-in and check-out as a departure board shows them: two large days and
/// the nights on the line between.
class StayDays extends StatelessWidget {
  const StayDays({
    super.key,
    required this.checkIn,
    required this.checkOut,
    this.from,
    this.by,
    this.large = false,
  });

  final String checkIn;
  final String checkOut;

  /// Under the days instead of the weekday alone: "from 2 pm", "by 11 am".
  final String? from;
  final String? by;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.stays;
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: _Day(
            label: words.checkInDay,
            day: checkIn,
            time: from,
            large: large,
          ),
        ),
        Expanded(
          flex: 4,
          child: Padding(
            padding: EdgeInsets.only(
              top: large ? AppSpace.page : AppSpace.lg,
              left: AppSpace.xs,
              right: AppSpace.xs,
            ),
            child: Column(
              children: [
                const _NightsLine(),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    words.nightCount(nightsBetween(checkIn, checkOut)),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: _Day(
            label: words.checkOutDay,
            day: checkOut,
            time: by,
            large: large,
            end: true,
          ),
        ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.label,
    required this.day,
    required this.time,
    required this.large,
    this.end = false,
  });

  final String label;
  final String day;
  final String? time;
  final bool large;
  final bool end;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final date = parseDay(day);
    final style = large
        ? theme.textTheme.displaySmall
        : theme.textTheme.headlineMedium;
    final align = end ? TextAlign.end : TextAlign.start;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: end
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          // Each line shrinks rather than breaks, so the two days stay level.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: muted),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              date == null ? day : DateFormat('d MMM').format(date),
              style: style?.copyWith(
                fontFeatures: const [FontFeature.liningFigures()],
              ),
            ),
          ),
          if (date != null)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                DateFormat('EEEE').format(date),
                style: theme.textTheme.bodySmall,
              ),
            ),
          if (time != null) Text(time!, style: muted, textAlign: align),
        ],
      ),
    );
  }
}

/// A dashed line that draws itself once from the first day to the last, with
/// a moon half-way.
class _NightsLine extends StatelessWidget {
  const _NightsLine();

  @override
  Widget build(BuildContext context) {
    final tones = AppTones.of(context);
    return SizedBox(
      width: double.infinity,
      height: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: AppMotion.of(
                context,
                const Duration(milliseconds: 1100),
              ),
              curve: AppMotion.curve,
              builder: (_, t, _) =>
                  CustomPaint(painter: _LinePainter(t, tones.accentText)),
            ),
          ),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: tones.art.fire,
            ),
            child: Icon(
              Icons.nightlight_round,
              size: 14,
              color: tones.art.champagne,
            ),
          ),
        ],
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final paint = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (var x = 5.0; x < (size.width - 5) * t; x += 7) {
      canvas.drawLine(Offset(x, y), Offset(x + 2, y), paint);
    }
    canvas.drawCircle(Offset(3, y), 3, paint);
    if (t == 1) canvas.drawCircle(Offset(size.width - 3, y), 3, paint);
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.t != t || old.color != color;
}
