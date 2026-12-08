import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/wine_panel.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';

/// The next days side by side on wine; the fire under the chosen one slides
/// along.
class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.onSelected,
  });

  /// The first one is today.
  final List<DateTime> days;
  final int selected;
  final ValueChanged<int> onSelected;

  static const double _inset = 6;

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    return WinePanel.fans(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      padding: const EdgeInsets.all(_inset),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: AppMotion.of(context, AppMotion.page),
              curve: AppMotion.curve,
              alignment: Alignment(
                days.length < 2 ? 0 : 2 * selected / (days.length - 1) - 1,
                0,
              ),
              child: FractionallySizedBox(
                widthFactor: 1 / days.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: art.fire,
                    borderRadius: BorderRadius.circular(AppRadius.lg - _inset),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (i, day) in days.indexed)
                Expanded(child: _day(context, i, day)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _day(BuildContext context, int i, DateTime day) {
    final text = Theme.of(context).textTheme;
    final tones = AppTones.of(context);
    return Semantics(
      button: true,
      selected: selected == i,
      child: GestureDetector(
        key: Key('spaBooking_day_$i'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onSelected(i);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  i == 0 ? context.l10n.spa.today : DateFormat.E().format(day),
                  style: text.labelLarge?.copyWith(
                    color: selected == i ? tones.onPhoto : tones.art.champagne,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${day.day}',
                  style: text.headlineLarge?.copyWith(
                    color: tones.onPhoto,
                    fontFeatures: const [FontFeature.liningFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
