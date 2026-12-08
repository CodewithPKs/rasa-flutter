import 'package:flutter/material.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';

import '../../../domain/entities/booking.dart';
import '../../../domain/utils/spa_info.dart';
import '../../bloc/spa_detail_bloc.dart';
import '../rich/pick_tile.dart';
import '../spa_skeleton.dart';
import 'day_strip.dart';

/// Which day, then which time on it.
class TimeStep extends StatelessWidget {
  const TimeStep({super.key, required this.state});

  final SpaDetailState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DayStrip(
          days: state.days,
          selected: state.dayIndex,
          onSelected: (i) =>
              context.read<SpaDetailBloc>().add(SpaDaySelected(i)),
        ),
        if (state.slotsLoading)
          SpaSkeleton(child: _times(context, placeholderSlots))
        else if (state.slots.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.xxl),
            child: Row(
              children: [
                const FireTile(icon: Icons.event_busy_rounded),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    context.l10n.spa.noSlots,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          )
        else
          _times(context, state.slots),
      ],
    );
  }

  /// The times by part of the day, three to a line.
  Widget _times(BuildContext context, List<SlotInfo> slots) {
    final words = context.l10n.spa;
    int hour(SlotInfo s) => int.tryParse(s.time.split(':').first) ?? 0;
    final parts = [
      (
        Icons.wb_twilight_rounded,
        words.morning,
        slots.where((s) => hour(s) < 12),
      ),
      (
        Icons.wb_sunny_rounded,
        words.afternoon,
        slots.where((s) => hour(s) >= 12 && hour(s) < 17),
      ),
      (
        Icons.nights_stay_rounded,
        words.evening,
        slots.where((s) => hour(s) >= 17),
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (icon, title, times) in parts)
            if (times.isNotEmpty) ...[
              const SizedBox(height: AppSpace.xl),
              Row(
                children: [
                  FireTile(icon: icon, size: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              Wrap(
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: [
                  for (final slot in times)
                    SizedBox(
                      width: (box.maxWidth - 2 * AppSpace.sm) / 3 - 0.01,
                      child: _time(context, slot),
                    ),
                ],
              ),
            ],
        ],
      ),
    );
  }

  Widget _time(BuildContext context, SlotInfo slot) => PickTile(
    key: Key('spaBooking_slot_${slot.time}'),
    selected: state.slot == slot.time,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    onTap: slot.available
        ? () => context.read<SpaDetailBloc>().add(SpaSlotSelected(slot.time))
        : null,
    builder: (context, ink) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50),
      child: Center(
        heightFactor: 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatClock(slot.time),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: ink.strong,
              decoration: slot.available ? null : TextDecoration.lineThrough,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    ),
  );
}
